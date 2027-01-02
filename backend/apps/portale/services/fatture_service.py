# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le fatture dell'area clienti, lato cliente: che cosa resta da pagare,
#        l'elenco, il dettaglio, il PDF e la richiesta della mail
#        (brief-area-clienti-fatture-e-saldi §8 e §10.6).
# Note: ⛔ Nessun numero nasce qui: totali, residui, scaduto e stato del
#       pagamento li rende il DB, e questo modulo li passa come sono.
#       ⛔ I rifiuti (`E_FATTURA_NON_TROVATA`, `E_PORTALE_MAIL_*`) li solleva il
#       DB e li traduce il punto comune. Qui si rifiuta solo un filtro fuori
#       vocabolario, prima della lettura.
# ------------------------------------------------------------

from __future__ import annotations

from datetime import date
from typing import Any

from apps.core.services.list_helpers import pagina_con_totale, validate_enum_param
from apps.core.services.service_errors import E_VALIDATION_INPUT
from apps.core.services.storage import DocumentStorage, get_storage
from apps.portale.db.fatture_repository import FattureRepository
from apps.portale.services.file_concesso import file_concesso

# I filtri dell'elenco, come li legge `shop.fn_fatture` (`p_filtro`). Senza
# filtro valgono tutte.
FILTRI_FATTURE = ("TUTTE", "DA_PAGARE", "SCADUTE")


class FattureService:
    """Le fatture come le legge il cliente."""

    def __init__(
        self, repo: FattureRepository | None = None, storage: DocumentStorage | None = None,
    ) -> None:
        self._repo = repo or FattureRepository()
        self._storage_factory = (lambda: storage) if storage is not None else get_storage

    # Scopo: le due cifre in testa alla pagina, per valuta, col giorno a cui
    #        valgono.
    def get_totali(self) -> dict[str, Any]:
        return self._repo.get_totali()

    # Scopo: una pagina dell'elenco, coi filtri. Il conto segue i filtri.
    def list_fatture(
        self, *, limit: int, offset: int, filtro: str | None = None,
        dal: date | None = None, al: date | None = None,
    ) -> dict[str, Any]:
        validate_enum_param(
            filtro, allowed=FILTRI_FATTURE, param_name="filtro",
            error_code=E_VALIDATION_INPUT, function_name="FattureService.list_fatture",
        )
        pagina = self._repo.list_fatture(limit=limit, offset=offset, filtro=filtro, dal=dal, al=al)
        return pagina_con_totale(pagina["righe"], pagina["totale_righe"])

    # Scopo: il dettaglio di una fattura.
    def get_fattura(self, fattura_id: int) -> dict[str, Any]:
        return self._repo.get_fattura(fattura_id)

    # Scopo: chiede la fattura per mail. Rende lo stato della richiesta, con
    #        cui la pagina aggiorna la riga senza rileggere l'elenco.
    def chiedi_mail(self, fattura_id: int) -> dict[str, Any]:
        return self._repo.chiedi_mail(fattura_id)

    # Scopo: il PDF di una fattura del cliente. ⛔ Non lo produce.
    def pdf(self, fattura_id: int) -> dict[str, Any]:
        return file_concesso(
            self._storage_factory(), self._repo.get_pdf(fattura_id), f"fattura_id={fattura_id}",
        )
