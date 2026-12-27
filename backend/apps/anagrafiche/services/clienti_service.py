# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Service layer per gestione clienti.
#        Orchestrazione creazione cliente (istanza + BA + cliente)
#        in una transazione atomica. Riusabile sia dalla creazione
#        manuale (fuori pratica) sia dal motore pratiche.
#        Ref: docs/it/dev/work-in-progress/sviluppo-gestione-clienti.md
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Callable
from typing import Any

from apps.anagrafiche.db.clienti_repository import ClientiRepository
from apps.anagrafiche.error_codes import (
    E_ANAG_NOT_FOUND,
    E_ANAG_VALIDAZIONE,
    E_BA_ADMIN_GLOBALE_VIETATO,
)
from apps.anagrafiche.services._validators import create_with_constraint_mapping, optional_str, require_found
from apps.anagrafiche.services.billing_account_service import richiedi_billing_account_trovato
from apps.anagrafiche.services.contatti_service import contatto_inline_per_madre
from apps.anagrafiche.services.soggetti_service import indirizzi_per_madre
from apps.core.services.service_errors import ServiceError
from apps.core.services.locale_formatters import format_bool
from apps.core.services.error_manager import ErrorManager
from apps.core.services.payload_helpers import INTEGER_MAX, PayloadValidator
from apps.core.services.utility_gestita import utility_gestita_tradotta


# ⛔ Il contratto della PATCH del cliente NON si ricopia qui (2026-12-01, T3 di
#    brief-db-revisione-anagrafiche §33.6.1, scelta (a) di Tid). Fino a quel
#    giorno `_UPDATE_CLIENTE_KEYS` rifiutava le chiavi estranee con 400
#    `E_ANAG_VALIDAZIONE`, perche' la fn madre le scartava in silenzio. Da D-T3-6
#    `anagrafiche.fn_update_cliente` le rifiuta da se' (`E_CAMPO_NON_AMMESSO`,
#    400 col campo): il service legge solo le due chiavi che tratta,
#    `ba_categoria_cliente_id` e `servizio_da_fatturare`, e il resto passa alla fn.
#    A differenza della nascita (`_CREATE_KEYS_CLIENTE`, sotto): li' il service
#    LEGGE ogni chiave e la ricompone per la madre, quindi l'elenco e' suo.

# Validator stateless del dominio (solo il codice errore): condivisibile.
_V = PayloadValidator(validation_code=E_ANAG_VALIDAZIONE)

# La LETTURA dei campi tipati del cliente, col tetto del tipo della colonna
# (`modalita_pagamento_id` integer, `termine_pagamento_id` bigint,
# `garanzia_importo` numeric, `garanzia_tipo` varchar(40)), per la nascita e
# per la PATCH (2026-12-01).
# ⚠️ Non decide quali chiavi passano (nella PATCH lo fa la fn madre): dice solo
# come si legge quella che c'e'. `servizio_da_fatturare` ha la sua riga nei due
# metodi (`require_bool`: un NULL non e' ammesso).
_LETTURA_CAMPI_CLIENTE: dict[str, Callable[[dict[str, Any], str], Any]] = {
    "modalita_pagamento_id": lambda p, k: _V.optional_int(p, k, max_val=INTEGER_MAX),
    "termine_pagamento_id": _V.optional_int,
    "garanzia_importo": _V.optional_decimal,
    # Solo la FORMA: una stringa, col tetto della colonna. Il valore e' il
    # `codice_interno` di `config.tipi_garanzia`, e la sua forma la decide il
    # catalogo. ⛔ I valori ammessi NON si copiano qui: li giudica il DB prima
    # della FK (`E_PADRE_INESISTENTE` col campo, dal 2026-12-03; prima il guard
    # dei cataloghi del cliente, ritirato). Vuoto → None.
    # ⛔ Fino al 2026-12-01 la lettura voleva un carattere e lo portava in
    #    maiuscolo: era la forma del `character(1)` col CHECK `IN ('D','F')`, non
    #    del modello (D-3 di brief-db-tipi-di-garanzia-del-cliente).
    "garanzia_tipo": lambda p, k: _V.optional_string(p, k, max_len=40),
}

# Il contratto della CREAZIONE di un cliente: le chiavi che `crea_cliente` legge.
_CREATE_KEYS_CLIENTE: frozenset[str] = frozenset({
    "soggetto_id", "utility_id", "istanza_utility_id", "billing_account_id",
    "indirizzo_dettaglio_id", "ba_fatturazione_ordini", "ba_parent_account_id",
    "ba_categoria_cliente_id", "termine_pagamento_id", "modalita_pagamento_id",
    "garanzia_tipo", "servizio_da_fatturare", "garanzia_importo",
    "contatto", "indirizzi",
})


class ClientiService:
    """Service per gestione clienti completa.

    Il metodo crea_cliente() e' riusabile:
    - Creazione manuale: istanza_utility_id e billing_account_id sono NULL,
      vengono generati in trasparenza.
    - Da pratiche: istanza_utility_id e/o billing_account_id pre-esistenti,
      vengono validati e riusati.
    """

    def __init__(self) -> None:
        self._repo = ClientiRepository()

    # =================================================================
    # Lista e dettaglio
    # =================================================================

    # Scopo: Lista paginata clienti.
    #        Param `emittente_ids` (lista bigint[] di soggetto_ruolo_id
    #        emittente, oppure None) e' lo scope risolto dal chiamante
    #        via PermissionResolver.get_emittenti_pk_ids. None = bypass
    #        (admin globale/0 emittenti). Refactor operatore-
    #        emittenti, follow-up BE-3.5: senza questo filtro un operatore
    #        di EF A vedrebbe i clienti di EF B nella lista.
    def list_clienti(self, **params: Any) -> tuple[list, int]:
        return self._repo.list_clienti(**params)

    # Scopo: Risolve i filtri attivi della lista in dict
    #        {label_italiano: descrizione_leggibile} per l'header
    #        dell'export DEF-1. Sostituisce il dump JSON opaco
    #        ("utility_id: 5") con etichette comprensibili
    #        ("Utility: Servizio Base").
    #
    #        Pattern: il dominio sa quali filtri ha e quale lookup
    #        risolve la descrizione (qui utility/stato). In DEF-8 ogni
    #        lista replica lo stesso pattern domain-specific.
    #
    #        Fallback: se il lookup non trova match (id obsoleto), usa
    #        "id=N" per non perdere informazione.
    def resolve_filtri_export_label(
        self,
        *,
        utility_id: int | None = None,
        stato_cliente_id: int | None = None,
        da_verificare: bool | None = None,
    ) -> dict[str, Any]:
        out: dict[str, Any] = {}
        if utility_id is not None:
            desc = self._repo.get_utility_descrizione(utility_id)
            out["Utility"] = desc or f"id={utility_id}"
        if stato_cliente_id is not None:
            desc = self._repo.get_stato_cliente_descrizione(stato_cliente_id)
            out["Stato"] = desc or f"id={stato_cliente_id}"
        if da_verificare is not None:
            out["Da verificare"] = format_bool(da_verificare)
        return out

    # Scopo: i valori che il form di un cliente NUOVO propone: il tipo di
    #        garanzia proposto, dallo stesso lettore del DEFAULT di colonna. Il
    #        form lo mostra, non lo decide: se non manda la chiave, il DB
    #        scrive lo stesso valore.
    def form_defaults(self) -> dict[str, Any]:
        return {"garanzia_tipo": self._repo.get_garanzia_tipo_proposto()}

    # Scopo: le forniture non chiuse che il soggetto ha gia' con l'azienda di
    #        lavoro. Vuoto: nessuna domanda sull'indirizzo del cliente nuovo.
    def list_altre_forniture(self, soggetto_id: str) -> list[dict[str, Any]]:
        return self._repo.list_altre_forniture(soggetto_id)

    # Scopo: Dettaglio completo di un cliente.
    def get_cliente(self, cliente_id: int) -> dict[str, Any]:
        return require_found(self._repo.get_cliente(cliente_id), "Cliente non trovato.")

    # Scopo: Aggiorna campi editabili di un cliente (pagamento, garanzia, servizio).
    #        La categoria cliente vive sul BA (pricing v5 STADIO 2), i campi
    #        editabili sul cliente: entrambe le scritture vengono fuse in una
    #        sola statement atomica dalla funzione madre anagrafiche.fn_update_cliente
    #        (fix analisi-fix-transazioni Classe A, finding #1). Prima erano due
    #        UPDATE separati in autocommit: il fallimento del secondo lasciava la
    #        categoria BA committata su uno stato parziale.
    def update_cliente(self, cliente_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        # Guard esistenza + scope (RLS): 404 pulito E_ANAG_NOT_FOUND se il
        # cliente non esiste o e' fuori dallo scope emittente dell'operatore.
        self.get_cliente(cliente_id)

        # Estrae la categoria BA dal payload senza mutare il dict del caller
        # (il view/chiamante potrebbe usarlo per audit/logging). Validazione
        # fail-fast: intero positivo (la FK e' comunque validata dal DB).
        ba_categoria = payload.get("ba_categoria_cliente_id") if isinstance(payload, dict) else None
        if ba_categoria is not None:
            ErrorManager.require(
                isinstance(ba_categoria, int)
                and not isinstance(ba_categoria, bool)
                and ba_categoria > 0,
                code=E_ANAG_VALIDAZIONE,
                message="ba_categoria_cliente_id deve essere un intero positivo.",
                context={"ba_categoria_cliente_id": ba_categoria},
            )

        # Campi editabili del cliente = payload meno la categoria BA (che ha un
        # canale dedicato). Le chiavi le giudica la fn madre (sopra la classe).
        cliente_fields = (
            {k: v for k, v in payload.items() if k != "ba_categoria_cliente_id"}
            if isinstance(payload, dict)
            else {}
        )
        # Il flag con la stessa lettura della creazione: un booleano JSON, o 400
        # (prima passava crudo, e `"abc"` era un errore di cast del DB).
        if "servizio_da_fatturare" in cliente_fields:
            cliente_fields["servizio_da_fatturare"] = _V.require_bool(payload, "servizio_da_fatturare")
        # ⛔ Gli altri campi tipati, idem (2026-12-01, /verifica): fino a quel
        #    giorno passavano crudi ai cast della fn madre, e `"abc"`, `1.5` o un
        #    id oltre il tetto erano un `DataError` → `E_DATABASE`, il codice
        #    TECNICO (log d'errore con stack, nessun campo da accendere) per un
        #    valore sbagliato del client. Non e' una whitelist: una chiave che qui
        #    non c'e' arriva alla fn com'e'. La stringa vuota non si legge: la
        #    azzera il repository («svuotare = azzerare»).
        for chiave, leggi in _LETTURA_CAMPI_CLIENTE.items():
            valore = cliente_fields.get(chiave)
            if valore is not None and not (isinstance(valore, str) and not valore.strip()):
                cliente_fields[chiave] = leggi(cliente_fields, chiave)

        # Niente campi del cliente ne' categoria: 400, PRIMA della scrittura (il
        # cliente esiste, l'ha verificato `get_cliente`: non e' un 404). La
        # categoria `None` non e' un reset: vuol dire «non toccarla».
        categoria = {} if ba_categoria is None else {"ba_categoria_cliente_id": ba_categoria}
        _V.require_campi_da_aggiornare({**cliente_fields, **categoria})
        # Una sola SELECT fn_madre(): categoria BA + campi cliente in atomica.
        self._repo.update_cliente_atomico(
            cliente_id,
            ba_categoria_cliente_id=ba_categoria,
            cliente_fields=cliente_fields,
        )
        return {"updated": True}

    # =================================================================
    # Reseller del cliente (brief-db-reseller §6.5, punti 2 e 3)
    # =================================================================
    # ⭐ Il reseller sta sul billing account del cliente, e si da' solo DOPO la
    #    nascita (D-R-29, Tid 2026-12-19): il picker vuole un billing account
    #    che esiste. Nessuna regola qui: azienda, famiglia, documenti, ritirato e
    #    spento li decidono i guard del DB, e il pulsante legge la loro stessa
    #    check (`can_cambia_reseller` nel dettaglio).

    # Scopo: I reseller che il cliente puo' prendere (picker), dal suo billing
    #        account. 404 se il cliente non c'e' o e' fuori perimetro.
    def lookup_resellers(self, cliente_id: int) -> list[dict[str, Any]]:
        cliente = self.get_cliente(cliente_id)
        return self._repo.list_resellers_proponibili(int(cliente["billing_account_id"]))

    # Scopo: Da' o toglie il reseller del cliente: `{"reseller_id": <id>}` lo
    #        da', `{"reseller_id": null}` lo toglie. La chiave e' obbligatoria
    #        (un corpo vuoto non vuol dire «toglilo»), ogni altra e' un 400.
    #        Scrive la famiglia intera del billing account (padre e figli) e
    #        risponde quanti billing account ha cambiato (0: avevano gia' quel
    #        reseller).
    def assegna_reseller(self, cliente_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _V.validate_allowed_keys(
            payload, allowed=frozenset({"reseller_id"}),
            message="Payload reseller non valido.",
        )
        ErrorManager.require(
            "reseller_id" in payload, code=E_ANAG_VALIDAZIONE,
            message="reseller_id obbligatorio (null per togliere il reseller).",
            context={"field": "reseller_id"},
        )
        reseller_id = _V.optional_int(payload, "reseller_id", min_val=1)
        cliente = self.get_cliente(cliente_id)
        scritti = self._repo.assegna_reseller(int(cliente["billing_account_id"]), reseller_id)
        return {"billing_account_aggiornati": scritti}

    # =================================================================
    # Creazione cliente (orchestratore riusabile)
    # =================================================================

    # Scopo: Guard applicativo refactor operatore-emittenti (Q6).
    #        Blocca la creazione BA quando la sessione non lavora dentro un
    #        emittente fiscale (super admin in «Tutti gli emittenti») ed
    #        esistono emittenti nel sistema (regola della rev 2026-08-04 di
    #        `fn_check_user_can_create_ba`). Il codice conserva il nome
    #        storico `…ADMIN_GLOBALE…`. Difesa "early reject" per
    #        dare un errore pulito (E_BA_ADMIN_GLOBALE_VIETATO, 403)
    #        invece di un fallimento generico del trigger DB.
    #        Defense-in-depth: il trigger
    #        anagrafiche.trgfn_billing_account_guard_admin_globale
    #        e' la difesa finale lato DB.
    #        Skip se auth_user_id e' None (contesto di sistema, es.
    #        test fixture o bootstrap non-API).
    def _guard_can_create_ba(self, auth_user_id: int | None) -> None:
        if auth_user_id is None:
            return
        if not self._repo.check_user_can_create_ba(auth_user_id):
            raise ServiceError(
                code=E_BA_ADMIN_GLOBALE_VIETATO,
                message=(
                    "Per creare un cliente serve un emittente fiscale su cui "
                    "lavorare: scegli l'emittente in alto (con «Tutti gli "
                    "emittenti» non si sa a quale associarlo)."
                ),
            )

    # Scopo: Crea un cliente completo in una transazione atomica.
    #        Obiettivo: generare la catena istanza → BA → cliente.
    #        Perimetro: se istanza_utility_id/billing_account_id forniti,
    #        li valida e riusa; se NULL, li genera in trasparenza.
    #        Risultato: dict con id del cliente creato e delle entita' collegate.
    #        Param auth_user_id: ID Django dell'utente chiamante (None per
    #        contesti di sistema). Usato per il guard refactor operatore-
    #        emittenti che blocca admin globale + emittenti presenti.
    def crea_cliente(
        self, payload: dict[str, Any], *, auth_user_id: int | None = None
    ) -> dict[str, Any]:
        # ⛔ Una chiave fuori contratto e' un 400, come in modifica (2026-10-20):
        #    prima la creazione SCARTAVA in silenzio anche i campi ritirati
        #    (`tipo_gg_scadenza_ft`, `nr_giorni_scadenza`, ...) che la PATCH
        #    gia' rifiutava.
        _V.validate_allowed_keys(payload, allowed=_CREATE_KEYS_CLIENTE)
        soggetto_id = _V.optional_uuid(payload, "soggetto_id")
        ErrorManager.require(soggetto_id is not None, code=E_ANAG_VALIDAZIONE,
                             message="soggetto_id obbligatorio.")
        assert soggetto_id is not None
        soggetto_id = str(soggetto_id)

        utility_id = _V.optional_int(payload, "utility_id")
        ErrorManager.require(utility_id is not None, code=E_ANAG_VALIDAZIONE,
                             message="utility_id obbligatorio.")
        assert utility_id is not None

        # Parametri opzionali: entita' pre-esistenti (da pratiche)
        istanza_utility_id = _V.optional_int(payload, "istanza_utility_id")
        billing_account_id = _V.optional_int(payload, "billing_account_id")

        # Guard refactor operatore-emittenti (Q6): admin globale non puo'
        # creare BA se ci sono emittenti. Solo se non c'e' un BA pre-esistente
        # (perche' in quel caso si riusa, non si crea).
        if billing_account_id is None:
            self._guard_can_create_ba(auth_user_id)

        # Parametri opzionali
        indirizzo_dettaglio_id = _V.optional_int(payload, "indirizzo_dettaglio_id")
        ba_fatturazione_ordini = optional_str(payload, "ba_fatturazione_ordini")
        ba_parent_account_id = _V.optional_int(payload, "ba_parent_account_id")
        # Pricing v5 STADIO 2: categoria_cliente_id obbligatoria quando si crea
        # un nuovo BA (no default implicito). Scelta voluta: la categoria e'
        # dimensione commerciale rilevante per il pricing, non deve essere
        # assegnata implicitamente. Se il BA e' pre-esistente la categoria e'
        # gia' sul BA e il valore qui e' ignorato.
        ba_categoria_cliente_id = _V.optional_int(payload, "ba_categoria_cliente_id")
        if billing_account_id is None:
            ErrorManager.require(
                ba_categoria_cliente_id is not None,
                code=E_ANAG_VALIDAZIONE,
                message="ba_categoria_cliente_id obbligatorio per creare un nuovo BA.",
            )

        # Dati cliente (passati direttamente al repository)
        # I campi tipati con la lettura della PATCH (`_LETTURA_CAMPI_CLIENTE`):
        # fino al 2026-12-01 qui l'id senza il tetto di integer,
        # `garanzia_importo` crudo, cioe' un `E_DATABASE` per un dato del client,
        # e `garanzia_tipo` non stringa SCARTATO in silenzio (`optional_str`).
        cliente_data: dict[str, Any] = {}
        for key, leggi in _LETTURA_CAMPI_CLIENTE.items():
            val = leggi(payload, key)
            if val is not None:
                cliente_data[key] = val
        # ⛔ Sei chiavi tolte il 2026-08-29 (I0/I8 del brief
        #    brief-be-fe-iva-risolutore-e-regime-cliente): non sono piu' colonne
        #    di `anagrafiche.clienti`.
        #    ⭐ E con loro se ne va il default `DEFAULT_IVA_ID`, che era il difetto
        #      nel difetto: `iva_id` era NOT NULL senza default DB, quindi il
        #      service la riempiva SEMPRE — ogni cliente portava un codice IVA che
        #      nessuno aveva scelto, indistinguibile da uno scelto apposta.
        #      L'influenza del soggetto sull'IVA passa da un titolo documentato
        #      (D10), mai da una colonna di default (D7-bis).
        #    Le nuove sedi: `split_payment`/`cliente_pa` su `anagrafiche.soggetti`
        #    (D8), `codice_cig`/`_cup`/`_commessa` su `vendite.contratti` (D9).
        if "servizio_da_fatturare" in payload:
            cliente_data["servizio_da_fatturare"] = _V.require_bool(payload, "servizio_da_fatturare")

        # --- Validazione utility ---
        utility = self._repo.get_utility(utility_id)
        ErrorManager.require(utility is not None, code=E_ANAG_VALIDAZIONE,
                             message="Utility non trovata o non attiva.")
        assert utility is not None

        # Se creazione manuale (nasce un'istanza fittizia: ne' istanza ne' BA
        # indicati), l'utility non deve richiedere PDP. Con un BA indicato
        # l'istanza e' la sua, e il PDP lo verifica `trgfn_clienti_sync_pdp`.
        # ⚠️ L'altra meta' della regola: la combo del drawer non propone le
        #    utility col PDP (`utilities-per-emittente?creazione_manuale=true`).
        if istanza_utility_id is None and billing_account_id is None:
            ErrorManager.require(
                not utility["richiede_pdp"], code=E_ANAG_VALIDAZIONE,
                message="Utility con PDP richiesto: la creazione manuale non e' ammessa. "
                        "Utilizzare il motore pratiche.")

        # Contatto e indirizzi inline (opzionali, per creazione da drawer):
        # pre-check per l'operatore, la scrittura e' della madre.
        contatto = contatto_inline_per_madre(payload.get("contatto"))
        indirizzi = indirizzi_per_madre(payload.get("indirizzi"))
        # «Vale per tutte le forniture» e' un booleano JSON: la madre un altro
        # valore lo tratta da errore di chi la chiama, non da dato del client.
        for indirizzo in indirizzi:
            _V.optional_bool(indirizzo, "tutte_le_forniture")

        # Le entita' indicate (da pratiche): si validano qui per il messaggio;
        # il rifiuto vero lo danno FK composte e guard.
        if istanza_utility_id is not None:
            self._validate_istanza(istanza_utility_id, soggetto_id)
        if billing_account_id is not None:
            self._validate_billing_account(billing_account_id, istanza_utility_id, utility_id)
            ba_nuovo: dict[str, Any] = {}
            istanza_nuova: dict[str, Any] = {}
        else:
            ba_nuovo = {
                k: v for k, v in {
                    "categoria_cliente_id": ba_categoria_cliente_id,
                    "fatturazione_ordini": ba_fatturazione_ordini,
                    "parent_account_id": ba_parent_account_id,
                }.items() if v is not None
            }
            istanza_nuova = (
                {"indirizzo_dettaglio_id": indirizzo_dettaglio_id}
                if istanza_utility_id is None and indirizzo_dettaglio_id is not None else {}
            )

        # ⭐ Una madre sola (2026-10-18, 2b-2, lotto 5): ruolo CL, istanza
        #    fittizia, billing account, cliente, contatto e indirizzi del ruolo
        #    in un'istruzione (`fn_crea_cliente`). Restano qui i pre-check e la
        #    traduzione dei vincoli per nome.
        # ⭐ L'utility su un'azienda che non la gestisce (D-BE-1): il legame del
        #    BA lo scrive il trigger z90 nella stessa istruzione, e la FK
        #    differita `fk_emittenti_fiscali_ba_utility_gestita` risponde alla
        #    sua fine (autocommit). La traduce il BB `utility_gestita`: la mappa
        #    qui sotto e' di soli UNIQUE e rilancerebbe il 23503.
        with utility_gestita_tradotta(function_name="anagrafiche.clienti_service.crea_cliente"):
            cliente_id, billing_account_id, istanza_utility_id, soggetto_ruolo_id = (
                create_with_constraint_mapping(
                    lambda: self._repo.crea_cliente(
                        soggetto_id=soggetto_id,
                        utility_id=utility_id,
                        campi=cliente_data,
                        billing_account=ba_nuovo,
                        contatto=contatto,
                        indirizzi=indirizzi,
                        billing_account_id=billing_account_id,
                        istanza_utility_id=istanza_utility_id,
                        istanza=istanza_nuova,
                    ),
                    {
                        # ⛔ `uq_billing_instance_utility` NON si traduce qui
                        #    (2026-12-26, brief-db-be-fe-messaggi-cross-azienda
                        #    §8.4): il conto gia' presente sull'istanza lo dice
                        #    il guard del DB, `E_ISTANZA_CONTO_GIA_PRESENTE`, e
                        #    se il conto e' di un'azienda che chi agisce non
                        #    vede il motivo e' generico. Una frase scritta qui
                        #    rivelerebbe quel conto. Il vincolo resta per due
                        #    scritture contemporanee, col suo errore.
                        # Un cliente per billing account (R-8 di
                        # brief-db-istanza-nasce-col-ba): il campo e' il BA
                        # scelto dall'operatore; quando il BA nasce qui non
                        # puo' scattare.
                        "uq_clienti_billing_account": (
                            "Esiste gia' un cliente per questo billing account.",
                            "billing_account_id",
                        ),
                    },
                )
            )
        return {
            "id": cliente_id,
            "istanza_utility_id": istanza_utility_id,
            "billing_account_id": billing_account_id,
            "soggetto_ruolo_id": soggetto_ruolo_id,
        }

    # =================================================================
    # Step interni — validazione entita' pre-esistenti
    # =================================================================

    # Scopo: Valida istanza pre-esistente: deve esistere e appartenere al soggetto.
    #        La utility non e' dell'istanza ma del suo billing account (un'istanza
    #        ne ha uno per utility): la coppia la controlla
    #        `_validate_billing_account`, o il guard del DB
    #        (`E_ISTANZA_CONTO_GIA_PRESENTE`) quando il BA si crea qui.
    def _validate_istanza(self, istanza_utility_id: int, soggetto_id: str) -> int:
        istanza = self._repo.get_istanza(istanza_utility_id)
        ErrorManager.require(istanza is not None, code=E_ANAG_NOT_FOUND,
                             message="Istanza utility non trovata.")
        assert istanza is not None
        ErrorManager.require(
            str(istanza["soggetto_id"]) == str(soggetto_id), code=E_ANAG_VALIDAZIONE,
            message="L'istanza non appartiene al soggetto indicato.")
        return istanza_utility_id

    # Scopo: Valida billing account pre-esistente: deve esistere e appartenere
    #        alla coppia indicata, cioe' all'istanza e alla utility.
    def _validate_billing_account(
        self, billing_account_id: int, istanza_utility_id: int | None, utility_id: int,
    ) -> int:
        # BB `richiedi_billing_account_trovato`: inesistente o fuori perimetro
        # → 404 E_BILLING_ACCOUNT_NOT_FOUND (dal 2026-11-27, prima
        # E_ANAG_NOT_FOUND; brief-db-revisione-anagrafiche §24.9).
        ba = richiedi_billing_account_trovato(
            self._repo.get_billing_account(billing_account_id),
            billing_account_id,
            function_name="anagrafiche.clienti_service._validate_billing_account",
        )
        # Istanza non indicata: e' quella del BA (la legge la madre
        # `fn_crea_cliente`), non c'e' una coppia da confrontare.
        ErrorManager.require(
            istanza_utility_id is None or ba["istanza_utility_id"] == istanza_utility_id,
            code=E_ANAG_VALIDAZIONE,
            message="Il billing account non appartiene all'istanza indicata.")
        ErrorManager.require(
            ba["utility_id"] == utility_id, code=E_ANAG_VALIDAZIONE,
            message="Il billing account non e' della utility indicata.")
        return billing_account_id

