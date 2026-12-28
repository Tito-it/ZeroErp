# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Service layer per gestione soggetti (PF/PG/ENTE).
#        Orchestrazione creazione soggetto + contatto + indirizzo + dati societari
#        in una transazione. I trigger DEFERRED verificano al COMMIT.
#        Ref: docs/it/dev/api.md (sezione Layering)
# ------------------------------------------------------------

from __future__ import annotations

import uuid
from collections.abc import Collection
from typing import Any

from apps.core.services.error_manager import ErrorManager
from apps.core.services.locale_formatters import format_bool
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.core.services.non_editable_fields_helper import compute_non_editable_fields
from apps.anagrafiche.db.conti_bancari_repository import ContiBancariRepository
from apps.anagrafiche.db.indirizzi_repository import IndirizziRepository
from apps.anagrafiche.db.soggetti_immagini_repository import SoggettiImmaginiRepository
from apps.anagrafiche.db.soggetti_repository import (
    CAMPI_PAYLOAD_SOGGETTO,
    CONTATTO_UPDATE_COLS,
    DATI_SOCIETARI_COLS,
    INDIRIZZO_RUOLO_UPDATE_COLS,
    SOGGETTO_UPDATE_ALIAS,
    SOGGETTO_UPDATE_COLS,
    SoggettiRepository,
)
from apps.anagrafiche.db.titoli_iva_repository import TitoliIvaRepository
from apps.anagrafiche.error_codes import (
    E_ANAG_NOT_FOUND,
    E_ANAG_VALIDAZIONE,
)
from apps.anagrafiche.oggetti_permesso import (
    OGGETTO_CONTATTO,
    OGGETTO_CONTO_BANCARIO,
    OGGETTO_INDIRIZZO,
)
from apps.anagrafiche.services._validators import (
    create_with_constraint_mapping,
    create_with_dedup,
    optional_str,
    require_found,
    require_str,
    update_with_dedup,
)
from apps.anagrafiche.services.geo_service import richiedi_id_via_positivi
from apps.anagrafiche.services.contatti_service import (
    VINCOLI_CONTATTO,
    crea_contatto_validato,
    richiedi_contatto_valido,
)
from apps.core.services.permissions_resolver import Oggetto
from apps.core.services.payload_helpers import (
    PayloadValidator,
    campi_db_sul_corpo,
    translate_db_errors,
)


# Ruoli che hanno un flusso di creazione proprio, per CODICE INTERNO (la chiave
# stabile, bloccata dal DB): `assign_ruolo` li rifiuta. Cio' che l'utente legge
# (codice e descrizione) viene da `config.tipi_ruoli`, non da qui. Vedi la nota
# su `assign_ruolo`.
_RUOLI_CON_FLUSSO_DEDICATO: frozenset[str] = frozenset({"CL", "FO", "EF", "RIS_UMANA"})

# Limiti lookup contesto pratica (mirror billing_account_service).
_LOOKUP_MIN_QUERY_LENGTH = 2
_LOOKUP_DEFAULT_LIMIT = 20
_LOOKUP_MAX_LIMIT = 50

# Flag di regime fiscale della controparte (I0/D8, 2026-08-29): saliti da
# `anagrafiche.clienti`, che e' una riga PER FORNITURA e ammetteva che lo stesso
# soggetto dichiarasse valori opposti per la stessa partita IVA.
# ⚠️ NON sono un codice IVA e non entrano nel risolutore (D4): non cambiano
#    l'aliquota, cambiano CHI VERSA l'imposta — in fattura elettronica sono
#    l'`EsigibilitaIVA`.
_FLAG_FISCALI_SOGGETTO: tuple[str, ...] = ("split_payment", "cliente_pa")
# Dominio ammesso, speculare al CHECK ('S','N') delle due colonne.
_FLAG_FISCALI_VALORI: frozenset[str] = frozenset({"S", "N"})

# Contratti delle PATCH (chiavi ammesse nel payload), validati QUI con 400
# `E_ANAG_VALIDAZIONE` (2026-09-26): dal passaggio ai BB di scrittura il
# repository rifiuta con `RuntimeError` (500) ogni colonna fuori whitelist, e
# fino a quel giorno la SCARTAVA in silenzio — un salvataggio che «riusciva»
# senza aver scritto il campo. Partono dalle colonne scrivibili del repository:
# oggi coincidono, e un contratto piu' stretto si scrive restringendo qui.
# `dati_societari` (2026-10-10, brief-db-dati-fiscali-e-societari-del-soggetto,
# parte B): una SOTTO-CHIAVE della PATCH, non una colonna di `soggetti`. Va al
# verbo DB `fn_scrivi_dati_societari`, che riceve lo STATO INTERO della sezione.
_CHIAVE_DATI_SOCIETARI = "dati_societari"
# Gli indirizzi che il cambio di natura porta con se' (R-7 di
# brief-db-fornitore-privato-indirizzi §13.4): quelli del SOGGETTO, e quelli
# per RUOLO (`[{soggetto_ruolo_id, indirizzi}]`), nella grammatica delle madri.
# Due SOTTO-CHIAVI della PATCH, come i dati societari: si scrivono dopo la riga.
_CHIAVE_INDIRIZZI = "indirizzi"
_CHIAVE_INDIRIZZI_RUOLI = "indirizzi_ruoli"
_CHIAVI_INDIRIZZI_NATURA: frozenset[str] = frozenset({_CHIAVE_INDIRIZZI, _CHIAVE_INDIRIZZI_RUOLI})
_INDIRIZZI_RUOLO_VOCE_KEYS: frozenset[str] = frozenset({"soggetto_ruolo_id", "indirizzi"})
UPDATE_KEYS_SOGGETTO: frozenset[str] = (
    SOGGETTO_UPDATE_COLS | frozenset(SOGGETTO_UPDATE_ALIAS) | {_CHIAVE_DATI_SOCIETARI}
    | _CHIAVI_INDIRIZZI_NATURA
)
# Le chiavi della sezione dati societari: i parametri del verbo, senza il
# soggetto, dal binding del repository (le porte di creazione hanno gli stessi).
# ⚠️ Stato intero: una chiave ASSENTE vale NULL come una chiave a null — il
# verbo non distingue «non toccare» da «svuota» (B-2, team DB).
DATI_SOCIETARI_KEYS: frozenset[str] = DATI_SOCIETARI_COLS
_MSG_REA_DUPLICATA = "Iscrizione REA gia' presente per un altro soggetto."
# Il ripiego delle due porte di creazione per un'unicita' che la mappa non
# riconosce. ⚠️ Non dice «CF duplicato»: il doppione dell'identificativo NON
# arriva piu' come `23505`, lo traducono le porte in `E_ADMIN_CF_DUPLICATO` col
# campo (2026-11-26, brief-db-revisione-anagrafiche §20.7).
_MSG_SOGGETTO_DUPLICATO = "Soggetto non creato: un dato e' gia' presente in anagrafica."
# Il REA duplicato di un ALTRO soggetto (`uq_ds_prov_cea`), col campo da
# accendere: lo stesso vincolo per le tre strade che scrivono la sezione — la
# PATCH col verbo e le due porte di creazione.
_VINCOLO_REA_DUPLICATA: dict[str, str | tuple[str, str]] = {
    "uq_ds_prov_cea": (_MSG_REA_DUPLICATA, "iscrizione_rea"),
}
_UPDATE_CONTATTO_KEYS: frozenset[str] = CONTATTO_UPDATE_COLS
_UPDATE_INDIRIZZO_RUOLO_KEYS: frozenset[str] = INDIRIZZO_RUOLO_UPDATE_COLS

# Validator stateless del dominio (solo il codice errore): condivisibile.
_V = PayloadValidator(validation_code=E_ANAG_VALIDAZIONE)

# La chiave di destinazione delle copie verso il ruolo: l'istanza su cui nasce
# la riga nuova, o assente/null per il ruolo.
_CAMPO_DESTINAZIONE_COPIA = "istanza_utility_id"

# Il corpo dei motivi del cambio di natura: la natura proposta (obbligatoria) e
# i tre campi della riga che la check legge. Gli stessi nomi del PATCH.
_MOTIVI_CAMBIO_NATURA_KEYS: frozenset[str] = frozenset({
    "tipo_soggetto_dettaglio_id", "partita_iva", "cliente_pa", "split_payment",
})


# Scopo: UN indirizzo nella forma che le madri del DB ricevono
#        (`fn_crea_indirizzo_soggetto`, `fn_crea_indirizzi_ruolo`, e attraverso
#        lei `fn_crea_fornitore` e `fn_crea_cliente`: la stessa grammatica,
#        `fn_indirizzo_elemento`), coi soli controlli di contratto: un elemento
#        che non e' un oggetto, gli id della via non positivi
#        (`richiedi_id_via_positivi`). Le stringhe vuote e i null valgono
#        assenti (null_vs_empty). La FORMA dell'elemento e la completezza della
#        via nuova non si ripetono qui (§21.7, 2026-11-26): le giudicano il
#        guard della tabella (`trgfn_indirizzi_guard_forma_libera`) e
#        `fn_create_indirizzo`, col campo.
def indirizzo_per_madre(ind: Any) -> dict[str, Any]:
    ErrorManager.require(
        isinstance(ind, dict),
        code=E_ANAG_VALIDAZIONE,
        message="Indirizzo non valido: atteso un oggetto.",
    )
    pulito = {
        k: v for k, v in ind.items()
        if v is not None and not (isinstance(v, str) and not v.strip())
    }
    richiedi_id_via_positivi(pulito)
    return pulito


# Scopo: UN indirizzo per le madri singolari (`fn_crea_indirizzo_soggetto`,
#        `fn_crea_indirizzo_ruolo`): il codice del tipo e' obbligatorio (il form
#        manda sempre quello) e poi `indirizzo_per_madre`. Sede unica del
#        pre-check delle due singolari (regola del 2, 2026-10-19).
def indirizzo_singolo_per_madre(payload: Any) -> dict[str, Any]:
    # Il tipo prima della via: e' il campo che dice che cosa si sta scrivendo.
    if isinstance(payload, dict):
        require_str(payload, "tipo_indirizzo_codice_interno", "Codice tipo indirizzo obbligatorio.")
    return indirizzo_per_madre(payload)


# Scopo: Gli indirizzi di un ruolo per la madre: `indirizzo_per_madre` per
#        elemento. `None` o un elenco vuoto: nessun indirizzo; un elenco che
#        non e' una lista e' un 400 (era un TypeError, cioe' un 500).
def indirizzi_per_madre(indirizzi_data: list[Any] | None) -> list[dict[str, Any]]:
    ErrorManager.require(
        indirizzi_data is None or isinstance(indirizzi_data, list),
        code=E_ANAG_VALIDAZIONE,
        message="Indirizzi non validi: attesa una lista.",
        context={"field": "indirizzi"},
    )
    return [indirizzo_per_madre(ind) for ind in indirizzi_data or []]


# Scopo: La terna di un verbo del soggetto (famiglia 1 di api.md §Capability di
#        riga) dai motivi della sua `fn_check_*`: il flag, il codice del primo
#        motivo, la sua chiave i18n e i parametri con nome della frase.
#        Lista vuota = azione ammessa.
# ⭐ Estratto il 2026-12-08 alla seconda occorrenza (regola del 2, ok Tid):
#    «Elimina i dati societari» e la finestra di correzione dell'identificativo
#    fiscale (B8 di brief-db-accessi-area-clienti). Lato SQL la stessa lettura e'
#    il BB `sql_lateral_primo_motivo`; qui la check si chiama dal repository.
# ⛔ Trasporta, non giudica: i motivi sono quelli del DB, nell'ordine del DB.
def _terna_primo_motivo(prefisso: str, motivi: list[dict[str, Any]]) -> dict[str, Any]:
    primo = motivi[0] if motivi else None
    return {
        prefisso: primo is None,
        f"{prefisso}_reason": primo.get("codice") if primo else None,
        f"{prefisso}_reason_key": primo.get("reason_key") if primo else None,
        f"{prefisso}_dettaglio": primo.get("dettaglio") if primo else None,
    }


class SoggettiService:
    """Service per gestione soggetti completa."""

    def __init__(self) -> None:
        self._repo = SoggettiRepository()
        self._ind = IndirizziRepository()
        self._conti = ContiBancariRepository()
        self._titoli_iva = TitoliIvaRepository()
        self._immagini = SoggettiImmaginiRepository()

    # =================================================================
    # Lista e dettaglio
    # =================================================================

    # Scopo: Lista paginata soggetti.
    def list_soggetti(self, **params: Any) -> tuple[list, int]:
        return self._repo.list_soggetti(**params)

    # Scopo: Risolve i filtri attivi della lista soggetti in dict
    #        {label_italiano: descrizione_leggibile} per l'header
    #        dell'export DEF-1. Stesso pattern di
    #        `ClientiService.resolve_filtri_export_label`: sostituisce il
    #        dump JSON opaco ("tipo_soggetto_dettaglio_id: 3") con
    #        etichette comprensibili ("Tipo: Persona Fisica").
    #
    #        Fallback: se il lookup non trova match (id obsoleto), usa
    #        "id=N" per non perdere informazione.
    def resolve_filtri_export_label(
        self,
        *,
        tipo_soggetto_dettaglio_id: int | None = None,
        da_verificare: bool | None = None,
    ) -> dict[str, Any]:
        out: dict[str, Any] = {}
        if tipo_soggetto_dettaglio_id is not None:
            desc = self._repo.get_tipo_soggetto_dettaglio_descrizione(
                tipo_soggetto_dettaglio_id,
            )
            out["Tipo"] = desc or f"id={tipo_soggetto_dettaglio_id}"
        if da_verificare is not None:
            out["Da verificare"] = format_bool(da_verificare)
        return out

    # Scopo: Dettaglio soggetto con contatti, indirizzi, ruoli e dati societari.
    #        Obiettivo: restituire tutto il necessario per popolare il drawer.
    #        emittente_ids filtra i ruoli CL per scope emittente (None = nessun filtro).
    #        non_editable_fields (Fase 6 B4): lista dei campi anagrafici
    #        che NON possono essere modificati per questo soggetto, calcolata
    #        dallo stato corrente. Il frontend usa questa lista invece di
    #        ricostruire la regola "CF/PIVA bloccati se valorizzati".
    #        figli_bloccati (D-SO-12, brief-db-be-fe-permessi-sotto-oggetti): i
    #        sotto-oggetti BLOCCATI per chi legge, che escono con la chiave
    #        vuota. ⛔ Senza default: chi serve la scheda (la view, il tool
    #        dell'AI) deve dire per chi la legge, o i figli escono a tutti.
    def get_soggetto(
        self, soggetto_id: str, emittente_ids: list[int] | None,
        *, figli_bloccati: Collection[Oggetto],
    ) -> dict[str, Any]:
        soggetto = require_found(self._repo.get_soggetto(soggetto_id), "Soggetto non trovato.")
        soggetto["contatti"] = (
            [] if OGGETTO_CONTATTO in figli_bloccati
            else self._repo.get_soggetto_contatti(soggetto_id)
        )
        soggetto["indirizzi"] = (
            [] if OGGETTO_INDIRIZZO in figli_bloccati
            else self._repo.get_soggetto_indirizzi(soggetto_id)
        )
        soggetto["ruoli"] = self._repo.get_soggetto_ruoli(soggetto_id, emittente_ids)
        soggetto["dati_societari"] = self._repo.get_dati_societari(soggetto_id)
        soggetto["conti_bancari"] = (
            [] if OGGETTO_CONTO_BANCARIO in figli_bloccati
            else self._conti.list_conti_soggetto(soggetto_id)
        )
        # Titoli IVA (I7/D10): composti qui come le altre sotto-entita', e non
        # chiesti a parte dal drawer. ⭐ Il riepilogo nella sezione del soggetto
        # arriva cosi' senza un round-trip in piu', esattamente come i conti.
        # ⚠️ Si scarta il totale, e non e' distrazione: qui i titoli sono una
        #    SOTTO-LISTA del soggetto e arrivano SENZA `limit`, quindi il totale
        #    coincide con `len()` di questa lista. Portarselo dietro in questo
        #    punto vorrebbe dire dichiarare un conteggio che nessuno legge.
        soggetto["titoli_iva"], _totale = self._titoli_iva.list_titoli_soggetto(
            soggetto_id,
        )
        soggetto["non_editable_fields"] = self._compute_non_editable_fields(soggetto)
        # Le nature proponibili in modifica, dalla regola del DB (K-3 di
        # brief-db-cambio-natura-soggetto): tutte, le non ammesse col motivo.
        soggetto["nature_proponibili"] = self._repo.nature_proponibili(soggetto_id)
        soggetto.update(self._capability_elimina_dati_societari(soggetto_id))
        soggetto.update(self._capability_correzione_id_fiscale(soggetto_id))
        soggetto.update(_terna_primo_motivo(
            "can_verifica_soggetto", self._repo.check_verifica_soggetto(soggetto_id)))
        # L'immagine (logo o foto): l'impronta, None se non c'e', e se chi legge
        # la puo' cambiare, dalla check che i verbi sollevano.
        soggetto["immagine_sha256"] = (self._immagini.get(soggetto_id) or {}).get("sha256")
        soggetto.update(_terna_primo_motivo(
            "can_modifica_immagine", self._immagini.check_modificabile(soggetto_id)))
        return soggetto

    # Scopo: La terna dell'azione «Elimina i dati societari» (famiglia 1 di
    #        api.md §Capability di riga): il flag, il codice del primo motivo,
    #        la sua chiave i18n e i parametri con nome della frase.
    # ⛔ Il backend TRASPORTA: il motivo e' quello della check che il verbo
    #    solleva (`fn_check_elimina_dati_societari`), mai ricalcolato qui.
    # ⚠️ Con niente da eliminare la check risponde `[]`: l'azione e' «ammessa»
    #    e la sezione vuota la nasconde da se' (non c'e' niente su cui farla).
    def _capability_elimina_dati_societari(self, soggetto_id: str) -> dict[str, Any]:
        return _terna_primo_motivo(
            "can_elimina_dati_societari", self._repo.check_elimina_dati_societari(soggetto_id))

    # Scopo: La terna della finestra di correzione dell'identificativo fiscale
    #        (brief-db-accessi-area-clienti §5.15.16 punto 8): il flag, il
    #        codice del primo motivo, la sua chiave i18n e i parametri della
    #        frase. Il form la mostra sotto CF, P.IVA e stato SPENTI.
    # ⛔ Il backend TRASPORTA: i motivi sono quelli di
    #    `fn_check_correzione_id_fiscale`, che il guard dei soggetti solleva.
    #    Quali campi sono spenti lo dice `non_editable_fields`, non questa
    #    terna: un campo vuoto si riempie anche a finestra chiusa, e il livello
    #    `TUTTO` (che la check non giudica) spegne i campi senza un motivo qui.
    def _capability_correzione_id_fiscale(self, soggetto_id: str) -> dict[str, Any]:
        return _terna_primo_motivo(
            "can_correggere_id_fiscale", self._repo.check_correzione_id_fiscale(soggetto_id))

    # Scopo: Computa la lista dei campi non modificabili per il soggetto in
    #        edit, tutta dal DB: il BB `compute_non_editable_fields` con il
    #        record porta i lock statici (`codice`) e quelli condizionali
    #        valutati sul soggetto (`dbops.fn_non_editable_fields`). Il
    #        frontend deriva cfDisabled/pivaDisabled da questa lista.
    # ⭐ CF e P.IVA gia' scritti non si cambiano e non si svuotano, salvo il
    #    SUPER_ADMIN (Tid, 2026-11-09, S-BE-3 di brief-db-revisione-dbops §32):
    #    la regola sta in `anagrafiche.fn_soggetto_id_fiscale_bloccato`, la
    #    applica il guard `trgfn_soggetti_guard_id_fiscale_immutabile`
    #    (`E_SOGGETTO_ID_FISCALE_IMMUTABILE`, campo = la colonna) e la dichiara
    #    `dbops.lock_columns_conditional`. Un campo vuoto resta riempibile.
    # ⛔ Fino al 2026-11-09 qui c'era un GAP («valorizzato → bloccato»): una
    #    seconda sede della regola, che per di piu' bloccava anche il
    #    SUPER_ADMIN, a cui il DB lascia la correzione.
    @staticmethod
    def _compute_non_editable_fields(soggetto: dict[str, Any]) -> list[str]:
        return compute_non_editable_fields(
            "anagrafiche", "soggetti", record_id=soggetto["id"],
        )

    # =================================================================
    # Creazione soggetto (orchestratore)
    # =================================================================

    # Scopo: Crea soggetto completo (PF o PG) con contatto e indirizzi.
    #        Determina il path (PF/PG) dal tipo_soggetto_dettaglio_id.
    #        Gli indirizzi li scrive la madre plurale del DB
    #        `anagrafiche.fn_crea_indirizzi_soggetto`: con auto_clone (vero di
    #        default) i tipi obbligatori del tipo di soggetto che mancano
    #        ricevono una copia del primo; un tipo gia' presente si salta.
    #        Tutto in una transazione: i trigger DEFERRED verificano al COMMIT.
    #        Risultato: UUID del soggetto creato.
    def create_soggetto(self, payload: dict[str, Any]) -> dict[str, Any]:
        from django.db import transaction

        tipo_id = _V.optional_int(payload, "tipo_soggetto_dettaglio_id")
        ErrorManager.require(tipo_id is not None, code=E_ANAG_VALIDAZIONE,
                             message="Tipo soggetto obbligatorio.")
        assert tipo_id is not None

        natura = self._repo.get_natura_by_tipo_id(tipo_id)
        ErrorManager.require(natura is not None, code=E_ANAG_VALIDAZIONE,
                             message="Tipo soggetto non valido.")
        assert natura is not None

        # I pre-check degli indirizzi PRIMA di scrivere, come in `assign_ruolo`.
        indirizzi = self._collect_indirizzi(payload)
        # ⚠️ Assente = vero; un valore non booleano e' un 400 (prima
        #    `bool(...)`: la stringa "false" accendeva la copia).
        copia_obbligatori = _V.optional_bool(payload, "auto_clone") is not False

        # Il guard del codice fiscale nomina la colonna (`comune_id`): il
        # campo torna sulla chiave del corpo (V-1, BB `campi_db_sul_corpo`).
        with campi_db_sul_corpo(CAMPI_PAYLOAD_SOGGETTO), transaction.atomic():
            if natura == "PF":
                soggetto_id = self._create_pf(payload, tipo_id)
            else:
                soggetto_id = self._create_pg(payload, tipo_id)

            if indirizzi:
                create_with_dedup(
                    lambda: self._repo.crea_indirizzi_soggetto(
                        soggetto_id, indirizzi, copia_obbligatori=copia_obbligatori,
                    ),
                    "Indirizzo duplicato per questo soggetto.",
                )

        return {"id": soggetto_id}

    # =================================================================
    # Aggiornamento soggetto
    # =================================================================

    # Scopo: Aggiorna campi soggetto e, se la PATCH porta `dati_societari`,
    #        crea o aggiorna i dati societari col verbo DB.
    # ⚠️ L'ORDINE e' parte del contratto (brief §8.3): prima l'UPDATE del
    #    soggetto, poi il verbo, nella STESSA transazione. Se cambia la natura,
    #    il guard della forma giuridica confronta la forma con la natura NUOVA,
    #    e il guard al COMMIT `trgfn_soggetti_guard_forma_giuridica_natura`
    #    vede le due scritture insieme. Invertite, una forma giusta per la
    #    natura nuova verrebbe rifiutata contro quella vecchia.
    def update_soggetto(self, soggetto_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        from django.db import transaction

        _V.validate_allowed_keys(
            payload, allowed=UPDATE_KEYS_SOGGETTO, message="Payload soggetto non valido.",
        )
        dati = self._normalizza_flag_fiscali(payload)
        ds_raw = dati.pop(_CHIAVE_DATI_SOCIETARI, None)
        dati_societari = (
            self._valida_dati_societari(ds_raw)
            if _CHIAVE_DATI_SOCIETARI in payload else None
        )
        # La stessa forma della creazione: «x» e' «X», non un rifiuto del CHECK.
        if "sesso" in dati:
            dati["sesso"] = _V.optional_upper(dati, "sesso")
        if "stato_id" in dati:
            # NOT NULL a DB: lo stato si corregge, non si toglie.
            dati["stato_id"] = _V.require_positive_int(dati, "stato_id")
        if "tipo_soggetto_dettaglio_id" in dati:
            # NOT NULL a DB per chi la scrive da qui: la natura si cambia, non si toglie.
            dati["tipo_soggetto_dettaglio_id"] = _V.require_positive_int(
                dati, "tipo_soggetto_dettaglio_id",
            )
        # ⚠️ Dopo la natura normalizzata: gli indirizzi si confrontano con un
        #    intero, non con la stringa che il client puo' aver mandato.
        indirizzi, indirizzi_ruoli = self._indirizzi_del_cambio_natura(soggetto_id, dati)
        # ⛔ Un PATCH senza campi e' un 400, non il 404 che dava l'UPDATE vuoto
        #    (Tid, 2026-10-20, brief-be-verifica-documentazione-api §A2). I dati
        #    societari contano come campo: `{"dati_societari": {}}` no.
        # ⛔ Al BB va la sezione GREZZA: quella validata ha sempre le dieci
        #    chiavi (a `None`), e il verbo e' a STATO INTERO — `{}` azzerava
        #    forma giuridica, REA, PEC e SDI rispondendo 200.
        _V.require_campi_da_aggiornare(
            dati, sotto_oggetti={_CHIAVE_DATI_SOCIETARI: ds_raw},
        )
        # Il campo del DB sulla chiave del corpo, come alla creazione (V-1).
        with campi_db_sul_corpo(CAMPI_PAYLOAD_SOGGETTO), transaction.atomic():
            # ⚠️ Con i soli dati societari non c'e' niente da scrivere sul
            #    soggetto: l'UPDATE vuoto risponderebbe «non trovato». Il
            #    soggetto inesistente lo dice allora il verbo
            #    (`E_DATI_SOCIETARI_SOGGETTO_NON_TROVATO`).
            if dati or dati_societari is None:
                update_with_dedup(
                    lambda: self._repo.update_soggetto(soggetto_id, dati),
                    "Codice fiscale o partita IVA duplicata.",
                    "Soggetto non trovato.",
                )
            if dati_societari is not None:
                # L'unicita' raggiungibile e' la coppia provincia/numero REA
                # (`uq_ds_prov_cea`; quella per soggetto la assorbe il verbo,
                # che aggiorna): col campo, l'operatore vede DOVE correggere.
                create_with_constraint_mapping(
                    lambda: self._repo.scrivi_dati_societari(soggetto_id, dati_societari),
                    _VINCOLO_REA_DUPLICATA,
                    default_message=_MSG_REA_DUPLICATA,
                )
            # ⚠️ Gli indirizzi DOPO la riga: il guard del tipo li giudica sulla
            #    natura del soggetto in quel momento, e un tipo che la natura di
            #    prima vietava si scrive solo a natura cambiata. Gli obbligatori
            #    (guard differiti) giudicano lo stato finale, al commit.
            # ⚠️ Senza la copia degli obbligatori: l'operatore scrive quelli che
            #    la lettura dei mancanti gli chiede, e una copia del primo
            #    indirizzo nei tipi mancanti li soddisferebbe al suo posto.
            if indirizzi:
                create_with_dedup(
                    lambda: self._repo.crea_indirizzi_soggetto(
                        soggetto_id, indirizzi, copia_obbligatori=False,
                    ),
                    "Indirizzo duplicato per questo soggetto.",
                )
            for soggetto_ruolo_id, elenco in indirizzi_ruoli:
                self.create_indirizzi_ruolo(soggetto_ruolo_id, elenco)
        return {"updated": True}

    # Scopo: Le due sotto-chiavi degli indirizzi del cambio di natura, tolte
    #        da `dati` e lette prima di scrivere: gli indirizzi del soggetto
    #        (`indirizzi_per_madre`) e, per ogni ruolo, il ruolo e i suoi.
    # ⛔ Accompagnano un CAMBIO DI NATURA, non lo sostituiscono: senza
    #    `tipo_soggetto_dettaglio_id`, o con la natura che il soggetto ha gia',
    #    sono un 400. Un indirizzo nuovo, fuori da li', si scrive dal suo
    #    endpoint, che giudica il tipo gia' presente e copia gli obbligatori.
    #    Fino al 2026-11-18 bastava la CHIAVE: la natura di oggi, rimandata,
    #    apriva una seconda porta di scrittura senza la copia.
    # ⛔ Il ruolo dev'essere DEL soggetto: un ruolo di un altro soggetto e' un
    #    400 sul campo, non una scrittura altrove; uno che non c'e' e' il 404 di
    #    `resolve_soggetto_id`, come negli endpoint del ruolo.
    def _indirizzi_del_cambio_natura(
        self, soggetto_id: str, dati: dict[str, Any],
    ) -> tuple[list[dict[str, Any]], list[tuple[int, list[Any]]]]:
        from django.db import connection

        from apps.anagrafiche.db._helpers import resolve_soggetto_id

        presenti = [k for k in (_CHIAVE_INDIRIZZI, _CHIAVE_INDIRIZZI_RUOLI) if k in dati]
        raw_soggetto = dati.pop(_CHIAVE_INDIRIZZI, None)
        raw_ruoli = dati.pop(_CHIAVE_INDIRIZZI_RUOLI, None)
        if not presenti:
            return [], []
        salvato = (
            require_found(self._repo.get_soggetto(soggetto_id), "Soggetto non trovato.")
            if "tipo_soggetto_dettaglio_id" in dati else None
        )
        ErrorManager.require(
            salvato is not None
            and dati["tipo_soggetto_dettaglio_id"] != salvato["tipo_soggetto_dettaglio_id"],
            code=E_ANAG_VALIDAZIONE,
            message="Gli indirizzi si mandano col cambio di natura.",
            context={"field": presenti[0]},
        )
        indirizzi = indirizzi_per_madre(raw_soggetto)

        def leggi_ruolo(voce: dict[str, Any], _indice: int) -> tuple[int, list[Any]]:
            _V.validate_allowed_keys(
                voce, allowed=_INDIRIZZI_RUOLO_VOCE_KEYS,
                message="Voce degli indirizzi del ruolo non valida.",
            )
            soggetto_ruolo_id = _V.require_positive_int(voce, "soggetto_ruolo_id")
            elenco = voce.get("indirizzi")
            # `raise_error` e' NoReturn: dopo il ramo il tipo e' la lista.
            if not isinstance(elenco, list):
                ErrorManager.raise_error(
                    code=E_ANAG_VALIDAZIONE,
                    message="Indirizzi del ruolo non validi: attesa una lista.",
                    context={"field": _CHIAVE_INDIRIZZI_RUOLI},
                )
            with connection.cursor() as cursor:
                proprietario = resolve_soggetto_id(cursor, soggetto_ruolo_id)
            ErrorManager.require(
                proprietario == str(soggetto_id),
                code=E_ANAG_VALIDAZIONE,
                message="Il ruolo indicato non e' di questo soggetto.",
                context={"field": _CHIAVE_INDIRIZZI_RUOLI, "soggetto_ruolo_id": soggetto_ruolo_id},
            )
            return soggetto_ruolo_id, elenco

        ruoli = (
            _V.voci(raw_ruoli, leggi_ruolo, campo=_CHIAVE_INDIRIZZI_RUOLI)
            if raw_ruoli is not None else []
        )
        return indirizzi, ruoli

    # Scopo: I motivi per cui il soggetto non passerebbe alla natura proposta,
    #        TUTTI e in ordine (K-4 di brief-db-cambio-natura-soggetto). Il
    #        rifiuto del PATCH porta solo il primo: l'elenco completo non
    #        viaggia nell'eccezione del DB (sta nel contesto di
    #        `dbops.error_log`), e il drawer lo chiede qui (decisione di Tid,
    #        2026-11-15: endpoint dei motivi, come `magazzino/righe/motivi/`).
    # ⭐ E' la STESSA check del guard (`fn_check_cambio_natura_soggetto`), coi
    #    valori proposti: cio' che si mostra e cio' che si rifiuta non possono
    #    divergere.
    # ⚠️ P.IVA e flag si leggono per PRESENZA, come nel PATCH: chiave assente =
    #    il valore salvato, perche' e' quello che il guard vedrebbe se il
    #    salvataggio non lo tocca.
    def motivi_cambio_natura(self, soggetto_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=_MOTIVI_CAMBIO_NATURA_KEYS,
            message="Payload dei motivi del cambio di natura non valido.",
        )
        dati = self._normalizza_flag_fiscali(payload)
        tipo_id = _V.require_positive_int(dati, "tipo_soggetto_dettaglio_id")
        # ⛔ Una natura inesistente la check la lascia passare (`[]`: «parla la
        #    FK» del PATCH). Qui non c'e' una FK che parli, e `[]` direbbe «il
        #    cambio passa» per un id che non esiste: si rifiuta col campo.
        ErrorManager.require(
            self._repo.get_natura_by_tipo_id(tipo_id) is not None,
            code=E_ANAG_VALIDAZIONE, message="Tipo soggetto non valido.",
            context={"field": "tipo_soggetto_dettaglio_id", "tipo_soggetto_dettaglio_id": tipo_id},
        )
        salvato = require_found(self._repo.get_soggetto(soggetto_id), "Soggetto non trovato.")
        proposto = {
            k: (dati[k] if k in dati else salvato.get(k))
            for k in ("partita_iva", "cliente_pa", "split_payment")
        }
        motivi = self._repo.check_cambio_natura(
            soggetto_id, tipo_soggetto_dettaglio_id=tipo_id, **proposto,
        )
        # Gli indirizzi che la natura proposta chiede e che il soggetto o i suoi
        # ruoli non hanno (R-7): il form li chiede, e il PATCH li porta. Stessa
        # sede dei due guard degli obbligatori: cio' che si chiede e cio' che
        # si rifiuterebbe al commit non divergono.
        return {
            "motivi": motivi,
            "indirizzi_mancanti": self._repo.indirizzi_obbligatori_mancanti(soggetto_id, tipo_id),
        }

    # Scopo: Elimina a mano i dati societari del soggetto (D-7 di
    #        brief-db-cambio-natura-soggetto): la strada per una ditta che
    #        diventa privato, separata dal cambio di natura. Il verbo del DB
    #        rifiuta se la natura attuale li richiede
    #        (`E_DATI_SOCIETARI_NON_ELIMINABILI`, 409).
    #        Risultato: `{"eliminati": bool}`, falso = non c'era niente.
    def elimina_dati_societari(self, soggetto_id: str) -> dict[str, Any]:
        from django.db import transaction

        self._require_soggetto_exists(soggetto_id)
        with transaction.atomic():
            eliminati = self._repo.elimina_dati_societari(soggetto_id)
        return {"eliminati": eliminati}

    # Scopo: «Verifica» il soggetto (punto 7 di brief-db-accessi-area-clienti):
    #        il verbo `fn_verifica_soggetto` spegne `da_verificare`. Livello
    #        `TUTTO` sul cliente e un conto del soggetto con l'azienda di chi
    #        agisce li giudica il verbo (`E_SOGGETTO_VERIFICA_FUORI_AZIENDA`).
    # ⚠️ `verificato` = il segno era acceso e ora e' spento; `false` = era gia'
    #    spento (il gesto ripetuto non e' un errore).
    def verifica_soggetto(self, soggetto_id: str) -> dict[str, Any]:
        from django.db import transaction

        self._require_soggetto_exists(soggetto_id)
        with transaction.atomic():
            verificato = self._repo.verifica_soggetto(soggetto_id)
        return {"verificato": verificato}

    # Scopo: Valida la sezione `dati_societari` della PATCH e della creazione
    #        (contratto: un oggetto con le sole chiavi del verbo) e ne
    #        restituisce i parametri.
    # ⚠️ Solo la FORMA dei valori. Cosa e' ammesso (la forma per la natura, REA e
    #    capitale per la forma, il recapito per il canale FE) lo giudicano i
    #    trigger di `anagrafiche.dati_societari`, che accendono il campo: una
    #    copia qui sarebbe una seconda sede delle stesse regole.
    # ⚠️ `socio_unico` e `liquidazione` restano testo: il valore lo valida il
    #    cast all'enum nel repository, come in creazione. Scriverne l'elenco
    #    qui sarebbe una copia dell'enum del DB.
    @staticmethod
    def _valida_dati_societari(raw: Any) -> dict[str, Any]:
        ErrorManager.require(
            isinstance(raw, dict),
            code=E_ANAG_VALIDAZIONE,
            message="Dati societari non validi: atteso un oggetto.",
            detail=f"dati_societari={type(raw).__name__}",
            context={"field": _CHIAVE_DATI_SOCIETARI},
        )
        assert isinstance(raw, dict)
        _V.validate_allowed_keys(
            raw, allowed=DATI_SOCIETARI_KEYS, message="Dati societari non validi.",
        )
        return {
            "forma_giuridica_id": _V.optional_positive_int(raw, "forma_giuridica_id"),
            "id_prov_iscri_rea": _V.optional_positive_int(raw, "id_prov_iscri_rea"),
            "iscrizione_rea": _V.optional_string(raw, "iscrizione_rea"),
            "capitale_sociale": _V.optional_decimal(raw, "capitale_sociale"),
            "socio_unico": _V.optional_upper(raw, "socio_unico"),
            "liquidazione": _V.optional_upper(raw, "liquidazione"),
            "destinatario_fe": _V.optional_upper(raw, "destinatario_fe"),
            "pec_fatturazione": _V.optional_string(raw, "pec_fatturazione"),
            "codice_sdi": _V.optional_string(raw, "codice_sdi"),
            "data_costituzione": _V.optional_date(raw, "data_costituzione"),
        }

    # Scopo: La sezione `dati_societari` di un soggetto che NASCE, per le due
    #        porte di creazione. Chiave assente = nessuna sezione (`None`);
    #        presente = lo stesso contratto della PATCH.
    # ⚠️ Dal 2026-10-22 (brief-db-dati-societari-in-creazione §6) anche la PG
    #    passa di qui: prima leggeva la sezione chiave per chiave, e una chiave
    #    ignota, un `null` o un valore malformato passavano o sparivano senza
    #    errore. QUANDO la sezione si scrive (policy, almeno un campo) lo decide
    #    il DB (`fn_scrivi_dati_societari_alla_nascita`), non questo metodo.
    @classmethod
    def _dati_societari_in_creazione(cls, payload: dict[str, Any]) -> dict[str, Any] | None:
        if _CHIAVE_DATI_SOCIETARI not in payload:
            return None
        return cls._valida_dati_societari(payload[_CHIAVE_DATI_SOCIETARI])

    # Scopo: Valida e normalizza i due flag di regime fiscale (I0/D8).
    #        Perimetro: `split_payment` e `cliente_pa`, `character(1)` NOT NULL
    #        con CHECK ('S','N') a DB.
    # Risultato: una COPIA del payload con i due flag normalizzati a 'S'/'N'.
    # ⚠️ Ritorna una copia e non muta l'originale, ed e' deliberato: il payload
    #    che arriva qui e' `request.data` della view — mutarlo significherebbe
    #    modificare l'input del chiamante da dentro una funzione che si chiama
    #    «valida», cioe' un effetto collaterale che il nome non annuncia
    #    (`feedback_estrarre_non_condividere_stato`). E su un `QueryDict`
    #    immutabile l'assegnamento solleverebbe.
    # ⚠️ Il guard NON e' ridondante rispetto al CHECK: dice QUALE campo e con
    #    quali valori ammessi. Senza, il CHECK uscirebbe come validazione
    #    generica (`rifiuto_integrita`, dal 2026-10-07; prima ancora
    #    `update_with_dedup` lo traduceva in «Codice fiscale o partita IVA
    #    duplicata», un messaggio che affermava il falso).
    #    Il CHECK a DB resta la difesa dura (defense-in-depth).
    # ⭐ E il valore sbagliato non e' innocuo: la colonna accetterebbe 'Y', 't',
    #    '1' o uno spazio, e ognuno si comporterebbe come «non applicare lo
    #    split» al primo `= 'S'` — un errore fiscale silenzioso, nella direzione
    #    peggiore.
    @staticmethod
    def _normalizza_flag_fiscali(payload: dict[str, Any]) -> dict[str, Any]:
        dati = dict(payload)
        for key in _FLAG_FISCALI_SOGGETTO:
            if key not in dati:
                continue
            val = dati[key]
            ErrorManager.require(
                isinstance(val, str) and val.strip().upper() in _FLAG_FISCALI_VALORI,
                code=E_ANAG_VALIDAZIONE,
                message=f"Valore non ammesso per {key}: attesi 'S' o 'N'.",
                detail=f"{key}={val!r}",
            )
            dati[key] = val.strip().upper()
        return dati

    # =================================================================
    # Contatti
    # =================================================================

    # Scopo: Lista contatti di un soggetto.
    def get_soggetto_contatti(self, soggetto_id: str) -> list[dict[str, Any]]:
        self._require_soggetto_exists(soggetto_id)
        return self._repo.get_soggetto_contatti(soggetto_id)

    # Scopo: Crea contatto per un soggetto con validazione.
    # ⚠️ Fino al 2026-10-09 non pretendeva il tipo contatto e non traduceva
    #    l'unicita' per tipo: tutti e due arrivavano come `E_DATABASE` (BB
    #    `crea_contatto_validato`, regola del 2).
    def create_contatto(self, soggetto_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        self._require_soggetto_exists(soggetto_id)
        return crea_contatto_validato(self._repo, soggetto_id, payload)

    # Scopo: Crea un contatto del RUOLO (eventualmente per un'istanza).
    #        Fino al 2026-10-09 la creazione stava nella view
    #        `RuoloContattiView.post`, senza la regola del contatto valido.
    def create_contatto_ruolo(self, soggetto_ruolo_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        from django.db import connection

        from apps.anagrafiche.db._helpers import resolve_soggetto_id

        with connection.cursor() as cursor:
            soggetto_id = resolve_soggetto_id(cursor, soggetto_ruolo_id)
        return crea_contatto_validato(
            self._repo, soggetto_id, payload,
            soggetto_ruolo_id=soggetto_ruolo_id,
            istanza_utility_id=_V.optional_int(payload, "istanza_utility_id"),
        )

    # Scopo: Aggiorna contatto esistente con verifica ownership.
    def update_contatto(self, contatto_id: int, payload: dict[str, Any],
                        soggetto_id: str | None = None) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=_UPDATE_CONTATTO_KEYS, message="Payload contatto non valido.",
        )
        # ⛔ Un PATCH senza campi e' un 400, non il 404 che dava l'UPDATE vuoto
        #    (Tid, 2026-10-20, brief-be-verifica-documentazione-api §A2).
        _V.require_campi_da_aggiornare(payload)
        # Un tipo gia' usato nel contesto urta uno dei tre indici: tradotto sul
        # campo (`VINCOLI_CONTATTO`, la sede della modifica diretta).
        updated = create_with_constraint_mapping(
            lambda: self._repo.update_contatto(contatto_id, payload, soggetto_id=soggetto_id),
            VINCOLI_CONTATTO,
        )
        ErrorManager.require(updated, code=E_ANAG_NOT_FOUND,
                             message="Contatto non trovato.")
        return {"updated": True}

    # Scopo: Aggiorna un contatto del RUOLO con ownership check sul ruolo.
    # ⚠️ Fino al 2026-09-26 la view chiamava il repository direttamente con
    #    `request.data`: nessuno validava le chiavi, e il repository scartava in
    #    silenzio quelle fuori lista. Ora il contratto sta qui (400).
    def update_contatto_ruolo(
        self, soggetto_ruolo_id: int, contatto_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=_UPDATE_CONTATTO_KEYS, message="Payload contatto non valido.",
        )
        # ⛔ Un PATCH senza campi e' un 400, non il 404 che dava l'UPDATE vuoto
        #    (Tid, 2026-10-20, brief-be-verifica-documentazione-api §A2).
        _V.require_campi_da_aggiornare(payload)
        updated = create_with_constraint_mapping(
            lambda: self._repo.update_contatto(
                contatto_id, payload, soggetto_ruolo_id=soggetto_ruolo_id,
            ),
            VINCOLI_CONTATTO,
        )
        ErrorManager.require(updated, code=E_ANAG_NOT_FOUND,
                             message="Contatto non trovato o non appartiene al ruolo.")
        return {"updated": True}

    # Scopo: «Rendi predefinito» un contatto del soggetto, nel suo contesto.
    #        E' l'unico modo di cambiare il predefinito: il segno non si toglie
    #        e il predefinito non si cancella finche' ha altri contatti accanto
    #        (i due rifiuti li da' il DB, D-T7b-2, brief-db-revisione-anagrafiche
    #        §22.6). Il predefinito di prima lo perde da se'.
    def rendi_predefinito_contatto(self, soggetto_id: str, contatto_id: int) -> dict[str, Any]:
        self._require_soggetto_exists(soggetto_id)
        updated = self._repo.rendi_predefinito_contatto(contatto_id, soggetto_id=soggetto_id)
        ErrorManager.require(updated, code=E_ANAG_NOT_FOUND,
                             message="Contatto non trovato.")
        return {"is_default": True}

    # Scopo: «Rendi predefinito» un contatto del RUOLO (anche per un'istanza),
    #        con ownership check sul ruolo. Gemello di `rendi_predefinito_contatto`.
    def rendi_predefinito_contatto_ruolo(
        self, soggetto_ruolo_id: int, contatto_id: int,
    ) -> dict[str, Any]:
        updated = self._repo.rendi_predefinito_contatto(
            contatto_id, soggetto_ruolo_id=soggetto_ruolo_id,
        )
        ErrorManager.require(updated, code=E_ANAG_NOT_FOUND,
                             message="Contatto non trovato o non appartiene al ruolo.")
        return {"is_default": True}

    # Scopo: Aggiorna un indirizzo del RUOLO con ownership check sul ruolo.
    #        Stessa storia di `update_contatto_ruolo`: la view scriveva
    #        `request.data` direttamente nel repository (2026-09-26).
    def update_indirizzo_ruolo(
        self, soggetto_ruolo_id: int, indirizzo_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=_UPDATE_INDIRIZZO_RUOLO_KEYS,
            message="Payload indirizzo non valido.",
        )
        # ⛔ Un PATCH senza campi e' un 400, non il 404 che dava l'UPDATE vuoto
        #    (Tid, 2026-10-20, brief-be-verifica-documentazione-api §A2).
        _V.require_campi_da_aggiornare(payload)
        updated = self._repo.update_indirizzo_ruolo(indirizzo_id, soggetto_ruolo_id, payload)
        ErrorManager.require(
            updated, code=E_ANAG_NOT_FOUND,
            message="Indirizzo non trovato o non appartiene al ruolo.",
        )
        return {"updated": True}

    # Scopo: Elimina contatto con ownership check.
    def delete_contatto(self, soggetto_id: str, contatto_id: int) -> dict[str, Any]:
        self._require_soggetto_exists(soggetto_id)
        deleted = self._repo.delete_contatto(contatto_id, soggetto_id=soggetto_id)
        ErrorManager.require(deleted, code=E_ANAG_NOT_FOUND,
                             message="Contatto non trovato.")
        return {"deleted": True}

    # Scopo: Elimina un contatto del RUOLO (anche per un'istanza), con
    #        ownership check sul ruolo. Gemello di `delete_contatto`; l'ultimo
    #        contatto del soggetto lo rifiuta il DB (`E_SOGGETTO_NO_CONTATTI`).
    #        Fino al 2026-12-02 stava nella view `RuoloContattiDetailView.delete`.
    def delete_contatto_ruolo(self, soggetto_ruolo_id: int, contatto_id: int) -> dict[str, Any]:
        deleted = self._repo.delete_contatto(contatto_id, soggetto_ruolo_id=soggetto_ruolo_id)
        ErrorManager.require(deleted, code=E_ANAG_NOT_FOUND,
                             message="Contatto non trovato o non appartiene al ruolo.")
        return {"deleted": True}

    # Scopo: La lista dei contatti del RUOLO, a cascata per tipo: per ogni tipo
    #        vince il livello piu' vicino (istanza, poi ruolo, poi soggetto). I
    #        contatti di istanza e ruolo sono modificabili da qui
    #        (`contatti_ruolo`), quelli del soggetto si vedono soltanto
    #        (`contatti_soggetto`). Ruolo inesistente = 404.
    #        Fino al 2026-12-02 stava nella view `RuoloContattiView.get`.
    def get_contatti_ruolo(
        self, soggetto_ruolo_id: int, istanza_utility_id: int | None,
    ) -> dict[str, list[dict[str, Any]]]:
        from django.db import connection

        from apps.anagrafiche.db._helpers import resolve_soggetto_id

        with connection.cursor() as cursor:
            soggetto_id = resolve_soggetto_id(cursor, soggetto_ruolo_id)
        tipi_coperti: set[int] = set()
        editabili: list[dict[str, Any]] = []
        del_soggetto: list[dict[str, Any]] = []
        # I livelli arrivano in ordine, e in un livello un tipo c'e' una volta
        # sola (gli indici `uq_contatti_*_tipo`): il primo di un tipo vince.
        for c in self._repo.list_contatti_livelli_ruolo(
            soggetto_ruolo_id, soggetto_id, istanza_utility_id,
        ):
            if c["tipo_contatto_id"] in tipi_coperti:
                continue
            tipi_coperti.add(c["tipo_contatto_id"])
            (del_soggetto if c["fonte"] == "soggetto" else editabili).append(c)
        return {"contatti_ruolo": editabili, "contatti_soggetto": del_soggetto}

    # =================================================================
    # Indirizzi soggetto
    # =================================================================

    # Scopo: Lista indirizzi layer soggetto.
    def get_soggetto_indirizzi(self, soggetto_id: str) -> list[dict[str, Any]]:
        self._require_soggetto_exists(soggetto_id)
        return self._repo.get_soggetto_indirizzi(soggetto_id)

    # Scopo: Il picker dei tipi di indirizzo del soggetto salvato
    #        («Aggiungi», e i tipi in cui copiare un indirizzo): ogni tipo, con
    #        `obbligatorio`, `ammesso` e il motivo di chi non lo e' (il tipo che
    #        il soggetto ha gia', quello che la natura non prevede). La lettura
    #        e' il BB `LookupRepository.list_tipi_indirizzo_proponibili` (R-2 di
    #        brief-db-copia-indirizzo-soggetto).
    def get_tipi_indirizzo_proponibili_soggetto(self, soggetto_id: str) -> list[dict[str, Any]]:
        from apps.core.db.lookup_repository import LookupRepository

        self._require_soggetto_exists(soggetto_id)
        return LookupRepository().list_tipi_indirizzo_proponibili("soggetto", soggetto_id)

    # Scopo: Il picker dei tipi di indirizzo del ruolo salvato, sul ruolo
    #        (`istanza_utility_id` None) o su una sua istanza: la chiave
    #        (ruolo, istanza) e' quella su cui la madre di creazione giudica il
    #        tipo gia' presente. Ruolo inesistente = 404.
    def get_tipi_indirizzo_proponibili_ruolo(
        self, soggetto_ruolo_id: int, istanza_utility_id: int | None,
    ) -> list[dict[str, Any]]:
        from django.db import connection

        from apps.anagrafiche.db._helpers import resolve_soggetto_id
        from apps.core.db.lookup_repository import LookupRepository

        with connection.cursor() as cursor:
            resolve_soggetto_id(cursor, soggetto_ruolo_id)
        return LookupRepository().list_tipi_indirizzo_proponibili(
            "ruolo", soggetto_ruolo_id, istanza_utility_id,
        )

    # Scopo: «Copia come…» (R-1 di brief-db-copia-indirizzo-soggetto): un
    #        indirizzo del soggetto copiato in altri tipi dal verbo del DB, che
    #        verifica sorgente, tipi e permesso di scrittura della riga.
    #        Ritorna gli id delle righe nuove, nell'ordine dei tipi.
    def copia_indirizzo_soggetto(
        self, soggetto_id: str, indirizzo_soggetto_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        from django.db import transaction

        tipi = self._tipi_da_copiare(payload)
        self._require_soggetto_exists(soggetto_id)
        with transaction.atomic():
            ids = self._repo.copia_indirizzo_soggetto(soggetto_id, indirizzo_soggetto_id, tipi)
        return {"ids": ids}

    # Scopo: La copia di un indirizzo del RUOLO (brief-db-copia-indirizzo-
    #        destinazione, D-1): la sorgente sta in qualunque chiave del ruolo,
    #        la copia va sulla chiave di destinazione del corpo
    #        (`istanza_utility_id`; assente o null = il ruolo). L'istanza di un
    #        altro soggetto la rifiuta il guard del DB.
    def copia_indirizzo_ruolo(
        self, soggetto_ruolo_id: int, indirizzo_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        from django.db import transaction

        tipi = self._tipi_da_copiare(payload, con_destinazione=True)
        destinazione = _V.optional_positive_int(payload, _CAMPO_DESTINAZIONE_COPIA)
        with transaction.atomic():
            ids = self._repo.copia_indirizzo_ruolo(soggetto_ruolo_id, indirizzo_id, tipi, destinazione)
        return {"ids": ids}

    # Scopo: Il gemello dal SOGGETTO al ruolo (D-2): un indirizzo del soggetto
    #        del ruolo copiato sulla chiave di destinazione del ruolo. Stesso
    #        corpo della copia del ruolo.
    def copia_indirizzo_soggetto_su_ruolo(
        self, soggetto_ruolo_id: int, indirizzo_soggetto_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        from django.db import transaction

        tipi = self._tipi_da_copiare(payload, con_destinazione=True)
        destinazione = _V.optional_positive_int(payload, _CAMPO_DESTINAZIONE_COPIA)
        with transaction.atomic():
            ids = self._repo.copia_indirizzo_soggetto_su_ruolo(
                soggetto_ruolo_id, indirizzo_soggetto_id, tipi, destinazione,
            )
        return {"ids": ids}

    # Scopo: I tipi del corpo della copia, uguali sui tre verbi:
    #        `tipi_indirizzo_codice_interno`, una lista non vuota di codici.
    #        Le copie verso il ruolo (`con_destinazione`) ammettono anche la
    #        chiave di destinazione. Un corpo sbagliato e' un 400 sul campo; a
    #        DB arriverebbe come `E_SCRIPT_CHIAMATA_NON_VALIDA`, un errore tecnico.
    # ⚠️ Solo la FORMA: un tipo inesistente, ripetuto, gia' presente o non
    #    ammesso lo dice il verbo, col suo codice.
    @staticmethod
    def _tipi_da_copiare(payload: dict[str, Any], *, con_destinazione: bool = False) -> list[str]:
        campo = "tipi_indirizzo_codice_interno"
        ammesse = {campo, _CAMPO_DESTINAZIONE_COPIA} if con_destinazione else {campo}
        _V.validate_allowed_keys(payload, allowed=frozenset(ammesse))
        tipi = payload.get(campo)
        ErrorManager.require(
            isinstance(tipi, list) and len(tipi) > 0
            and all(isinstance(t, str) and t.strip() for t in tipi),
            code=E_ANAG_VALIDAZIONE,
            message="Indicare almeno un tipo di indirizzo in cui copiare.",
            context={"field": campo},
        )
        assert isinstance(tipi, list)
        return [t.strip() for t in tipi]

    # Scopo: Crea indirizzo soggetto con validazione tipo.
    def create_indirizzo_soggetto(self, soggetto_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        from django.db import transaction
        self._require_soggetto_exists(soggetto_id)
        with transaction.atomic():
            sog_id = self._create_indirizzo(soggetto_id, payload)
        return {"id": sog_id}

    # Scopo: Sostituisce un indirizzo soggetto: elimina il vecchio, crea il nuovo.
    #        Per l'utente e' una "modifica", ma dietro e' delete + create
    #        perche' indirizzi_dettaglio e' condiviso.
    def replace_indirizzo_soggetto(
        self, soggetto_id: str, indirizzo_soggetto_id: int, payload: dict[str, Any]
    ) -> dict[str, Any]:
        from django.db import transaction
        self._require_soggetto_exists(soggetto_id)
        with transaction.atomic():
            deleted = self._repo.delete_indirizzo_soggetto(indirizzo_soggetto_id, soggetto_id)
            ErrorManager.require(deleted, code=E_ANAG_NOT_FOUND, message="Indirizzo soggetto non trovato.")
            sog_id = self._create_indirizzo(soggetto_id, payload)
        return {"id": sog_id}

    # Scopo: Elimina un indirizzo soggetto.
    def delete_indirizzo_soggetto(self, soggetto_id: str, indirizzo_soggetto_id: int) -> dict[str, Any]:
        self._require_soggetto_exists(soggetto_id)
        deleted = self._repo.delete_indirizzo_soggetto(indirizzo_soggetto_id, soggetto_id)
        ErrorManager.require(deleted, code=E_ANAG_NOT_FOUND, message="Indirizzo soggetto non trovato.")
        return {"deleted": True}

    # =================================================================
    # Ruoli
    # =================================================================

    # Scopo: Il cancello dei FIGLI di un ruolo (contatti, indirizzi, conti):
    #        `E_ANAG_NOT_FOUND` se il ruolo non esiste o chi e' in sessione non
    #        lo vede. Una risposta sola per i due casi: distinguerli direbbe che
    #        il ruolo esiste altrove.
    def richiedi_ruolo_in_perimetro(self, soggetto_ruolo_id: int) -> None:
        ErrorManager.require(
            self._repo.ruolo_in_perimetro(soggetto_ruolo_id),
            code=E_ANAG_NOT_FOUND,
            message="Ruolo non trovato.",
            context={"soggetto_ruolo_id": soggetto_ruolo_id},
        )

    # Scopo: Lista ruoli di un soggetto con filtro scope emittente su CL.
    def get_soggetto_ruoli(
        self, soggetto_id: str, emittente_ids: list[int] | None,
    ) -> list[dict[str, Any]]:
        self._require_soggetto_exists(soggetto_id)
        return self._repo.get_soggetto_ruoli(soggetto_id, emittente_ids)

    # Scopo: Lookup ricco contesto pratica — una riga per soggetto_ruolo +
    #        riga "senza ruolo" per i soggetti privi di qualunque ruolo (senza
    #        istanze: il ruolo CLIENTE nasce con la prima, D-3 di
    #        brief-db-istanza-nasce-col-ba). Mirror del pattern
    #        BillingAccountService.search_lookup.
    def search_ruoli_lookup(
        self,
        *,
        q: str,
        tipo_ruolo: str | None = None,
        emittente_ids: list[int] | None = None,
        limit: int = _LOOKUP_DEFAULT_LIMIT,
        con_ruolo: bool = False,
        solo_utilizzabili: bool = False,
    ) -> dict[str, Any]:
        function_name = "anagrafiche.soggetti_service.search_ruoli_lookup"
        cleaned_q = q.strip() if isinstance(q, str) else ""
        ErrorManager.require(
            len(cleaned_q) >= _LOOKUP_MIN_QUERY_LENGTH,
            code="E_ANAG_VALIDAZIONE",
            message="Parametro di ricerca troppo corto.",
            detail=f"q deve avere almeno {_LOOKUP_MIN_QUERY_LENGTH} caratteri.",
            context={"q_len": len(cleaned_q)},
            function_name=function_name,
            log_to_db=False,
        )
        # Il tipo ruolo e' il `codice_interno`, chiave tecnica: si confronta ESATTA, niente maiuscolo (Tid, 2026-11-04, brief-be-codice-maiuscolo §7.2).
        cleaned_tipo = tipo_ruolo.strip() if tipo_ruolo else None

        # Cap di sicurezza sul limit — default 20, max 50.
        if limit is None or limit <= 0:
            effective_limit = _LOOKUP_DEFAULT_LIMIT
        else:
            effective_limit = min(int(limit), _LOOKUP_MAX_LIMIT)

        results, total_count = self._repo.search_ruoli_lookup(
            q=cleaned_q,
            tipo_ruolo=cleaned_tipo,
            emittente_ids=emittente_ids,
            limit=effective_limit,
            con_ruolo=con_ruolo,
            solo_utilizzabili=solo_utilizzabili,
        )
        return {
            "results": results,
            "total_count": total_count,
            "limit": effective_limit,
        }

    # Scopo: Restore by-id del lookup contesto pratica
    #        (feedback_autocomplete_restore). Esattamente UNA delle due chiavi:
    #        soggetto_ruolo_id (riga ruolo) o soggetto_id (riga "senza ruolo").
    # Perimetro: lo scope emittente del chiamante, con la stessa regola della
    #        ricerca (sulla riga «senza ruolo» piu' larga, di proposito: vedi
    #        `SoggettiRepository.get_ruolo_lookup_by_id`); fuori scope e'
    #        E_ANAG_NOT_FOUND come un id inesistente.
    def get_ruoli_lookup_by_id(
        self,
        *,
        soggetto_ruolo_id: int | None = None,
        soggetto_id: str | None = None,
        emittente_ids: list[int] | None,
    ) -> dict[str, Any]:
        function_name = "anagrafiche.soggetti_service.get_ruoli_lookup_by_id"
        ErrorManager.require(
            (soggetto_ruolo_id is not None) != (soggetto_id is not None),
            code="E_ANAG_VALIDAZIONE",
            message="Chiave di restore non valida.",
            detail="Indicare esattamente uno tra soggetto_ruolo_id e soggetto_id.",
            context={
                "soggetto_ruolo_id": soggetto_ruolo_id,
                "soggetto_id": soggetto_id,
            },
            function_name=function_name,
            log_to_db=False,
        )
        if soggetto_ruolo_id is not None:
            valid_id = (
                isinstance(soggetto_ruolo_id, int)
                and not isinstance(soggetto_ruolo_id, bool)
                and soggetto_ruolo_id > 0
            )
            ErrorManager.require(
                valid_id,
                code="E_ANAG_VALIDAZIONE",
                message="soggetto_ruolo_id non valido.",
                detail="soggetto_ruolo_id deve essere un intero positivo.",
                context={"soggetto_ruolo_id": soggetto_ruolo_id},
                function_name=function_name,
                log_to_db=False,
            )
        else:
            # Formato UUID validato qui: un malformato esploderebbe sul cast
            # ::uuid del repository con un errore DB non parlante.
            try:
                uuid.UUID(str(soggetto_id))
            except (ValueError, TypeError):
                ErrorManager.raise_error(
                    code="E_ANAG_VALIDAZIONE",
                    message="soggetto_id non valido.",
                    detail="soggetto_id deve essere un UUID.",
                    context={"soggetto_id": soggetto_id},
                    function_name=function_name,
                    log_to_db=False,
                )
        result = self._repo.get_ruolo_lookup_by_id(
            soggetto_ruolo_id=soggetto_ruolo_id,
            soggetto_id=soggetto_id,
            emittente_ids=emittente_ids,
        )
        ErrorManager.require(
            result is not None,
            code="E_ANAG_NOT_FOUND",
            message="Contesto soggetto/ruolo non trovato.",
            detail=f"soggetto_ruolo_id={soggetto_ruolo_id}, soggetto_id={soggetto_id}",
            context={
                "soggetto_ruolo_id": soggetto_ruolo_id,
                "soggetto_id": soggetto_id,
            },
            function_name=function_name,
            log_to_db=False,
        )
        assert result is not None
        return result

    # Scopo: Assegna ruolo a soggetto (idempotente).
    # ⛔ I ruoli con un FLUSSO DEDICATO non nascono da qui (decisione di Tid,
    #    2026-10-09): il ruolo e' solo il primo anello della loro catena.
    #    Un CL nasce con la prima istanza e il suo billing account (flusso
    #    Clienti): creato «nudo» da qui non aveva clienti, e un operatore con
    #    emittente non lo vedeva nemmeno (scope CL). Stesso discorso per FO
    #    (condizioni d'acquisto), EF (emittente fiscale) e RIS_UMANA (rapporto
    #    di lavoro, operatore).
    # ⛔ Gli indirizzi obbligatori di un ruolo (matrice
    #    `config.tipi_ruolo_tipi_indirizzo`, es. SEDELEG e FATT per GE) sono
    #    indirizzi DEL RUOLO, non del soggetto: li pretende il guard differito
    #    `trgfn_soggetti_ruoli_guard_indirizzi_required` al COMMIT. Fino al
    #    2026-10-09 questo endpoint non li accettava, e un ruolo che ne ha di
    #    obbligatori non poteva nascere. Stessa catena dei flussi
    #    clienti/fornitori: ruolo, poi `create_indirizzi_ruolo` (auto-clone del
    #    primo per gli obbligatori mancanti), una transazione.
    def assign_ruolo(self, soggetto_id: str, payload: dict[str, Any]) -> dict[str, Any]:
        from django.db import transaction

        self._require_soggetto_exists(soggetto_id)
        codice_ruolo = require_str(payload, "codice_ruolo", "Codice ruolo obbligatorio.")
        # `CLIENTE` o `CL`: la chiave e' il codice interno (None = sconosciuto,
        # lo rifiuta la funzione DB col suo codice).
        tipo = self._repo.resolve_tipo_ruolo(codice_ruolo)
        codice_interno = str(tipo["codice_interno"]) if tipo else None
        if tipo and codice_interno in _RUOLI_CON_FLUSSO_DEDICATO:
            ErrorManager.raise_error(
                code=E_ANAG_VALIDAZIONE,
                message=(
                    f"Il ruolo {tipo['descrizione']} non si assegna da qui: "
                    "ha un flusso di creazione dedicato."
                ),
                context={"field": "codice_ruolo", "codice_ruolo": tipo["codice"]},
            )
        indirizzi = self._collect_indirizzi(payload)
        with transaction.atomic():
            ruolo_id = create_with_dedup(
                lambda: self._repo.assign_ruolo(soggetto_id, codice_interno or codice_ruolo),
                "Ruolo gia' assegnato.",
            )
            if indirizzi:
                self.create_indirizzi_ruolo(ruolo_id, indirizzi)
        return {"id": ruolo_id}

    # =================================================================
    # Utility
    # =================================================================

    # Scopo: Validazione CF (coerenza coi dati della persona + duplicato) e
    #        P.IVA (duplicato). Ritorna warnings e errors per il feedback
    #        immediato nel frontend: e' un REFERTO (200), non un rifiuto.
    # ⛔ La coerenza la dice il DB (`script.fn_check_codice_fiscale_coerente`,
    #    sede unica della regola, la stessa del guard che rifiuta al
    #    salvataggio). Fino al 2026-12-07 la diceva una copia Python
    #    (`valida_cf_congruenza_it`), che non conosceva cognome e nome e non
    #    leggeva il luogo di chi e' nato all'estero (D15 di
    #    brief-db-accessi-area-clienti §5.15.16).
    #    Ogni motivo: `field` = codice_fiscale (dove il FE mostra il referto),
    #    `campo` = il dato che non torna, `codice` = `E_CF_INCOERENTE_*`, e la
    #    frase senza valori del registro degli errori.
    def valida_cf_piva(self, payload: dict[str, Any]) -> dict[str, Any]:
        warnings: list[dict[str, str]] = []
        errors: list[dict[str, Any]] = []

        cf = _V.optional_upper(payload, "codice_fiscale") or ""
        piva = _V.optional_upper(payload, "partita_iva") or ""

        # --- Coerenza del CF coi dati della persona ---
        if cf and len(cf) == 16:
            motivi = self._repo.motivi_codice_fiscale_incoerente(
                cf,
                cognome=optional_str(payload, "cognome"),
                nome=optional_str(payload, "nome"),
                data_nascita=_V.optional_date(payload, "data_nascita"),
                sesso=_V.optional_upper(payload, "sesso"),
                comune_nascita_id=_V.optional_int(payload, "comune_nascita_id"),
            )
            for m in motivi:
                codice = str(m.get("codice"))
                errors.append({
                    "field": "codice_fiscale",
                    "campo": (m.get("dettaglio") or {}).get("campo"),
                    "codice": codice,
                    "message": ErrorPolicyRegistry.resolve(codice).user_message,
                })

            # Duplicato CF
            existing = self._repo.find_by_codice_fiscale(cf)
            if existing:
                warnings.append({
                    "field": "codice_fiscale",
                    "message": f"CF gia' presente: {existing['ragione_sociale_completa']} ({existing['codice']})",
                })

        # --- Duplicato P.IVA ---
        if piva and len(piva) >= 11:
            existing = self._repo.find_by_partita_iva(piva)
            if existing:
                warnings.append({
                    "field": "partita_iva",
                    "message": f"P.IVA gia' presente: {existing['ragione_sociale_completa']} ({existing['codice']})",
                })

        return {"errors": errors, "warnings": warnings}

    # Scopo: Il codice fiscale proposto dai dati della persona («Genera CF»):
    #        lo calcola il DB (`script.fn_codice_fiscale_calcolato`, 8-bis del
    #        brief-db-accessi-area-clienti §5.15.17), la stessa sede delle
    #        quattro parti con cui `fn_check_codice_fiscale_coerente` lo
    #        confronta. Il BE trasporta: forma dei campi qui, regole al DB.
    # ⛔ Nessuna regola dei dati qui: sesso solo M o F, cognome e nome con
    #    lettere, data, comune col suo codice (anche lo stato estero, `Z…`) li
    #    giudica la funzione, e rifiuta `E_CF_CALCOLO_*` col campo. Il luogo il
    #    DB lo chiama `comune_id` (la colonna del soggetto), il corpo
    #    `comune_nascita_id` come il form: il campo torna sulla chiave del corpo.
    #    Fino al 2026-12-09 il calcolo era una copia Python (`genera_cf_it`) che
    #    per chi e' nato all'estero dava un codice sbagliato.
    def genera_cf(self, payload: dict[str, Any]) -> dict[str, Any]:
        with translate_db_errors(
            context={"op": "anagrafiche.soggetti.genera_cf"},
            fallback_code=E_ANAG_VALIDAZIONE,
            fallback_message="Il codice fiscale non si puo' calcolare.",
            campi_payload=CAMPI_PAYLOAD_SOGGETTO,
        ):
            cf = self._repo.codice_fiscale_calcolato(
                cognome=_V.optional_string(payload, "cognome"),
                nome=_V.optional_string(payload, "nome"),
                data_nascita=_V.optional_date(payload, "data_nascita"),
                sesso=_V.optional_upper(payload, "sesso"),
                comune_id=_V.optional_int(payload, "comune_nascita_id"),
            )
        return {"codice_fiscale": cf}

    # =================================================================
    # Metodi interni
    # =================================================================

    # Scopo: Crea soggetto PF (privato PR o ditta individuale DI) via building
    #        block DB, con la natura di dettaglio SCELTA e la partita IVA.
    # ⛔ La coerenza del codice fiscale coi dati della persona NON si controlla
    #    qui (dal 2026-12-07, D15 di brief-db-accessi-area-clienti §5.15.16): la
    #    regola ha una sede sola, `script.fn_check_codice_fiscale_coerente`, e il
    #    guard `trgfn_soggetti_guard_cf_coerente` rifiuta col primo motivo
    #    (`E_CF_INCOERENTE_*`) e il suo campo. La copia Python che stava qui
    #    rifiutava anche il SUPER_ADMIN, che per la guida scrive il codice vero e
    #    incoerente della tessera (soggetti-e-ruoli-anagrafici).
    # ⚠️ Fino al 2026-10-09 la funzione DB cablava `PR` e non riceveva la P.IVA:
    #    chi sceglieva «Ditta individuale» otteneva un privato, e la P.IVA si
    #    perdeva senza errore (brief-db-sesso-senza-default §2).
    # ⚠️ Fino al 2026-10-22 la stessa sorte toccava ai dati societari della DI:
    #    il drawer li mandava, qui non si leggevano (brief-db-dati-societari-in-
    #    creazione §1.1). Ora vanno alla porta, che li scrive nella stessa
    #    chiamata; il REA duplicato si legge come in modifica.
    def _create_pf(self, payload: dict[str, Any], tipo_id: int) -> str:
        cognome = require_str(payload, "cognome", "Cognome obbligatorio.")
        nome = require_str(payload, "nome", "Nome obbligatorio.")
        codice_fiscale = require_str(payload, "codice_fiscale", "Codice fiscale obbligatorio.")
        # ⛔ Nessun controllo e nessun default qui (decisione di Tid,
        #    2026-10-09): QUANDO il sesso serve lo dice la natura
        #    (`sesso_policy`), e lo giudica il guard
        #    `trgfn_soggetti_guard_sesso_policy`, che accende il campo dal canale
        #    `COLUMN`. Un controllo qui sarebbe una seconda sede della regola, e
        #    per la DI (sesso facoltativo) una sede sbagliata.
        sesso = _V.optional_upper(payload, "sesso")
        dati_societari = self._dati_societari_in_creazione(payload)

        contatto = payload.get("contatto") or {}
        # Regola unificata via classify_contatto_payload (Fase 5): per il
        # soggetto il contatto e' obbligatorio (sempre VALID richiesto),
        # quindi sia EMPTY che PARTIAL → errore esplicito.
        richiedi_contatto_valido(contatto)
        email_addr = optional_str(contatto, "email") or ""

        soggetto_id = create_with_constraint_mapping(
            lambda: self._repo.crea_soggetto_pf(
                cognome=cognome, nome=nome, codice_fiscale=codice_fiscale,
                email=email_addr,
                data_nascita=optional_str(payload, "data_nascita"),
                sesso=sesso,
                stato_iso2=optional_str(payload, "stato_iso2"),
                comune_nascita_id=_V.optional_int(payload, "comune_nascita_id"),
                tipo_contatto_id=_V.optional_int(contatto, "tipo_contatto_id"),
                tipo_soggetto_dettaglio_id=tipo_id,
                partita_iva=optional_str(payload, "partita_iva"),
                dati_societari=dati_societari,
            ),
            # ⚠️ Il doppione del codice fiscale non e' qui: lo traduce
            #    `fn_crea_soggetto_pf` in `E_ADMIN_CF_DUPLICATO`, campo
            #    `codice_fiscale` (§20.7). Resta il REA dei dati societari.
            _VINCOLO_REA_DUPLICATA,
            default_message=_MSG_SOGGETTO_DUPLICATO,
        )

        self._update_contatto_default(soggetto_id, contatto,
                                      contatto.get("nominativo", f"{cognome} {nome}"))
        return soggetto_id

    # Scopo: Crea soggetto PG/ENTE via building block DB.
    #        Obiettivo: INSERT soggetto + contatto default + dati societari
    #        (se policy lo richiede). I trigger DEFERRED verificano al COMMIT.
    def _create_pg(self, payload: dict[str, Any], tipo_id: int) -> str:
        ragione_sociale = require_str(payload, "ragione_sociale", "Ragione sociale obbligatoria.")

        contatto = payload.get("contatto") or {}
        # Regola unificata via classify_contatto_payload (Fase 5): per il
        # soggetto il contatto e' obbligatorio (sempre VALID richiesto).
        richiedi_contatto_valido(contatto)
        email_addr = optional_str(contatto, "email") or ""

        dati_societari = self._dati_societari_in_creazione(payload)

        soggetto_id = create_with_constraint_mapping(
            lambda: self._repo.crea_soggetto_pg(
                ragione_sociale=ragione_sociale,
                tipo_soggetto_dettaglio_id=tipo_id,
                email=email_addr,
                codice_fiscale=optional_str(payload, "codice_fiscale"),
                partita_iva=optional_str(payload, "partita_iva"),
                stato_iso2=optional_str(payload, "stato_iso2"),
                dati_societari=dati_societari,
                tipo_contatto_id=_V.optional_int(contatto, "tipo_contatto_id"),
            ),
            # ⚠️ La creazione scrive DUE tabelle con unicita' proprie: il REA
            #    duplicato (`uq_ds_prov_cea`, dentro `fn_scrivi_dati_societari`)
            #    fino al 2026-10-11 usciva come «CF/PIVA duplicata». Il DB dice
            #    quale vincolo e' violato: lo si legge, come in modifica.
            # ⚠️ Il doppione di CF e P.IVA non e' qui: lo traduce
            #    `fn_crea_soggetto_pg` in `E_ADMIN_CF_DUPLICATO`, campo
            #    `partita_iva` se passata, altrimenti `codice_fiscale` (§20.7).
            _VINCOLO_REA_DUPLICATA,
            default_message=_MSG_SOGGETTO_DUPLICATO,
        )

        self._update_contatto_default(soggetto_id, contatto,
                                      contatto.get("nominativo", ragione_sociale))
        return soggetto_id

    # Scopo: Aggiorna il contatto default creato dalla funzione DB con i campi aggiuntivi.
    def _update_contatto_default(self, soggetto_id: str, contatto: dict, default_nominativo: str) -> None:
        if not contatto:
            return
        contatti = self._repo.get_soggetto_contatti(soggetto_id)
        if contatti:
            self._repo.update_contatto(contatti[0]["id"], {
                "nominativo": optional_str(contatto, "nominativo") or default_nominativo,
                "telefono": optional_str(contatto, "telefono"),
                "cellulare": optional_str(contatto, "cellulare"),
                "pec": optional_str(contatto, "pec"),
                "tipo_contatto_id": _V.optional_int(contatto, "tipo_contatto_id"),
                "unita_organizzativa_id": _V.optional_int(contatto, "unita_organizzativa_id"),
                "note": optional_str(contatto, "note"),
            })

    # Scopo: Raccoglie indirizzi dal payload ("indirizzi" array e/o "indirizzo"
    #        singolo) nella forma delle madri, coi pre-check di
    #        `indirizzi_per_madre`.
    # ⛔ Fino al 2026-10-19 un elenco che non era una lista e gli elementi che
    #    non erano oggetti si SCARTAVANO in silenzio: il soggetto nasceva senza
    #    gli indirizzi chiesti e la risposta era ok. Ora sono un 400.
    def _collect_indirizzi(self, payload: dict[str, Any]) -> list[dict[str, Any]]:
        indirizzi = indirizzi_per_madre(payload.get("indirizzi"))
        if payload.get("indirizzo") is not None:
            indirizzi.append(indirizzo_per_madre(payload["indirizzo"]))
        return indirizzi

    # Scopo: Crea UN indirizzo del soggetto con la madre del DB
    #        `anagrafiche.fn_crea_indirizzo_soggetto(soggetto, indirizzo jsonb)`:
    #        tipo per codice, indirizzo in una di tre forme (libero, dettaglio
    #        gia' risolto, via da risolvere). La forma dell'indirizzo libero —
    #        comune e CAP del catalogo, o la localita' per uno stato senza
    #        catalogo — la giudica il guard della tabella, col campo.
    # ⭐ Dal 2026-10-18 (D-4 di Tid, brief-db-processi-accensione-per-ambiente
    #    §6.11): la firma posizionale non aveva la forma estera, e il backend
    #    risolveva da se' la via. Ora un oggetto, la stessa grammatica della
    #    gemella del ruolo.
    # ⚠️ Il tipo gia' presente lo rifiuta la madre prima di scrivere
    #    (`E_INDIRIZZO_SOGGETTO_TIPO_GIA_PRESENTE`); `create_with_dedup` resta
    #    per FK, CHECK e la corsa fra due scritture (R-6, 2026-11-15).
    def _create_indirizzo(self, soggetto_id: str, payload: dict[str, Any]) -> int:
        indirizzo = indirizzo_singolo_per_madre(payload)
        return create_with_dedup(
            lambda: self._repo.crea_indirizzo_soggetto(soggetto_id, indirizzo),
            "Indirizzo duplicato per questo soggetto.",
        )

    # Scopo: Crea gli indirizzi di un ruolo con la madre del DB
    #        `anagrafiche.fn_crea_indirizzi_ruolo`: tipo per codice o id, forma
    #        libera, dettaglio gia' risolto o via da risolvere. L'AUTO-CLONE dei
    #        tipi obbligatori del ruolo (dal primo indirizzo) e il salto dei tipi
    #        che il ruolo ha gia' sono regole del DB, che legge anche il tipo di
    #        ruolo. Ritorna quanti indirizzi sono stati scritti.
    #        Qui restano i pre-check per l'operatore (`indirizzi_per_madre`).
    #        Una chiave estranea la rifiuta il DB (`E_CAMPO_NON_AMMESSO`).
    # ⭐ Dal 2026-10-18 (2b-2, lotto 2): la saga Python (matrice, auto-clone,
    #    skip, risoluzione della via, INSERT riga per riga) era la copia della
    #    regola; con lei e' sparito anche un difetto — il primo dettaglio
    #    risolto si riusava per OGNI indirizzo successivo senza dettaglio, non
    #    solo per i cloni: due vie diverse finivano sullo stesso dettaglio.
    #    Chiamanti: crea_fornitore, crea_cliente, assign_ruolo.
    def create_indirizzi_ruolo(
        self, soggetto_ruolo_id: int, indirizzi_data: list[dict[str, Any]],
    ) -> int:
        indirizzi = indirizzi_per_madre(indirizzi_data)
        if not indirizzi:
            return 0
        # Una FK o un CHECK violati dentro la madre sono un 400, come per le
        # singolari: senza traduzione uscivano `E_DATABASE` (500).
        return create_with_dedup(
            lambda: self._repo.crea_indirizzi_ruolo(soggetto_ruolo_id, indirizzi),
            "Indirizzo con questo tipo gia' presente per il ruolo/istanza.",
        )

    # Scopo: Crea UN indirizzo di un ruolo, anche di un'istanza
    #        (`istanza_utility_id`), con la madre del DB
    #        `anagrafiche.fn_crea_indirizzo_ruolo`: la stessa grammatica e gli
    #        stessi pre-check dell'indirizzo di soggetto
    #        (`indirizzo_singolo_per_madre`).
    #        Un tipo gia' presente sul ruolo (o sull'istanza) lo rifiuta la
    #        madre prima di scrivere (`E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE`,
    #        P0001 tradotto dal middleware). Ritorna la riga scritta.
    # ⚠️ `create_with_dedup` resta: traduce FK e CHECK violati dentro la madre
    #    (400, non 500), e il 23505 della sola corsa fra due scritture dello
    #    stesso tipo (brief-db-copia-indirizzo-soggetto R-6, 2026-11-15).
    # ⭐ Dal 2026-10-19 (R-DB-16b): fino ad allora la view risolveva tipo e via
    #    e il repository scriveva la riga con una INSERT sua.
    def create_indirizzo_ruolo(
        self, soggetto_ruolo_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        indirizzo = indirizzo_singolo_per_madre(payload)
        return create_with_dedup(
            lambda: self._repo.crea_indirizzo_ruolo(soggetto_ruolo_id, indirizzo),
            "Indirizzo con questo tipo gia' presente per il ruolo/istanza.",
        )

    # Scopo: Sostituisce un indirizzo del RUOLO: elimina il vecchio e scrive il
    #        nuovo con la madre, in UNA transazione. Gemello di
    #        `replace_indirizzo_soggetto`: per l'operatore e' una modifica, ma il
    #        PATCH non basta, perche' non sa risolvere una via nuova in un
    #        dettaglio (lo fa solo la madre).
    # ⚠️ Fino al 2026-11-18 il FE faceva DELETE e POST in due richieste: dal
    #    giro 4 di brief-db-fornitore-privato-indirizzi la DELETE dell'unico
    #    obbligatorio, giudicata al suo commit, e' rifiutata. Qui il guard
    #    differito giudica lo stato finale, all'uscita del blocco.
    def replace_indirizzo_ruolo(
        self, soggetto_ruolo_id: int, indirizzo_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        from django.db import transaction

        with transaction.atomic():
            self.delete_indirizzo_ruolo(soggetto_ruolo_id, indirizzo_id)
            return self.create_indirizzo_ruolo(soggetto_ruolo_id, payload)

    # Scopo: Elimina un indirizzo del ruolo, gemello di
    #        `delete_indirizzo_soggetto`. Un indirizzo che non e' del ruolo e'
    #        un 404; l'unico obbligatorio lo rifiuta il guard del DB al commit.
    def delete_indirizzo_ruolo(self, soggetto_ruolo_id: int, indirizzo_id: int) -> dict[str, Any]:
        deleted = self._repo.delete_indirizzo_ruolo(indirizzo_id, soggetto_ruolo_id)
        ErrorManager.require(
            deleted, code=E_ANAG_NOT_FOUND,
            message="Indirizzo non trovato o non appartiene al ruolo.",
        )
        return {"deleted": True}

    # Scopo: Guard leggero — verifica che il soggetto esista (SELECT 1).
    def _require_soggetto_exists(self, soggetto_id: str) -> None:
        exists = self._repo.exists_soggetto(soggetto_id)
        ErrorManager.require(exists, code=E_ANAG_NOT_FOUND,
                             message="Soggetto non trovato.")
