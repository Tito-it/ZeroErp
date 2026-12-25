# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Service admin per `ui.lista_preset` + composizione
#        `ui.lista_preset_colonna` (Blocco F Fase 1).
#
#        Operazioni esposte:
#          - list_preset(lista_id)       — lettura preset di una lista
#          - get_preset(preset_id)       — dettaglio singolo preset
#          - create_preset(payload)      — INSERT testata
#          - update_preset(preset_id,..) — PATCH testata (campi mutabili)
#          - delete_preset(preset_id)    — DELETE (CASCADE su composizione)
#          - list_preset_colonne(...)    — lettura composizione
#          - replace_preset_colonne(...) — PUT atomico composizione
#
#        Validazione:
#          - whitelist chiavi payload via PayloadValidator
#          - campi immutabili (lista_id/ambito/profilo/emittente) accettati
#            solo in CREATE
#          - integrita' ambito_refs / unicita' codice / un preset acceso
#            per posto (`uq_ui_lista_preset_posto`, Q30 di
#            brief-db-revisione-ui) delegate al DB (map_integrity_error)
#          - `is_default` non esiste piu' (Q26, giro 1a): un preset vale se
#            e' acceso, e la bozza nasce spenta
#
#        ⭐ Il perimetro (B-17 di brief-be-fe-db-verifica-sicurezza-2026-12,
#        D-VS-7): il preset di un'azienda (ambito `emittente_fiscale`) lo
#        legge e lo scrive solo chi vede quell'azienda; per gli altri non
#        esiste. I preset di sistema e di ruolo sono globali: li governa
#        l'azione `ui_preset_manage`, controllata dalla view.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.db import IntegrityError

from apps.core.services.error_manager import ErrorManager
from apps.core.services.testata_guard import testata_o_not_found
from apps.core.services.payload_helpers import (
    PayloadValidator,
    map_integrity_error,
    translate_db_errors,
)
from apps.ui.db.ui_admin_repository import UiAdminRepository

E_PRESET_VALIDATION = "E_UI_PRESET_VALIDAZIONE"
E_PRESET_NOT_FOUND = "E_UI_PRESET_NON_TROVATO"
E_LISTA_NOT_FOUND = "E_UI_LISTA_NON_TROVATA"

# DRIFT RISK: questi valori devono restare allineati all'enum DB
# `ui.ambito_preset` (definito in 20260506-01-02-create-enum-ui-ambito-preset).
# Aggiungere/rimuovere un valore qui senza toccare il DB (o viceversa)
# rompe l'INSERT/UPDATE con InvalidTextRepresentation. La duplicazione e'
# accettata perche' il DB e' single source di verita' (FK enum garantisce
# il check finale): qui filtriamo presto per dare un errore parlante.
_AMBITI_AMMESSI: frozenset[str] = frozenset(
    {"sistema", "emittente_fiscale", "ruolo"}
)

# Whitelist chiavi del payload create. Comprende immutabili (`lista_id`,
# `ambito`, `profilo_accesso_id`, `emittente_fiscale_id`) + mutabili.
CREATE_KEYS: frozenset[str] = frozenset(
    {
        "lista_id",
        "codice",
        "descrizione",
        "ambito",
        "profilo_accesso_id",
        "emittente_fiscale_id",
        "pagina_dimensione",
        "ordinamento_default",
        "attivo",
    }
)

# ⛔ `filtri_default` non esiste piu' (Q38 di brief-db-revisione-ui): i filtri
#    di partenza di una lista sono dello store, e il DB ha ritirato la colonna
#    col giro 2 (2026-11-21). Nel corpo e' una chiave fuori whitelist: 400.

# Whitelist chiavi del payload update. Esclude gli immutabili. Per
# cambiare ambito/refs si crea un nuovo preset.
UPDATE_KEYS: frozenset[str] = frozenset(
    {
        "codice",
        "descrizione",
        "pagina_dimensione",
        "ordinamento_default",
        "attivo",
    }
)

_MAX_CODICE_LEN = 80
_MAX_DESCRIZIONE_LEN = 200

# Mapping vincoli DB -> codice + messaggio applicativo. I nomi sono
# allineati a 20260506-04 (CHECK + UNIQUE) e, per il posto, al giro 1a di
# brief-db-revisione-ui (2026-11-20).
_UNIQUE_CONSTRAINTS: dict[str, tuple[str, ...]] = {
    "uq_ui_lista_preset_lista_codice": (
        E_PRESET_VALIDATION,
        "Esiste gia' un preset con questo codice per la lista.",
        "codice",
    ),
    # ⭐ Un posto (lista, ambito, profilo, azienda) ha al piu' un preset
    #    ACCESO (BE23, Q30): l'UNIQUE e' parziale `WHERE attivo`. Il campo e'
    #    `attivo`, perche' e' l'accensione a fare il conflitto.
    "uq_ui_lista_preset_posto": (
        E_PRESET_VALIDATION,
        "In questo posto c'e' gia' un preset acceso: spegnilo prima di "
        "accendere questo.",
        "attivo",
    ),
}


# Le FK della composizione (`ui.lista_preset_colonna`) che un replace puo'
# incontrare. La composita (colonna, lista) e' del giro 2b di
# brief-db-revisione-ui (U14): una colonna di un'altra lista non entra nel
# preset. Il campo e' `colonne`, la chiave del corpo.
# ⭐ La colonna che non esiste non ha voce (2026-12-03, D-BE-1 di
#    brief-db-padre-inesistente-prima-della-fk): la rifiuta il DB prima della
#    FK, `E_PADRE_INESISTENTE` sulla colonna `colonna_id`, che
#    `_CAMPI_COMPOSIZIONE` porta sulla chiave del corpo (D-BE-2).
_FK_COMPOSIZIONE: dict[str, tuple[str, ...]] = {
    "fk_ui_lista_preset_colonna_colonna_della_lista": (
        E_PRESET_VALIDATION,
        "Una colonna della composizione non e' della lista del preset.",
        "colonne",
    ),
}

_CAMPI_COMPOSIZIONE: dict[str, str] = {"colonna_id": "colonne"}

_CHECK_CONSTRAINTS: dict[str, tuple[str, ...]] = {
    "chk_ui_lista_preset_ambito_refs": (
        E_PRESET_VALIDATION,
        "Ambito incoerente con i riferimenti: 'sistema' richiede entrambi NULL, "
        "'ruolo' richiede profilo_accesso_id NOT NULL, 'emittente_fiscale' richiede "
        "emittente_fiscale_id NOT NULL.",
    ),
}


class ListaPresetAdminService:
    """Facade scrittura preset lista (Blocco F admin)."""

    # ⛔ `emittenti_visibili` non ha un default: e' il perimetro di chi agisce
    #    (`PermissionResolver.get_emittenti_pk_ids`). None = nessuna
    #    restrizione, [] = nessuna azienda.
    def __init__(
        self,
        repo: UiAdminRepository | None = None,
        *,
        emittenti_visibili: list[int] | None,
    ) -> None:
        self._emittenti = emittenti_visibili
        self._repo = repo or UiAdminRepository()
        self._v = PayloadValidator(validation_code=E_PRESET_VALIDATION)

    # =================================================================
    # Read
    # =================================================================

    # Scopo: Lista preset di una lista. 404 (E_UI_LISTA_NON_TROVATA) se
    #        lista_id non esiste o non e' attivo.
    # ⭐ Forma `{results, count}` — vedi la nota su `list_colonne_admin`:
    #    conteggio da query SUA, mai `len(results)`.
    def list_preset(self, lista_id: int) -> dict[str, Any]:
        self._guard_lista_exists(lista_id)
        return {
            "results": self._repo.list_preset_by_lista(lista_id, emittente_ids=self._emittenti),
            "count": self._repo.count_preset_by_lista(lista_id, emittente_ids=self._emittenti),
        }

    # Scopo: Dettaglio singolo preset. 404 (E_UI_PRESET_NON_TROVATO) se
    #        l'id non esiste o e' di un'azienda fuori dal perimetro. Ogni
    #        scrittura su un preset esistente passa di qui.
    def get_preset(self, preset_id: int) -> dict[str, Any]:
        result = testata_o_not_found(
            self._repo.get_preset, preset_id,
            code=E_PRESET_NOT_FOUND, message="Preset lista non trovato.",
            id_name="preset_id", function_name="lista_preset_admin_service.get_preset",
        )
        ErrorManager.require(
            self._azienda_visibile(result["emittente_fiscale_id"]),
            code=E_PRESET_NOT_FOUND,
            message="Preset lista non trovato.",
            detail=f"preset_id={preset_id}",
        )
        return result

    # Scopo: Il preset di questa azienda e' nel perimetro di chi agisce?
    #        Senza azienda (sistema, ruolo) lo e' sempre.
    def _azienda_visibile(self, emittente_fiscale_id: int | None) -> bool:
        return (
            emittente_fiscale_id is None
            or self._emittenti is None
            or emittente_fiscale_id in self._emittenti
        )

    # =================================================================
    # Create / Update / Delete - testata
    # =================================================================

    # Scopo: Crea un nuovo preset (testata). Valida payload, applica
    #        defaults applicativi, esegue INSERT e mappa eventuali
    #        violazioni unique/FK/CHECK su codici applicativi parlanti.
    def create_preset(
        self,
        payload: dict[str, Any],
    ) -> dict[str, Any]:
        self._v.validate_allowed_keys(
            payload,
            allowed=CREATE_KEYS,
            message="Payload preset non valido.",
        )
        data = self._build_create_data(payload)
        ErrorManager.require(
            self._azienda_visibile(data["emittente_fiscale_id"]),
            code=E_PRESET_VALIDATION,
            message="L'azienda del preset non e' fra quelle che vedi.",
            context={"field": "emittente_fiscale_id"},
        )
        # Lista deve esistere e essere attiva (404 unificato).
        self._guard_lista_exists(data["lista_id"])

        try:
            new_id = self._repo.create_preset(data)
        except IntegrityError as exc:
            map_integrity_error(
                exc,
                unique_constraints=_UNIQUE_CONSTRAINTS,
                check_constraints=_CHECK_CONSTRAINTS,
                fallback_code=E_PRESET_VALIDATION,
                fallback_message="Violazione vincolo DB su preset lista.",
                context={
                    "lista_id": data.get("lista_id"),
                    "codice": data.get("codice"),
                    "ambito": data.get("ambito"),
                },
            )
        return self.get_preset(new_id)

    # Scopo: Aggiorna preset sui soli campi presenti nel payload. Reject
    #        di campi immutabili PRIMA della validazione altri campi per
    #        messaggio parlante.
    def update_preset(
        self,
        preset_id: int,
        payload: dict[str, Any],
    ) -> dict[str, Any]:
        self._v.guard_positive_int(preset_id, field="preset_id")
        # 404 unificato: legge il dettaglio per validare l'id.
        self.get_preset(preset_id)

        immutabili = {
            "lista_id", "ambito", "profilo_accesso_id", "emittente_fiscale_id"
        }
        intersect = sorted(set(payload.keys()) & immutabili)
        if intersect:
            ErrorManager.raise_error(
                code=E_PRESET_VALIDATION,
                message="Campi immutabili presenti in payload update.",
                detail=f"campi non aggiornabili={intersect!r}",
            )

        self._v.validate_allowed_keys(
            payload,
            allowed=UPDATE_KEYS,
            message="Payload preset non valido.",
        )
        data = self._build_update_data(payload)
        self._v.require_campi_da_aggiornare(
            data,
            detail=f"allowed_keys={sorted(UPDATE_KEYS)!r}",
        )

        try:
            updated = self._repo.update_preset(preset_id, data)
        except IntegrityError as exc:
            map_integrity_error(
                exc,
                unique_constraints=_UNIQUE_CONSTRAINTS,
                fallback_code=E_PRESET_VALIDATION,
                fallback_message="Violazione vincolo DB su preset lista.",
                context={"preset_id": preset_id},
            )
        ErrorManager.require(
            updated,
            code=E_PRESET_NOT_FOUND,
            message="Preset lista non trovato.",
            detail=f"preset_id={preset_id}",
        )
        return self.get_preset(preset_id)

    # Scopo: Cancella preset. ON DELETE SET NULL su lista_preferenza_utente
    #        (DB-2) preserva le preferenze, con `preset_base_id` NULL: il
    #        trigger `ui.trgfn_preferenza_preset_base_snapshot` lo vede come
    #        un cambio di base e azzera snapshot e «ignora». Da li' vale il
    #        preset di base DI OGGI, che sceglie la risoluzione
    #        (`ui.fn_preset_di_base`), non il catalogo grezzo: se la cascata
    #        da' un altro preset il resolver risponde `preset_base_cambiato`
    #        e il banner propone il riallineamento; il catalogo resta solo
    #        quando nessun preset vale (brief-db-revisione-ui, BE1).
    def delete_preset(self, preset_id: int) -> dict[str, Any]:
        self._v.guard_positive_int(preset_id, field="preset_id")
        self.get_preset(preset_id)
        deleted = self._repo.delete_preset(preset_id)
        ErrorManager.require(
            deleted,
            code=E_PRESET_NOT_FOUND,
            message="Preset lista non trovato.",
            detail=f"preset_id={preset_id}",
        )
        return {"deleted": True, "id": preset_id}

    # =================================================================
    # Composizione preset (lista_preset_colonna)
    # =================================================================

    # Scopo: Restituisce la composizione del preset (ordine colonne +
    #        flag visibilita'/larghezza/fissata). 404 se preset assente.
    def list_preset_colonne(self, preset_id: int) -> list[dict[str, Any]]:
        self._v.guard_positive_int(preset_id, field="preset_id")
        # Garantisce 404 esplicito se l'id non esiste, evitando di tornare
        # lista vuota ambigua.
        self.get_preset(preset_id)
        return self._repo.list_preset_colonne(preset_id)

    # Scopo: Replace atomico della composizione di un preset. Valida il
    #        payload (lista di colonne con campi obbligatori), poi delega
    #        alla repository la transazione DELETE+INSERT.
    def replace_preset_colonne(
        self,
        preset_id: int,
        payload: dict[str, Any],
    ) -> dict[str, Any]:
        self._v.guard_positive_int(preset_id, field="preset_id")
        # 404 se preset inesistente.
        self.get_preset(preset_id)

        self._v.validate_allowed_keys(
            payload,
            allowed=frozenset({"colonne"}),
            message="Payload composizione preset non valido.",
        )
        # Una lista di voci, ogni voce un oggetto (BB): assente e' un 400, mai
        # «vuota» — la composizione si sostituisce in blocco.
        normalized = self._v.voci(
            payload.get("colonne"), self._validate_colonna_row, campo="colonne",
        )
        seen_colonne: set[int] = set()
        for idx, row in enumerate(normalized):
            if row["colonna_id"] in seen_colonne:
                ErrorManager.raise_error(
                    code=E_PRESET_VALIDATION,
                    message="Colonna duplicata nella composizione preset.",
                    detail=f"colonne[{idx}] colonna_id={row['colonna_id']} ripetuta",
                )
            seen_colonne.add(row["colonna_id"])

        # La colonna che non esiste la dice il DB (`E_PADRE_INESISTENTE`, un
        # `P0001`, non un `IntegrityError`): per questo il traduttore e'
        # `translate_db_errors`, che porta il campo `colonna_id` sulla chiave
        # `colonne`. La colonna di un'altra lista e' la FK composita (giro 2b
        # di brief-db-revisione-ui, U14): `lista_id` della riga lo scrive il DB
        # dal preset (`ui.trgfn_preset_riga_contenitore`), il BE non lo passa.
        # La PK preset+colonna resta al ripiego (la duplicazione e' gia'
        # bloccata da seen_colonne).
        with translate_db_errors(
            context={"preset_id": preset_id},
            fk_constraints=_FK_COMPOSIZIONE,
            fallback_code=E_PRESET_VALIDATION,
            fallback_message="Violazione vincolo DB su composizione preset.",
            campi_payload=_CAMPI_COMPOSIZIONE,
        ):
            inserted = self._repo.replace_preset_colonne(
                preset_id, normalized
            )
        return {"preset_id": preset_id, "inserted": inserted}

    # =================================================================
    # Helpers privati
    # =================================================================

    # Scopo: Normalizza il payload create. Default applicativo: la bozza
    #        nasce SPENTA (`attivo=False`, Q26 di brief-db-revisione-ui): si
    #        compone e poi si accende, e accenderla e' il gesto che incontra
    #        il preset gia' acceso nello stesso posto. Il JSONB
    #        ordinamento_default e' accettato come lista; conversione a
    #        JSON la fa il repository.
    def _build_create_data(self, payload: dict[str, Any]) -> dict[str, Any]:
        data: dict[str, Any] = {}
        data["lista_id"] = self._v.require_positive_int(payload, "lista_id")
        data["codice"] = self._v.require_string(
            payload, "codice", max_len=_MAX_CODICE_LEN
        )
        data["descrizione"] = self._v.require_string(
            payload, "descrizione", max_len=_MAX_DESCRIZIONE_LEN
        )
        ambito = self._v.require_string(payload, "ambito")
        ErrorManager.require(
            ambito in _AMBITI_AMMESSI,
            code=E_PRESET_VALIDATION,
            message="Ambito preset non valido.",
            detail=f"ambito='{ambito}', ammessi={sorted(_AMBITI_AMMESSI)!r}",
        )
        data["ambito"] = ambito

        # Refs condizionali. Il CHECK DB e' la guard finale: qui
        # accettiamo coerenze ovvie e lasciamo il resto al CHECK.
        if ambito == "ruolo":
            data["profilo_accesso_id"] = self._v.require_positive_int(
                payload, "profilo_accesso_id",
                message="profilo_accesso_id obbligatorio quando ambito='ruolo'.",
            )
            data["emittente_fiscale_id"] = None
        elif ambito == "emittente_fiscale":
            data["emittente_fiscale_id"] = self._v.require_positive_int(
                payload, "emittente_fiscale_id",
                message="emittente_fiscale_id obbligatorio quando ambito='emittente_fiscale'.",
            )
            data["profilo_accesso_id"] = None
        else:  # sistema
            data["profilo_accesso_id"] = None
            data["emittente_fiscale_id"] = None

        attivo = self._v.optional_bool(payload, "attivo")
        data["attivo"] = bool(attivo) if attivo is not None else False

        # pagina_dimensione: qui solo la FORMA (un intero). Quali misure sono
        # ammesse lo dice il catalogo `ui.misure_pagina`, e lo fa rispettare
        # il DB prima della FK (`E_PADRE_INESISTENTE` sul campo
        # `pagina_dimensione`, 400 dal middleware; dal 2026-12-03, Q-PI-1 (a)
        # di brief-db-padre-inesistente-prima-della-fk). ⛔ Nessun tetto qui: era una seconda regola, diversa dal
        # catalogo (ammetteva 37, che il paginatore non offre).
        pag_dim = self._v.optional_positive_int(payload, "pagina_dimensione")
        if pag_dim is not None:
            data["pagina_dimensione"] = pag_dim

        if "ordinamento_default" in payload:
            value = payload["ordinamento_default"]
            ErrorManager.require(
                value is None or isinstance(value, list),
                code=E_PRESET_VALIDATION,
                message="ordinamento_default deve essere una lista o null.",
            )
            data["ordinamento_default"] = value

        return data

    # Scopo: Normalizza il payload update sui soli campi mutabili
    #        presenti. Salta chiavi assenti per non sovrascrivere.
    def _build_update_data(self, payload: dict[str, Any]) -> dict[str, Any]:
        data: dict[str, Any] = {}
        if "codice" in payload:
            data["codice"] = self._v.require_string(
                payload, "codice", max_len=_MAX_CODICE_LEN
            )
        if "descrizione" in payload:
            data["descrizione"] = self._v.require_string(
                payload, "descrizione", max_len=_MAX_DESCRIZIONE_LEN
            )
        if "attivo" in payload:
            value = self._v.optional_bool(payload, "attivo")
            ErrorManager.require(
                value is not None,
                code=E_PRESET_VALIDATION,
                message="Il campo 'attivo' non puo' essere NULL.",
                detail="field=attivo",
            )
            data["attivo"] = bool(value)
        if "pagina_dimensione" in payload:
            # Solo la forma: l'ammissibilita' la decide il catalogo a DB
            # (vedi `_build_create_data`). NULL = «il default».
            data["pagina_dimensione"] = self._v.optional_positive_int(
                payload, "pagina_dimensione"
            )
        if "ordinamento_default" in payload:
            value = payload["ordinamento_default"]
            ErrorManager.require(
                value is None or isinstance(value, list),
                code=E_PRESET_VALIDATION,
                message="ordinamento_default deve essere una lista o null.",
            )
            data["ordinamento_default"] = value
        return data

    # Scopo: Valida una singola riga di composizione preset.
    def _validate_colonna_row(
        self, raw: dict[str, Any], idx: int,
    ) -> dict[str, Any]:
        self._v.validate_allowed_keys(
            raw,
            allowed=frozenset({
                "colonna_id", "ordine", "larghezza",
                "visibile", "fissata",
            }),
            message=f"colonne[{idx}]: campi non supportati.",
        )
        out: dict[str, Any] = {
            "colonna_id": self._v.require_positive_int(
                raw, "colonna_id",
                message=f"colonne[{idx}]: 'colonna_id' obbligatorio.",
            ),
            "ordine": self._v.require_positive_int(
                raw, "ordine",
                message=f"colonne[{idx}]: 'ordine' obbligatorio (intero positivo).",
            ),
        }
        larghezza = self._v.optional_positive_int(
            raw, "larghezza",
            message=f"colonne[{idx}]: 'larghezza' deve essere intero positivo.",
        )
        if larghezza is not None:
            out["larghezza"] = larghezza
        visibile = self._v.optional_bool(raw, "visibile")
        out["visibile"] = bool(visibile) if visibile is not None else True
        fissata = self._v.optional_bool(raw, "fissata")
        out["fissata"] = bool(fissata) if fissata is not None else False
        return out

    # Scopo: Verifica che `lista_id` esista e sia attivo, sollevando
    #        E_UI_LISTA_NON_TROVATA altrimenti.
    def _guard_lista_exists(self, lista_id: int) -> None:
        ErrorManager.require(
            self._repo.get_definizione(lista_id) is not None,
            code=E_LISTA_NOT_FOUND,
            message="Lista non trovata.",
            detail=f"lista_id={lista_id}",
        )
