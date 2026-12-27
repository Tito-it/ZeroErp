# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'agenda dell'operatore e gli avvisi al login. Le regole (che cosa e'
#        una voce, in quale fascia cade, chi vede il reparto) stanno nel
#        database: qui si valida la vista e si mettono insieme voci e conteggi.
#        Guida: docs/it/guide/gestione-pratiche.md, «L'agenda dell'operatore».
# ------------------------------------------------------------

from typing import Any

from apps.core.services.list_helpers import pagina_con_totale, validate_enum_param
from apps.core.services.payload_helpers import make_db_errors_translator
from apps.core.services.permissions_resolver import PermissionResolver
from apps.pratiche.db.agenda_repository import AgendaRepository

_FN = "agenda_service"
AZIONE_AGENDA_REPARTO = "vedi_agenda_reparto"
VISTA_PERSONALE = "PERSONALE"
VISTE: tuple[str, ...] = (VISTA_PERSONALE, "REPARTO")

_db_errors = make_db_errors_translator(
    fn_prefix=_FN,
    fallback_code="E_PRATICA_VALIDATION",
    fallback_message="Lettura dell'agenda non riuscita.",
)


# Scopo: L'agenda di chi e' collegato: una pagina di voci, i conteggi di tutte,
#        e se puo' passare alla vista del reparto.
# Note: ⭐ il rifiuto della vista del reparto e' del database. Il flag serve a
#       non mostrare una scelta che non porta a niente.
def leggi(user: Any, *, vista: str | None, limit: int, offset: int) -> dict[str, Any]:
    scelta = validate_enum_param(
        vista,
        allowed=VISTE,
        param_name="vista",
        error_code="E_PRATICA_VALIDATION",
        function_name=f"{_FN}.leggi",
    ) or VISTA_PERSONALE
    repo = AgendaRepository()
    with _db_errors("leggi"):
        voci, totale = repo.list_voci(scelta, limit=limit, offset=offset)
        conteggi = repo.list_conteggi(scelta)
        reparto = (
            PermissionResolver.check_azione(user, AZIONE_AGENDA_REPARTO)
            and repo.ha_reparto(user.id)
        )
    return {
        "vista": scelta,
        "vista_reparto_disponibile": reparto,
        "conteggi": conteggi,
        **pagina_con_totale(voci, totale),
    }
