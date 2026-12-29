# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Service della matrice utility / tipi di listino
#        (config.listini_tipologie_utilities): legge tutte le coppie e ne
#        ammette o spegne una. La regola e il permesso li tiene il verbo del DB.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from apps.config.db.utilities_tipi_listino_repository import (
    UtilitiesTipiListinoRepository,
)
from apps.core.services.payload_helpers import PayloadValidator, translate_db_errors
from apps.core.services.testata_guard import o_not_found

E_CONFIG_VALIDATION = "E_CONFIG_VALIDATION"
E_CONFIG_MATRICE_NOT_FOUND = "E_CONFIG_MATRICE_NOT_FOUND"
E_CONFIG_MATRICE_DUPLICATA = "E_CONFIG_MATRICE_DUPLICATA"

# Due richieste insieme sulla stessa coppia MAI scritta: il verbo blocca la
# riga che c'e', non quella che manca, e la seconda trova l'UNIQUE.
_UNIQUE_CONSTRAINTS: dict[str, tuple[str, str]] = {
    "uq_listini_tipologie_utilities": (
        E_CONFIG_MATRICE_DUPLICATA,
        "La combinazione e' appena stata scritta da un'altra richiesta: ricaricare e riprovare.",
    ),
}

# Il corpo porta solo lo stato: la coppia sta nel percorso.
IMPOSTA_KEYS: frozenset[str] = frozenset({"attivo"})


class UtilitiesTipiListinoService:
    """Service admin della matrice utilities x tipi di listino."""

    def __init__(self) -> None:
        self._repo = UtilitiesTipiListinoRepository()
        self._v = PayloadValidator(validation_code=E_CONFIG_VALIDATION)

    # Scopo: Tutte le coppie utility / tipo di listino, ammesse o no.
    def list_coppie(self) -> list[dict[str, Any]]:
        return self._repo.list_coppie()

    # Scopo: Ammette o spegne un tipo di listino per un'utility; ritorna la
    #        coppia riletta. Ripeterla con lo stesso stato non cambia niente.
    # ⚠️ La coppia si legge PRIMA: un'utility o un tipo inesistenti sono un 404,
    #    e un id fuori da `smallint` non arriva mai al cast del verbo (500).
    def imposta_coppia(
        self, utility_id: int, tipologia_id: int, payload: dict[str, Any],
    ) -> dict[str, Any]:
        self._v.validate_allowed_keys(
            payload, allowed=IMPOSTA_KEYS, message="Payload matrice non valido.",
        )
        attivo = self._v.require_bool(payload, "attivo")
        self._leggi(utility_id, tipologia_id)
        with translate_db_errors(
            context={"utility_id": utility_id, "tipologia_id": tipologia_id, "attivo": attivo},
            fallback_code=E_CONFIG_VALIDATION,
            fallback_message="Violazione vincolo DB su matrice utility/tipi di listino.",
            unique_constraints=_UNIQUE_CONSTRAINTS,
        ):
            self._repo.imposta_coppia(utility_id, tipologia_id, attivo)
        return self._leggi(utility_id, tipologia_id)

    # Scopo: La coppia, o il 404 se l'utility o il tipo non esistono.
    def _leggi(self, utility_id: int, tipologia_id: int) -> dict[str, Any]:
        self._v.guard_positive_int(utility_id, field="utility_id")
        self._v.guard_positive_int(tipologia_id, field="tipologia_id")
        return o_not_found(
            self._repo.get_coppia(utility_id, tipologia_id),
            code=E_CONFIG_MATRICE_NOT_FOUND,
            message="Utility o tipo di listino non trovati.",
            function_name="utilities_tipi_listino_service",
            context={"utility_id": utility_id, "tipologia_id": tipologia_id},
        )
