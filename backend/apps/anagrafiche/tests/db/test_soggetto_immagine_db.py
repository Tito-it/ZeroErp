# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'immagine del soggetto, dalle ROTTE vere al DATABASE VERO: chi la
#        carica, chi la vede, che cosa resta nello storage (brief-db-be-fe-
#        immagine-del-soggetto §4). Storage vero su una cartella temporanea.
# Note: ⛔ La regola «chi puo'» e' del DB e ha il suo pgTAP
#       (`test-soggetti-immagini-v1.sql`): qui si prova che il backend la
#       chiama, la traduce, e tiene i file in pari con le righe.
#       Transazione ANNULLATA; `on_commit` si esegue subito (il commit vero
#       non arriva mai). Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) la propria foto senza permessi sui soggetti: carica, legge, 304, sostituisce, toglie, coi file in pari
2) il verbo rifiuta (un collega): 403, e il file appena scritto non resta
3) formato non ammesso (SVG, GIF), file rovinato, vuoto, troppo pesante: 400 sul campo `file`, niente nello storage
4) il logo: l'operatore legge quello della sua azienda senza l'area anagrafiche; fuori perimetro 404
5) la rotta dell'area: chi non ha livello sul soggetto riceve 403, chi lo ha legge e carica
6) il dettaglio del soggetto porta l'impronta e la terna `can_modifica_immagine`
7) le opzioni dell'emittente attivo portano l'impronta del logo
8) un'immagine con troppi pixel: 400 che parla dei pixel, non del formato
9) lo storage non configurato ferma la rimozione prima del verbo: la riga resta
"""
from __future__ import annotations

import tempfile
import unittest
from io import BytesIO
from pathlib import Path
from unittest.mock import patch

from django.core.files.uploadedfile import SimpleUploadedFile
from django.db import connection, transaction
from PIL import Image
from rest_framework.test import APIRequestFactory, force_authenticate

from apps.anagrafiche.api.views_soggetti_immagini import (
    EmittenteLogoView,
    ImmaginePropriaView,
    SoggettoImmagineView,
)
from apps.anagrafiche.services.soggetti_immagini_service import SoggettiImmaginiService
from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.api.error_responses import exception_to_error_response
from apps.core.db.emittente_attivo_repository import EmittenteAttivoRepository
from apps.core.services.storage.filesystem import build_filesystem_storage
from apps.core.services.utente_per_id import utente_per_id
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)

_SERVICE = "apps.anagrafiche.services.soggetti_immagini_service"


def _immagine(formato: str = "PNG", lato: int = 40, colore: str = "red") -> bytes:
    uscita = BytesIO()
    Image.new("RGB", (lato, lato), colore).save(uscita, format=formato)
    return uscita.getvalue()


class SoggettoImmagineDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_togli_immagine_soggetto(uuid)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cartella = tempfile.TemporaryDirectory()
        self.addCleanup(cartella.cleanup)
        self.radice = Path(cartella.name)
        storage = build_filesystem_storage(root=self.radice, prefix="documenti")
        for bersaglio in (
            patch(f"{_SERVICE}.get_storage", return_value=storage),
            patch(f"{_SERVICE}.transaction.on_commit", side_effect=lambda fn: fn()),
        ):
            bersaglio.start()
            self.addCleanup(bersaglio.stop)
        with connection.cursor() as cur:
            self.a = self._mondo(cur)
            self.b = self._mondo(cur)
        self._entra(self.a)

    # Un'azienda col suo operatore, che e' una persona. ⚠️ Due query: le righe
    # scritte dalla funzione non le vede la query che la chiama.
    def _mondo(self, cur) -> dict:
        cur.execute(
            "SELECT auth_user_id, identita_id, soggetto_ruolo_id"
            "  FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true)"
        )
        utente, identita, ruolo_azienda = cur.fetchone()
        apri_contesto_su(cur, utente)
        cur.execute(
            "SELECT ef.id, az.soggetto_id::text, pe.soggetto_id::text"
            "  FROM anagrafiche.emittenti_fiscali ef"
            "  JOIN anagrafiche.soggetti_ruoli az ON az.id = ef.soggetto_ruolo_id"
            "  JOIN anagrafiche.identita_digitali i ON i.id = %s"
            "  JOIN anagrafiche.soggetti_ruoli pe ON pe.id = i.soggetto_ruolo_id"
            " WHERE ef.soggetto_ruolo_id = %s",
            [identita, ruolo_azienda],
        )
        emittente, azienda, persona = cur.fetchone()
        return {
            "utente": utente, "identita": identita,
            "emittente": emittente, "azienda": azienda, "persona": persona,
        }

    # La sessione di un operatore, con la sua veste, come la apre il backend.
    def _entra(self, mondo: dict) -> None:
        self.utente = utente_per_id(mondo["utente"])
        with connection.cursor() as cur:
            for guc, valore in (
                ("app.ruolo_applicativo", "OPERATORE"),
                ("app.current_user_id", mondo["utente"]),
                ("app.current_identita_id", mondo["identita"]),
                ("app.current_emittente_id", ""),
            ):
                cur.execute("SELECT set_config(%s, %s, true)", [guc, str(valore)])

    def _concedi_anagrafiche(self, mondo: dict) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'anagrafiche', 'TUTTO'::config.livello_accesso)",
                [mondo["utente"]],
            )
        self._entra(mondo)

    # Una chiamata alla view, in un SAVEPOINT: un rifiuto del DB non deve
    # rovinare la transazione del test.
    def _chiama(self, view, metodo: str, *, file=None, etag=None, **kwargs):
        dati = {"file": file} if file is not None else {}
        intestazioni = {"HTTP_IF_NONE_MATCH": etag} if etag else {}
        fabbrica = getattr(APIRequestFactory(), metodo)
        richiesta = (
            fabbrica("/x/", dati, format="multipart", **intestazioni) if metodo == "put"
            else fabbrica("/x/", **intestazioni)
        )
        force_authenticate(richiesta, user=self.utente)
        punto = transaction.savepoint_create()
        try:
            risposta = view.as_view()(richiesta, **kwargs)
        except Exception as exc:  # in linea lo traduce `ApiExceptionMiddleware`
            risposta = exception_to_error_response(exc)
        if risposta.status_code >= 400:
            transaction.savepoint_rollback(punto)
        else:
            transaction.savepoint_commit(punto)
        return risposta

    def _file(self) -> list[Path]:
        return [p for p in self.radice.rglob("*") if p.is_file()]

    @staticmethod
    def _png(contenuto: bytes | None = None, nome: str = "foto.png", tipo: str = "image/png"):
        return SimpleUploadedFile(nome, _immagine() if contenuto is None else contenuto, tipo)

    def test_la_propria_foto(self) -> None:
        r = self._chiama(ImmaginePropriaView, "put", file=self._png())
        self.assertEqual(200, r.status_code, r.content)
        primo = self._file()
        self.assertEqual(1, len(primo))

        r = self._chiama(ImmaginePropriaView, "get")
        self.assertEqual((200, "image/png"), (r.status_code, r["Content-Type"]))
        self.assertEqual("private, no-cache", r["Cache-Control"])
        r = self._chiama(ImmaginePropriaView, "get", etag=r["ETag"])
        self.assertEqual((304, b""), (r.status_code, r.content))

        # Lo STESSO file: una chiave nuova, e quello di prima sparisce.
        r = self._chiama(ImmaginePropriaView, "put", file=self._png())
        self.assertEqual(200, r.status_code, r.content)
        secondo = self._file()
        self.assertEqual(1, len(secondo))
        self.assertNotEqual(primo, secondo)

        for _ in range(2):  # toglierla due volte non e' un errore
            self.assertEqual(200, self._chiama(ImmaginePropriaView, "delete").status_code)
        self.assertEqual([], self._file())
        self.assertEqual(404, self._chiama(ImmaginePropriaView, "get").status_code)

    def test_il_verbo_rifiuta_e_il_file_non_resta(self) -> None:
        # Il livello c'e', ma il soggetto e' l'azienda di un altro (D-IS-7).
        self._concedi_anagrafiche(self.a)
        r = self._chiama(SoggettoImmagineView, "put", file=self._png(), soggetto_id=self.b["azienda"])
        self.assertEqual(403, r.status_code, r.content)
        self.assertIn(b"E_MODIFICA_RISERVATA_AMMINISTRATORE", r.content)
        self.assertEqual([], self._file())

    def test_i_file_che_non_si_caricano(self) -> None:
        svg = b"<svg xmlns='http://www.w3.org/2000/svg'/>"
        casi = {
            "svg": (self._png(svg, "logo.svg", "image/svg+xml"), b"E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO"),
            "gif che si dice png": (self._png(_immagine("GIF")), b"E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO"),
            "rovinato": (self._png(_immagine(lato=400)[:200]), b"E_ANAG_VALIDAZIONE"),
            "vuoto": (self._png(b""), b"E_ANAG_VALIDAZIONE"),
            "assente": (None, b"E_ANAG_VALIDAZIONE"),
            "pesante": (self._png(b"x" * (5 * 1024 * 1024 + 1)), b"E_ANAG_VALIDAZIONE"),
        }
        for nome, (file, codice) in casi.items():
            with self.subTest(nome):
                r = self._chiama(ImmaginePropriaView, "put", file=file)
                self.assertEqual(400, r.status_code, r.content)
                self.assertIn(codice, r.content)
        self.assertEqual([], self._file())

    def test_il_logo_senza_l_area(self) -> None:
        self._concedi_anagrafiche(self.b)
        r = self._chiama(SoggettoImmagineView, "put", file=self._png(), soggetto_id=self.b["azienda"])
        self.assertEqual(200, r.status_code, r.content)
        self._entra(self.b)
        r = self._chiama(EmittenteLogoView, "get", emittente_fiscale_id=self.b["emittente"])
        self.assertEqual(200, r.status_code)
        etag = r["ETag"]
        # Un altro operatore: 404 anche con l'`ETag` giusto.
        self._entra(self.a)
        r = self._chiama(EmittenteLogoView, "get", emittente_fiscale_id=self.b["emittente"], etag=etag)
        self.assertEqual(404, r.status_code)

    def test_la_rotta_dell_area(self) -> None:
        persona = self.b["persona"]
        for metodo in ("get", "put", "delete"):
            file = self._png() if metodo == "put" else None
            r = self._chiama(SoggettoImmagineView, metodo, file=file, soggetto_id=persona)
            self.assertEqual(403, r.status_code, metodo)
        self._concedi_anagrafiche(self.a)
        r = self._chiama(SoggettoImmagineView, "put", file=self._png(), soggetto_id=persona)
        self.assertEqual(200, r.status_code, r.content)
        self.assertEqual(200, self._chiama(SoggettoImmagineView, "get", soggetto_id=persona).status_code)

    def test_il_dettaglio_del_soggetto(self) -> None:
        def dettaglio(soggetto_id: str) -> dict:
            return SoggettiService().get_soggetto(soggetto_id, None, figli_bloccati=frozenset())

        propria = dettaglio(self.a["persona"])
        self.assertIsNone(propria["immagine_sha256"])
        self.assertTrue(propria["can_modifica_immagine"])
        self._chiama(ImmaginePropriaView, "put", file=self._png())
        self.assertRegex(dettaglio(self.a["persona"])["immagine_sha256"], r"^[0-9a-f]{64}$")
        altrui = dettaglio(self.b["azienda"])
        self.assertFalse(altrui["can_modifica_immagine"])
        self.assertEqual("E_PERMESSO_NEGATO", altrui["can_modifica_immagine_reason"])

    def test_le_opzioni_portano_l_impronta(self) -> None:
        repo = EmittenteAttivoRepository()
        self._concedi_anagrafiche(self.a)
        voce = repo.list_selezionabili(self.a["utente"], solo_id=self.a["emittente"])[0]
        self.assertIsNone(voce["immagine_sha256"])
        r = self._chiama(SoggettoImmagineView, "put", file=self._png(), soggetto_id=self.a["azienda"])
        self.assertEqual(200, r.status_code, r.content)
        voce = repo.list_selezionabili(self.a["utente"], solo_id=self.a["emittente"])[0]
        self.assertRegex(voce["immagine_sha256"], r"^[0-9a-f]{64}$")

    def test_troppi_pixel_non_e_un_formato_sbagliato(self) -> None:
        # Il limite di Pillow abbassato: un'apertura oltre il doppio solleva.
        with patch.object(Image, "MAX_IMAGE_PIXELS", 100):
            r = self._chiama(ImmaginePropriaView, "put", file=self._png())
        self.assertEqual(400, r.status_code, r.content)
        self.assertIn(b"troppi pixel", r.content)
        self.assertEqual([], self._file())

    def test_lo_storage_guasto_ferma_la_rimozione_prima_del_verbo(self) -> None:
        r = self._chiama(ImmaginePropriaView, "put", file=self._png())
        self.assertEqual(200, r.status_code, r.content)
        with (
            patch(f"{_SERVICE}.get_storage", side_effect=RuntimeError("non configurato")),
            patch(f"{_SERVICE}.SoggettiImmaginiRepository.togli", autospec=True) as togli,
            self.assertRaises(RuntimeError),
        ):
            SoggettiImmaginiService().togli(self.a["persona"])
        togli.assert_not_called()
