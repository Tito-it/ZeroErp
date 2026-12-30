# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'azienda in alto nell'area clienti, sul DB vero e nella sessione di
#        una veste CLIENTE: il nome, il logo quando c'e', il 404 quando manca.
# ------------------------------------------------------------

"""Indice test:

1. test_senza_logo — il nome dell'azienda del cliente, impronta vuota, logo 404
2. test_col_logo — l'impronta, la miniatura PNG, il 304 con l'ETag
"""

from __future__ import annotations

import tempfile
import unittest
from io import BytesIO
from pathlib import Path
from unittest.mock import patch

from django.contrib.auth.models import User
from django.db import connection, transaction
from PIL import Image
from rest_framework.test import APIClient

from apps.core.api.multi_veste_token_serializer import emetti_refresh_veste
from apps.core.db._helpers import row_to_dict
from apps.core.services.storage.filesystem import build_filesystem_storage
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto

_URL = "/api/v1/portale/azienda/"
_SERVICE = "apps.anagrafiche.services.soggetti_immagini_service"
_IMPRONTA = "a" * 64


class AziendaDellAreaDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cartella = tempfile.TemporaryDirectory()
        self.addCleanup(cartella.cleanup)
        self.storage = build_filesystem_storage(root=Path(cartella.name), prefix="documenti")
        for bersaglio in (
            patch("apps.core.api.jwt_audit_authentication.verifica_obblighi", return_value=None),
            patch(f"{_SERVICE}.get_storage", return_value=self.storage),
        ):
            bersaglio.start()
            self.addCleanup(bersaglio.stop)
        with connection.cursor() as cur:
            cur.execute("SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio(%s)", ["azienda be"])
            mondo = row_to_dict(cur)
            assert mondo is not None
            cur.execute(
                "SELECT s.id::text, s.ragione_sociale_completa"
                "  FROM script.fn_veste_della_sessione(%s, %s) v"
                "  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = v.emittente_soggetto_ruolo_id"
                "  JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id",
                [mondo["cliente_identita_id"], mondo["cliente_auth_user_id"]],
            )
            self.azienda, self.nome = cur.fetchone()
        utente = User.objects.get(id=mondo["cliente_auth_user_id"])
        access = emetti_refresh_veste(
            utente, {"id": mondo["cliente_identita_id"], "ruolo_applicativo": "CLIENTE"},
        ).access_token
        self.http = APIClient()
        self.http.credentials(HTTP_AUTHORIZATION=f"Bearer {access}")

    def test_senza_logo(self) -> None:
        risposta = self.http.get(_URL)
        self.assertEqual(risposta.status_code, 200, risposta.content)
        self.assertEqual(risposta.json()["data"], {"nome": self.nome, "immagine_sha256": None})
        with transaction.atomic():
            self.assertEqual(self.http.get(f"{_URL}logo/").status_code, 404)
            transaction.set_rollback(True)

    def test_col_logo(self) -> None:
        file = BytesIO()
        Image.new("RGB", (40, 20), "red").save(file, format="PNG")
        chiave = f"soggetti/{self.azienda}/logo.png"
        self.storage.write(chiave, file.getvalue(), content_type="image/png")
        self._scrivi_riga(chiave, len(file.getvalue()))

        self.assertEqual(self.http.get(_URL).json()["data"]["immagine_sha256"], _IMPRONTA)
        logo = self.http.get(f"{_URL}logo/")
        self.assertEqual((logo.status_code, logo["Content-Type"]), (200, "image/png"))
        di_nuovo = self.http.get(f"{_URL}logo/", HTTP_IF_NONE_MATCH=logo["ETag"])
        self.assertEqual(di_nuovo.status_code, 304)

    # Scopo: il logo com'e' dopo un caricamento, scritto dal verbo del DB nella
    #        sessione di un super admin.
    def _scrivi_riga(self, chiave: str, peso: int) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT dbops.fn_pgtap_entra_come_super_admin(%s)", ["azienda be"])
            cur.execute(
                "SELECT anagrafiche.fn_imposta_immagine_soggetto("
                "%s::uuid, 'image/png', 'logo.png', %s, %s, %s)",
                [self.azienda, peso, chiave, _IMPRONTA],
            )


if __name__ == "__main__":
    unittest.main()
