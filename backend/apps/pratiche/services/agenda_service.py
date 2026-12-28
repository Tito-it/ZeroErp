# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'agenda dell'operatore e gli avvisi al login. Le regole (che cosa e'
#        una voce, in quale fascia cade, chi vede il reparto) stanno nel
#        database: qui si valida la vista e si mettono insieme voci e conteggi.
#        Guida: docs/it/guide/gestione-pratiche.md, «L'agenda dell'operatore».
# ------------------------------------------------------------

from datetime import date
from typing import Any

from apps.core.services.error_manager import ErrorManager
from apps.core.services.list_helpers import pagina_con_totale, validate_enum_param
from apps.core.services.payload_helpers import make_db_errors_translator
from apps.core.services.permissions_resolver import PermissionResolver
from apps.pratiche.db.agenda_repository import AgendaRepository

_FN = "agenda_service"
AZIONE_AGENDA_REPARTO = "vedi_agenda_reparto"
VISTA_PERSONALE = "PERSONALE"
VISTE: tuple[str, ...] = (VISTA_PERSONALE, "REPARTO")
# Le fasce di `pratiche.fn_agenda_voci`, nell'ordine dei conteggi.
FASCE: tuple[str, ...] = (
    "RISPOSTA", "SCADUTA", "OGGI", "PRESTO", "PROSSIMA", "OLTRE", "SENZA_DATA", "IN_ATTESA", "SOSPESA",
)

_db_errors = make_db_errors_translator(
    fn_prefix=_FN,
    fallback_code="E_PRATICA_VALIDATION",
    fallback_message="Lettura dell'agenda non riuscita.",
)


# Scopo: L'agenda di chi e' collegato: una pagina di voci, i conteggi di tutte,
#        e se puo' passare alla vista del reparto.
# Params:
#   - fascia: solo le voci di quella fascia.
#   - dal, al: solo il lavoro che scade in quei giorni; vanno insieme.
# Note: ⭐ il rifiuto della vista del reparto e' del database. Il flag serve a
#       non mostrare una scelta che non porta a niente.
#       I conteggi non seguono i filtri: sono sempre di tutta la vista.
def leggi(
    user: Any, *, vista: str | None, limit: int, offset: int,
    fascia: str | None = None, dal: date | None = None, al: date | None = None,
) -> dict[str, Any]:
    scelta = validate_enum_param(
        vista,
        allowed=VISTE,
        param_name="vista",
        error_code="E_PRATICA_VALIDATION",
        function_name=f"{_FN}.leggi",
    ) or VISTA_PERSONALE
    validate_enum_param(
        fascia,
        allowed=FASCE,
        param_name="fascia",
        error_code="E_PRATICA_VALIDATION",
        function_name=f"{_FN}.leggi",
    )
    ErrorManager.require(
        (dal is None and al is None) or (dal is not None and al is not None and dal <= al),
        code="E_PRATICA_VALIDATION",
        message="Intervallo di date non valido.",
        detail="`dal` e `al` vanno insieme, e `dal` non segue `al`.",
        context={"dal": str(dal), "al": str(al), "parametro": "dal"},
        function_name=f"{_FN}.leggi",
        log_to_db=False,
    )
    repo = AgendaRepository()
    with _db_errors("leggi"):
        voci, totale = repo.list_voci(
            scelta, limit=limit, offset=offset, fascia=fascia, dal=dal, al=al)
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
