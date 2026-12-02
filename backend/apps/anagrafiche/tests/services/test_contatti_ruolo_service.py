# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari dei contatti del RUOLO in `SoggettiService`: la cascata
#        per tipo della lista (`get_contatti_ruolo`) e la cancellazione con
#        l'ownership del ruolo (`delete_contatto_ruolo`). Fino al 2026-12-02
#        stavano nelle view di `views_contatti_ruolo`. Il repository e' finto:
#        qui si prova la regola, le letture le prova
#        `tests/db/test_spegnimento_soggetto_db` (test 5) sul DB vero.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_cascata_vince_il_livello_piu_vicino — per tipo vince istanza, poi ruolo, poi soggetto
 2) test_cascata_ruolo_inesistente_404 — il ruolo che non c'e' e' E_ANAG_NOT_FOUND, senza letture
 3) test_delete_ruolo_ownership_del_ruolo — il repository riceve l'ownership del ruolo, non del soggetto
 4) test_delete_ruolo_non_trovato_404 — nessuna riga cancellata = E_ANAG_NOT_FOUND
 5) test_delete_repository_una_sola_ownership — nessuna o due ownership: ValueError, nessun SQL
"""

from unittest import TestCase
from unittest.mock import MagicMock, patch

from apps.anagrafiche.db.soggetti_repository import SoggettiRepository
from apps.anagrafiche.error_codes import E_ANAG_NOT_FOUND
from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.services.service_errors import ServiceError

_RESOLVE = "apps.anagrafiche.db._helpers.resolve_soggetto_id"


def _c(id_: int, tipo: int, fonte: str) -> dict:
    return {"id": id_, "tipo_contatto_id": tipo, "fonte": fonte}


class ContattiRuoloServiceTests(TestCase):
    def _svc(self, repo: MagicMock) -> SoggettiService:
        svc = SoggettiService()
        svc._repo = repo
        return svc

    # 1. Tipo 1 su tutti e tre i livelli, tipo 2 su ruolo e soggetto, tipo 3
    #    sul solo soggetto: vincono 10 (istanza), 21 (ruolo), 32 (soggetto).
    @patch(_RESOLVE, return_value="sogg-uuid")
    def test_cascata_vince_il_livello_piu_vicino(self, _resolve):
        repo = MagicMock()
        repo.list_contatti_livelli_ruolo.return_value = [
            _c(10, 1, "istanza"),
            _c(20, 1, "ruolo"), _c(21, 2, "ruolo"),
            _c(30, 1, "soggetto"), _c(31, 2, "soggetto"), _c(32, 3, "soggetto"),
        ]
        out = self._svc(repo).get_contatti_ruolo(7, 99)
        self.assertEqual([c["id"] for c in out["contatti_ruolo"]], [10, 21])
        self.assertEqual([c["id"] for c in out["contatti_soggetto"]], [32])
        repo.list_contatti_livelli_ruolo.assert_called_once_with(7, "sogg-uuid", 99)

    # 2. Il ruolo che non c'e': il 404 di `resolve_soggetto_id`, prima di leggere.
    def test_cascata_ruolo_inesistente_404(self):
        repo = MagicMock()
        errore = ServiceError(code=E_ANAG_NOT_FOUND, message="Ruolo non trovato.")
        with patch(_RESOLVE, side_effect=errore), self.assertRaises(ServiceError) as ctx:
            self._svc(repo).get_contatti_ruolo(7, None)
        self.assertEqual(ctx.exception.code, E_ANAG_NOT_FOUND)
        repo.list_contatti_livelli_ruolo.assert_not_called()

    # 3. La cancellazione dalla rotta del ruolo filtra sul ruolo.
    def test_delete_ruolo_ownership_del_ruolo(self):
        repo = MagicMock()
        repo.delete_contatto.return_value = True
        self.assertEqual(self._svc(repo).delete_contatto_ruolo(7, 55), {"deleted": True})
        repo.delete_contatto.assert_called_once_with(55, soggetto_ruolo_id=7)

    # 4. Contatto di un altro ruolo, o che non c'e': 404.
    def test_delete_ruolo_non_trovato_404(self):
        repo = MagicMock()
        repo.delete_contatto.return_value = False
        with self.assertRaises(ServiceError) as ctx:
            self._svc(repo).delete_contatto_ruolo(7, 55)
        self.assertEqual(ctx.exception.code, E_ANAG_NOT_FOUND)

    # 5. Una DELETE senza ownership cancellerebbe il contatto di chiunque.
    @patch("apps.anagrafiche.db.soggetti_repository.connection")
    def test_delete_repository_una_sola_ownership(self, conn):
        repo = SoggettiRepository()
        with self.assertRaises(ValueError):
            repo.delete_contatto(55)
        with self.assertRaises(ValueError):
            repo.delete_contatto(55, soggetto_id="sogg-uuid", soggetto_ruolo_id=7)
        conn.cursor.assert_not_called()
