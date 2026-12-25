# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il cancello del ruolo (`FigliDelRuoloAPIView`) per i test API senza
#        DB dei figli del ruolo: il ruolo del path e' visibile. Chi prova il
#        cancello sta in `test_figli_ruolo_perimetro`.
# ------------------------------------------------------------

from __future__ import annotations

from unittest import TestCase
from unittest.mock import Mock, patch

from apps.anagrafiche.services.soggetti_service import SoggettiService


# Scopo: accende per la durata del test un ruolo visibile (o, con
#        `visibile=False`, fuori perimetro), e restituisce la lettura mockata.
# ⚠️ Mocka il solo repository del cancello: il rifiuto resta quello vero.
def ruolo_del_path(test: TestCase, *, visibile: bool = True) -> Mock:
    servizio = SoggettiService()
    repo = Mock()
    repo.ruolo_in_perimetro.return_value = visibile
    servizio._repo = repo
    for cancello in (
        patch("apps.anagrafiche.api.figli_ruolo.SoggettiService", return_value=servizio),
        patch(
            "apps.anagrafiche.api.figli_ruolo.PermissionResolver.get_emittenti_sr_ids",
            return_value=[1],
        ),
    ):
        cancello.start()
        test.addCleanup(cancello.stop)
    return repo.ruolo_in_perimetro
