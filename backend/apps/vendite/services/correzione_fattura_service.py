# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: CORREGGERE UNA FATTURA NUMERATA TENENDO NUMERO E DATA, in due momenti:
#        «apri» la svuota e la rimette in bozza (tutto nel database), poi una
#        persona corregge la sorgente, e «chiudi» la rigenera. Brief:
#        brief-db-be-correzione-fattura-numerata §7.3 e §7.9.
# ------------------------------------------------------------
#
# ⭐ LA CHIUSURA E' LA PIPELINE DI UNA FATTURA SOLA: gli stessi passi degli
#    step DRAFT, EMESSA e DEFINITIVA, nello stesso ordine, con gli stessi
#    servizi. Cambia solo il perimetro. Un passo nuovo in uno di quegli step
#    che scrive sulla fattura va aggiunto anche qui.
#
# ⛔ UNA TRANSAZIONE SOLA. Se un passo fallisce la correzione resta aperta e la
#    fattura vuota, com'era: chi corregge sistema la causa e chiude di nuovo.
#
# ⛔ Nessun controllo di permesso o perimetro qui: li fanno i verbi, nella loro
#    prima riga, e il primo passo della chiusura e' un verbo.

from __future__ import annotations

from typing import Any

from django.db import transaction

from apps.core.services.error_manager import ErrorManager
from apps.core.services.payload_helpers import PayloadValidator
from apps.vendite.db.correzioni_fatture_repository import CorrezioniFattureRepository
from apps.vendite.db.pipeline_repository import TIPO_FONDO_DEFAULT, VenditePipelineRepository
from apps.vendite.services.fatture_righe_service import FattureRigheService
from apps.vendite.services.plafond_fattura_service import PlafondFatturaService

E_VENDITE_VALIDATION = "E_VENDITE_VALIDATION"

# L'azione di processo che i tre verbi chiedono (`config.azioni_processo`). La
# view la dichiara in `post_permission`.
AZIONE_CORREGGI_FATTURA = "correggi_fattura_numerata"

_STATO_EMESSA = "EMESSA"
_TASK_APPLICA_FONDI = "applica_fondi_lotto"
_FUNZIONE = "vendite.correzione_fattura_service"
_PAYLOAD = PayloadValidator(validation_code=E_VENDITE_VALIDATION)


class CorrezioneFatturaService:
    """Apre e chiude la correzione di una fattura numerata."""

    def __init__(
        self,
        repository: CorrezioniFattureRepository | None = None,
        pipeline: VenditePipelineRepository | None = None,
    ) -> None:
        self.repo = repository or CorrezioniFattureRepository()
        self.pipeline = pipeline or VenditePipelineRepository()
        self.righe = FattureRigheService(self.pipeline)
        self.plafond = PlafondFatturaService(self.pipeline)

    # Scopo: apre la correzione.
    # ⚠️ Un motivo assente o vuoto viaggia `None`: a rifiutarlo e' il verbo,
    #    col suo codice (`E_CORREZIONE_MOTIVO_OBBLIGATORIO`).
    def apri(self, fattura_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        motivo = _PAYLOAD.optional_string(
            payload, "motivo", function_name=f"{_FUNZIONE}.apri",
        )
        return {"correzione_id": self.repo.apri(fattura_id, motivo), "fattura_id": fattura_id}

    # Scopo: rigenera la fattura dalle sorgenti corrette e chiude.
    # Risultato: la correzione, lo stato raggiunto, il tentativo SDI aperto
    #        (`None` se il lotto non e' INVIATA), quante attivita' sono in
    #        fattura, quante righe il plafond non ha coperto, e se la stampa
    #        nuova e' in coda.
    @transaction.atomic
    def chiudi(self, fattura_id: int) -> dict[str, Any]:
        # 1. Le attivita', e con loro permesso, perimetro, lucchetti.
        attivita_ids = self.repo.riprendi_attivita(fattura_id)
        aperta = self.repo.aperta(fattura_id)
        # Il verbo ha appena preteso che ci sia, e la tiene bloccata: qui manca
        # solo se la policy della traccia non la mostra a chi agisce.
        ErrorManager.require(
            aperta is not None,
            code="E_CORREZIONE_NON_APERTA",
            message="La fattura non è in correzione.",
            context={"fattura_id": fattura_id},
            function_name=f"{_FUNZIONE}.chiudi",
        )
        assert aperta is not None
        lotto_id = int(aperta["lotto_id"])

        # 2. Le righe, solo di quelle attivita' e su questa fattura.
        self.righe.rigenera_righe_fattura(
            fattura_id=fattura_id, lotto_id=lotto_id, attivita_ids=attivita_ids,
        )
        # 3. Indirizzi e intestazione, poi EMESSA: lo stato in cui si calcola.
        self.pipeline.snapshot_fattura(fattura_id)
        stato_emessa = self.pipeline.get_stato_doc_fiscale_id(_STATO_EMESSA)
        ErrorManager.require(
            stato_emessa is not None,
            code="E_PIPELINE_VALIDATION",
            message="Stato EMESSA non configurato in config.stati_doc_fiscale.",
            function_name=f"{_FUNZIONE}.chiudi",
        )
        assert stato_emessa is not None
        self.pipeline.proietta_stato_fattura(fattura_id, stato_emessa)

        righe_scoperte = 0
        # ⚠️ Senza attivita' non c'e' niente da calcolare: si va al verbo, che
        #    lo dice col suo codice (`E_FATTURA_SENZA_RIGHE`) invece di un
        #    errore di calcolo su un documento vuoto.
        if attivita_ids:
            # 4. Fondi, riepilogo IVA e totali, rate. ⛔ In quest'ordine: i
            #    fondi entrano nel totale a pagare, e le rate lo dividono.
            for tipo_fondo in self._tipi_fondo_del_lotto(lotto_id, stato_emessa):
                self.pipeline.applica_fondi_fattura(
                    fattura_id, tipo_fondo_codice_interno=tipo_fondo,
                )
            self.pipeline.ricalcola_fattura(fattura_id)
            self.pipeline.genera_scadenze_fattura(fattura_id)
            # 5. Il plafond. Se non basta non ferma (V-4): la parte scoperta
            #    va all'ordinaria, totali e rate si rifanno li' dentro.
            righe_scoperte = self.plafond.consuma_fattura(fattura_id)["righe_scoperte"]

        # 6. I controlli della numerazione, e lo stato del lotto.
        esito = self.repo.chiudi(fattura_id)
        # 7. La stampa nuova: la riga di coda nasce con la chiusura, e il
        #    worker la vede solo dopo il COMMIT.
        stampa = self.pipeline.accoda_stampa_fattura(fattura_id)
        return {
            **esito,
            "fattura_id": fattura_id,
            "attivita": len(attivita_ids),
            "righe_scoperte": righe_scoperte,
            "stampa_accodata": stampa,
        }

    # Scopo: i tipi di fondo che lo step EMESSA di QUESTO lotto applica, dalla
    #        sua configurazione: un lotto il cui step non applica fondi non ne
    #        deve ricevere nemmeno qui.
    # ⛔ Uno step senza processi non e' «nessun fondo»: e' una configurazione che
    #    manca, e ferma come nel giro del lotto (`execute_step`). Proseguire
    #    chiuderebbe la fattura senza i suoi fondi, senza dirlo.
    # ⚠️ Il codice assente nei parametri vale il default del task.
    def _tipi_fondo_del_lotto(self, lotto_id: int, stato_emessa: int) -> list[str]:
        contesto = self.pipeline.get_lotto_context(lotto_id)
        tipo_lotto = self.pipeline.get_lotto_tipo(lotto_id)
        ErrorManager.require(
            contesto is not None and tipo_lotto is not None,
            code="E_LOTTO_NON_TROVATO",
            message="Lotto pipeline non trovato.",
            context={"lotto_id": lotto_id},
            function_name=f"{_FUNZIONE}.chiudi",
        )
        assert contesto is not None and tipo_lotto is not None
        processi = self.pipeline.get_step_processes(
            stato_emessa,
            tipo_lotto=tipo_lotto,
            utility_id=contesto.utility_id,
            tipo_doc_fiscale_id=contesto.tipo_doc_fiscale_id,
            rollback=False,
        )
        ErrorManager.require(
            bool(processi),
            code="E_PIPELINE_NOT_FOUND",
            message="Configurazione pipeline non trovata.",
            detail=f"step EMESSA senza processi per tipo_lotto={tipo_lotto}",
            context={"lotto_id": lotto_id, "tipo_lotto": tipo_lotto},
            function_name=f"{_FUNZIONE}.chiudi",
        )
        return [
            str((p.get("params") or {}).get("tipo_fondo_codice_interno") or TIPO_FONDO_DEFAULT)
            for p in processi if p.get("task") == _TASK_APPLICA_FONDI
        ]
