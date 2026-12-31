# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La vetrina del negozio dal lato dell'operatore: gli articoli in
#        vendita e le categorie (guida negozio-area-clienti §3).
# Note: ⛔ Le regole stanno nei verbi del DB: solo merce, l'omaggio solo
#       sull'azienda, la categoria della stessa azienda o comune, la riga
#       comune al solo super admin. Qui si legge la forma del corpo e si dice
#       PER QUALE AZIENDA si scrive:
#       - `generale` vero: la riga comune a tutte (azienda vuota);
#       - `emittente_soggetto_ruolo_id` nel corpo: la riga di quell'azienda,
#         quando si riscrive una riga che c'e' gia';
#       - altrimenti l'azienda su cui chi agisce sta lavorando.
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any

from apps.anagrafiche.db.emittenti_fiscali_repository import EmittentiFiscaliRepository
from apps.core.services.list_helpers import collezione_completa, pagina_con_totale
from apps.core.services.payload_helpers import (
    INTEGER_MAX,
    PayloadValidator,
    make_db_errors_translator,
)
from apps.core.services.error_manager import ErrorManager
from apps.core.services.error_messages_fallback import USER_MESSAGE_FALLBACK
from apps.core.services.perimetro_emittente import E_EMITTENTE_NON_RISOLTO, emittente_per_scrivere
from apps.core.services.service_errors import E_VALIDATION_INPUT
from apps.shop.db.vetrina_repository import VetrinaRepository

_FN = "shop.vetrina_service"

CHIAVI_VENDIBILE = frozenset({
    "articolo_id", "generale", "emittente_soggetto_ruolo_id", "vendibile", "omaggio", "categoria_ids",
})
CHIAVI_CATEGORIA_NUOVA = frozenset({
    "generale", "codice", "descrizione", "ordine", "attivo",
})
CHIAVI_CATEGORIA = frozenset({"codice", "descrizione", "ordine", "attivo"})

# Le misure delle colonne (`shop.categorie.codice`, `.descrizione`).
CODICE_MAX = 30
DESCRIZIONE_MAX = 120
# Quante categorie al massimo in un gesto: oltre non e' una scelta a video.
CATEGORIE_MAX = 200

_v = PayloadValidator(validation_code=E_VALIDATION_INPUT)

# Il doppione lo dice l'indice: il verbo non lo traduce.
_db_errors = make_db_errors_translator(
    fn_prefix=_FN,
    fallback_code=E_VALIDATION_INPUT,
    fallback_message="Violazione di vincolo sulla vetrina del negozio.",
    unique_constraints={
        "uq_categorie_emittente_codice": (
            E_VALIDATION_INPUT, "Esiste già una categoria con questo codice.", "codice",
        ),
    },
)


class VetrinaService:
    """Gli articoli in vendita e le categorie."""

    def __init__(
        self, repo: VetrinaRepository | None = None,
        emittenti: EmittentiFiscaliRepository | None = None,
    ) -> None:
        self._repo = repo or VetrinaRepository()
        self._emittenti = emittenti or EmittentiFiscaliRepository()

    # Scopo: una pagina degli articoli in vendita.
    def list_vendibili(self, **params: Any) -> dict[str, Any]:
        return pagina_con_totale(*self._repo.list_vendibili(**params))

    # Scopo: una pagina delle categorie.
    def list_categorie(self, **params: Any) -> dict[str, Any]:
        return pagina_con_totale(*self._repo.list_categorie(**params))

    # Scopo: le categorie fra cui scegliere per una riga in vendita.
    def list_categorie_sceglibili(
        self, user: Any, *, generale: bool, emittente_sr_id: int | None,
    ) -> dict[str, Any]:
        azienda = self._azienda(
            user, generale=generale, emittente_sr_id=emittente_sr_id,
            function_name=f"{_FN}.list_categorie_sceglibili",
        )
        return collezione_completa(self._repo.list_categorie_sceglibili(azienda))

    # Scopo: mette un articolo in vendita, o lo toglie, con le sue categorie.
    #        Scrive lo stato finale della coppia (articolo, azienda): ripeterla
    #        non cambia niente. `categoria_ids` assente non tocca le categorie;
    #        una lista vuota le toglie tutte.
    def scrivi_vendibile(self, user: Any, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_VENDIBILE)
        articolo_id = _v.require_uuid(payload, "articolo_id")
        vendibile = _v.require_bool(payload, "vendibile")
        omaggio = _v.optional_bool(payload, "omaggio") or False
        categoria_ids = self._categoria_ids(payload)
        azienda = self._azienda_del_corpo(user, payload, f"{_FN}.scrivi_vendibile")
        riga_id = self._repo.scrivi_vendibile(
            str(articolo_id), emittente_sr_id=azienda, vendibile=vendibile, omaggio=omaggio,
            categoria_ids=categoria_ids,
        )
        return {"articolo_vendibile_id": riga_id}

    # Scopo: crea una categoria, per l'azienda di chi agisce o comune a tutte.
    def crea_categoria(self, user: Any, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_CATEGORIA_NUOVA)
        campi = self._campi_categoria(payload)
        azienda = self._azienda_del_corpo(user, payload, f"{_FN}.crea_categoria")
        with _db_errors("crea_categoria"):
            categoria_id = self._repo.scrivi_categoria(None, emittente_sr_id=azienda, **campi)
        return {"categoria_id": categoria_id}

    # Scopo: cambia codice, nome, ordine e acceso/spento di una categoria.
    #        L'azienda non si cambia: il verbo tiene quella che la categoria ha.
    def modifica_categoria(self, categoria_id: int, payload: dict[str, Any]) -> dict[str, Any]:
        _v.validate_allowed_keys(payload, allowed=CHIAVI_CATEGORIA)
        campi = self._campi_categoria(payload)
        with _db_errors("modifica_categoria"):
            self._repo.scrivi_categoria(categoria_id, emittente_sr_id=None, **campi)
        return {"categoria_id": categoria_id}

    # =================================================================

    @staticmethod
    def _campi_categoria(payload: dict[str, Any]) -> dict[str, Any]:
        return {
            "codice": _v.require_string(payload, "codice", max_len=CODICE_MAX),
            "descrizione": _v.require_string(payload, "descrizione", max_len=DESCRIZIONE_MAX),
            "ordine": _v.optional_int(payload, "ordine", min_val=0, max_val=INTEGER_MAX),
            "attivo": _v.optional_bool(payload, "attivo"),
        }

    @staticmethod
    def _categoria_ids(payload: dict[str, Any]) -> list[int] | None:
        valori = payload.get("categoria_ids")
        if valori is None:
            return None
        if valori == []:
            return []
        return _v.interi_positivi(
            valori, campo="categoria_ids", massimo=CATEGORIE_MAX, senza_doppi=True,
        )

    def _azienda_del_corpo(self, user: Any, payload: dict[str, Any], function_name: str) -> int | None:
        return self._azienda(
            user,
            generale=_v.optional_bool(payload, "generale") or False,
            emittente_sr_id=_v.optional_positive_int(payload, "emittente_soggetto_ruolo_id"),
            function_name=function_name,
        )

    # Scopo: l'azienda della riga, come `soggetto_ruolo_id`; None = comune a
    #        tutte. ⚠️ `generale` vince: una riga comune non ha un'azienda.
    #        Senza un'azienda scelta in alto (la modalita' «tutte») scrivere una
    #        riga d'azienda e' un 400 `E_EMITTENTE_NON_RISOLTO`.
    def _azienda(
        self, user: Any, *, generale: bool, emittente_sr_id: int | None, function_name: str,
    ) -> int | None:
        if generale:
            return None
        if emittente_sr_id is not None:
            return emittente_sr_id
        emittente_id = emittente_per_scrivere(user, function_name=function_name)
        azienda = self._emittenti.get_sr_id_by_fiscale_id(emittente_id)
        # ⛔ Qui `None` vuol dire «comune a tutte»: un'azienda scelta e non
        #    trovata non deve diventare una riga comune, senza errore.
        ErrorManager.require(
            azienda is not None,
            code=E_EMITTENTE_NON_RISOLTO,
            message=USER_MESSAGE_FALLBACK[E_EMITTENTE_NON_RISOLTO],
            detail=f"emittente_fiscale_id={emittente_id} senza soggetto_ruolo_id",
            function_name=function_name,
        )
        return azienda
