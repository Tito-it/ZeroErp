# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La base delle rotte sui FIGLI di un ruolo (`ruoli/<soggetto_ruolo_id>/…`:
#        contatti, indirizzi, conti bancari): prima di servire il figlio
#        verifica che il ruolo sia visibile a chi chiede.
# Note: ⛔ D-VS-3 (Tid, 2026-12-25; S-5 di
#       brief-be-fe-db-verifica-sicurezza-2026-12): i figli SEGUONO il ruolo
#       cliente. Chi non vede quel cliente non ne vede ne' ne scrive contatti,
#       indirizzi e conti. Fino a quel giorno la rotta accettava qualunque
#       `soggetto_ruolo_id`, e un operatore di un'azienda leggeva l'IBAN dei
#       clienti di un'altra.
#       ⚠️ Una rotta nuova sotto `ruoli/<int:soggetto_ruolo_id>/` nasce da
#       questa base: lo pretende `test_figli_ruolo_perimetro`.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from rest_framework.request import Request

from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.api.base_views import DomainAPIView
from apps.core.services.permissions_resolver import PermissionResolver


class FigliDelRuoloAPIView(DomainAPIView):
    """View di dominio il cui path porta il `soggetto_ruolo_id` del padre."""

    # Scopo: Il cancello del padre, per ogni metodo: 404 `E_ANAG_NOT_FOUND` se
    #        il ruolo non esiste o e' fuori dal perimetro di chi chiede, la
    #        stessa risposta. Dopo autenticazione e permessi (`super()`).
    def initial(self, request: Request, *args: Any, **kwargs: Any) -> None:
        super().initial(request, *args, **kwargs)
        SoggettiService().richiedi_ruolo_in_perimetro(
            int(kwargs["soggetto_ruolo_id"]),
            PermissionResolver.get_emittenti_sr_ids(request.user, cache={}),
        )
