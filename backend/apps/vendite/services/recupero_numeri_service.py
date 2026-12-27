# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La PROCEDURA DI RECUPERO DEI NUMERI di fattura vista dall'applicazione:
#        la domanda («da dove posso ripartire?», «che cosa libero?»), il gesto
#        che libera e la lista dei recuperi fatti. Brief:
#        brief-db-fattura-numerata-non-inviata §9, §13.2 (K-12, K-13, K-20),
#        §13.3 e §13.6.
# ------------------------------------------------------------
#
# ⛔ L'APPLICAZIONE NON DECIDE CHE COSA E' LIBERABILE, non filtra i lotti e non
#    tiene un elenco suo dei motivi (§13.3). Qui ci sono tre cose sole:
#      1. il PERIMETRO sul registro, perche' `vendite.registri_fatturazione`
#         non ha la RLS e la domanda risponde coi contatori: senza il cancello
#         un id fuori perimetro riceverebbe l'ultimo numero di un sezionale
#         altrui;
#      2. la FORMA dei parametri, per dare un 400 col campo a un chiamante che
#         sbaglia invece del rifiuto tecnico del database;
#      3. i NOMI a video degli id che la domanda restituisce (fatture e lotti).
#    Tutto il resto e' la risposta del database, cosi' com'e'.

from __future__ import annotations

from typing import Any

from apps.core.services.error_manager import ErrorManager
from apps.core.services.payload_helpers import PayloadValidator
from apps.vendite.db.recupero_numeri_repository import RecuperoNumeriRepository
from apps.vendite.db.registri_repository import RegistriRepository

E_VENDITE_VALIDATION = "E_VENDITE_VALIDATION"
E_VENDITE_NOT_FOUND = "E_VENDITE_NOT_FOUND"

# Il codename dell'azione di processo che il verbo chiede
# (`config.azioni_processo`). La view lo dichiara in `post_permission`: il
# permesso lo applica comunque il database, la dichiarazione serve al cancello
# della rotta e a chi spegne il pulsante.
AZIONE_RECUPERA_NUMERI = "recupera_numeri_fatture"

# `anno` e' uno smallint non negativo: 0 e' il contatore a numerazione continua.
# Una sede sola, per il corpo del gesto e per la query delle due letture.
ANNO_CONTATORE_MAX = 32767

_FUNZIONE = "vendite.recupero_numeri_service"


class RecuperoNumeriService:
    """La domanda e il gesto del recupero dei numeri."""

    def __init__(
        self,
        repository: RecuperoNumeriRepository | None = None,
        registri: RegistriRepository | None = None,
    ) -> None:
        self.repo = repository or RecuperoNumeriRepository()
        self.registri = registri or RegistriRepository()
        self._v = PayloadValidator(validation_code=E_VENDITE_VALIDATION)

    # =================================================================
    # La domanda
    # =================================================================

    # Scopo: i punti di partenza di un contatore, cosi' come li da' il database.
    #        Elenco vuoto = il contatore non ha numeri liberabili.
    def punti_di_partenza(
        self,
        registro_id: int,
        emittenti_sr_ids: list[int] | None,
        *,
        anno: int,
        serie: str,
    ) -> dict[str, Any]:
        registro = self._richiedi_registro(registro_id, emittenti_sr_ids)
        return {
            "registro": _registro_a_video(registro),
            "anno": anno,
            "serie": serie,
            "punti": self.repo.punti_di_partenza(registro_id, anno, serie),
        }

    # Scopo: l'insieme di UN punto, con fatture e lotti riconoscibili a video.
    # ⭐ `fatture` e `lotti` danno un nome agli id di `fatture_ids` e
    #    `lotti_ids`: non aggiungono e non tolgono niente. L'elenco che si
    #    conferma col gesto resta `fatture_ids`.
    def insieme(
        self,
        registro_id: int,
        emittenti_sr_ids: list[int] | None,
        *,
        anno: int,
        serie: str,
        numero_da: int,
    ) -> dict[str, Any]:
        registro = self._richiedi_registro(registro_id, emittenti_sr_ids)
        insieme = self.repo.insieme(registro_id, anno, serie, numero_da)
        insieme["registro"] = _registro_a_video(registro)
        insieme["anno"] = anno
        insieme["serie"] = serie
        insieme["fatture"] = self.repo.fatture_per_id(list(insieme.get("fatture_ids") or []))
        insieme["lotti"] = self.repo.lotti_per_id(list(insieme.get("lotti_ids") or []))
        return insieme

    # =================================================================
    # Il gesto
    # =================================================================

    # Scopo: libera i numeri. Legge il corpo, e passa al verbo cio' che
    #        l'operatore ha confermato.
    # ⛔ Nessun controllo di perimetro o di permesso qui: il verbo gira coi
    #    diritti del proprietario proprio perche' li controlla lui, sul
    #    registro, su ogni lotto e su ogni fattura (§13.3). Un secondo
    #    controllo scritto qui sarebbe una seconda risposta alla stessa domanda.
    # ⚠️ Un `motivo` assente viaggia com'e': a dire «il motivo e'
    #    obbligatorio» e' il verbo, col suo codice (`E_RECUPERO_MOTIVO_
    #    OBBLIGATORIO`), che e' quello che la schermata sa mostrare.
    def recupera(self, registro_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        funzione = f"{_FUNZIONE}.recupera"
        anno = self._v.optional_int(
            payload, "anno", min_val=0, max_val=ANNO_CONTATORE_MAX, function_name=funzione,
        )
        ErrorManager.require(
            anno is not None,
            code=E_VENDITE_VALIDATION,
            message="L'anno del contatore è obbligatorio (0 per la numerazione continua).",
            context={"field": "anno"},
            function_name=funzione,
        )
        assert anno is not None
        numero_da = self._v.require_positive_int(payload, "numero_da", function_name=funzione)
        serie = payload.get("serie")
        ErrorManager.require(
            serie is None or isinstance(serie, str),
            code=E_VENDITE_VALIDATION,
            message="La serie del contatore non è valida.",
            context={"field": "serie"},
            function_name=funzione,
        )
        motivo = payload.get("motivo")
        ErrorManager.require(
            motivo is None or isinstance(motivo, str),
            code=E_VENDITE_VALIDATION,
            message="Il motivo non è valido.",
            context={"field": "motivo"},
            function_name=funzione,
        )
        # L'elenco che l'operatore ha visto e conferma.
        # ⛔ Vuoto o assente si rifiuta QUI, col campo: al verbo arriverebbe come
        #    chiamata non valida (`E_VENDITE_CHIAMATA_NON_VALIDA`), che e' un
        #    guasto del chiamante e non una frase per l'operatore.
        # ⛔ Senza togliere i doppi: e' la prova di cio' che e' stato letto, e il
        #    verbo lo confronta con l'insieme a righe bloccate.
        fatture_attese = self._v.interi_positivi(
            payload.get("fatture_attese"), campo="fatture_attese",
            vuota="Manca l'elenco delle fatture da liberare.",
            non_valida="Elenco delle fatture da liberare non valido.",
            function_name=funzione,
        )
        # «Nessun cliente ha piu' una copia» (D-RF-6). Assente = non dichiarata:
        # se serviva lo dice il verbo, sotto i lucchetti.
        dichiarata = self._v.optional_bool(
            payload, "dichiarata_nessuna_copia", function_name=funzione,
        )
        return self.repo.recupera(
            registro_id=registro_id,
            anno=anno,
            # La serie di un contatore e' NOT NULL, '' quando il registro non
            # ne ha: «assente» nel corpo e' quel contatore.
            serie=serie or "",
            numero_da=numero_da,
            motivo=motivo,
            fatture_attese=fatture_attese,
            dichiarata_nessuna_copia=bool(dichiarata),
        )

    # =================================================================
    # La traccia
    # =================================================================

    # Scopo: la pagina dei recuperi fatti (`vendite.vw_recuperi_numeri`).
    # ⛔ Nessuna regola qui: perimetro, ricerca e ordinamento sono del
    #    repository e del catalogo della lista. Una colonna di ordinamento
    #    fuori whitelist da' l'ordine di partenza, non un errore.
    def lista_recuperi(
        self,
        auth_user_id: int | None,
        *,
        search: str | None = None,
        order_by: str | None = None,
        order_dir: str | None = None,
        limit: int,
        offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        return self.repo.list_recuperi(
            auth_user_id=auth_user_id,
            search=search,
            order_by=order_by,
            order_dir=order_dir,
            limit=limit,
            offset=offset,
        )

    # =================================================================
    # Interni
    # =================================================================

    # Scopo: il registro nello scope di chi chiama, o 404.
    # ⚠️ NOT_FOUND e non FORBIDDEN, come nel CRUD dei registri: distinguere
    #    «non esiste» da «non e' tuo» racconta l'esistenza di un registro altrui.
    def _richiedi_registro(
        self,
        registro_id: int,
        emittenti_sr_ids: list[int] | None,
    ) -> dict[str, Any]:
        registro = self.registri.get_registro(registro_id, emittenti_sr_ids)
        if registro is None:
            ErrorManager.raise_error(
                code=E_VENDITE_NOT_FOUND,
                message="Registro di numerazione non trovato.",
                context={"registro_id": registro_id},
            )
        return registro


# Scopo: cio' che la schermata mostra del registro in testata.
def _registro_a_video(registro: dict[str, Any]) -> dict[str, Any]:
    return {
        "id": registro["id"],
        "codice": registro["codice"],
        "descrizione": registro["descrizione"],
    }
