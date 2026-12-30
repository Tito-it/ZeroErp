# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le immagini e i testi di un articolo, dalle ROTTE vere al DATABASE VERO
#        (brief-negozio-area-clienti §13.4 richiesta 6). Storage vero su una
#        cartella temporanea.
# Note: ⛔ Chi puo' e che cosa e' ammesso lo prova il pgTAP dei verbi: qui si
#       prova che il backend li chiama, li traduce, e tiene i file in pari con
#       le righe. Transazione ANNULLATA; `on_commit` si esegue subito.
#       Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) le immagini: carica, miniatura e 304, ordine e principale, toglie, coi file in pari
2) i rifiuti sul file: formato, vuoto, corpo dell'ordine; niente nello storage
3) elenco incompleto 409, senza livello 403 sulla scrittura e non sulla lettura, e nessun file in piu'
4) l'immagine e il testo di un altro articolo sono «non trovati», l'articolo assente pure
5) i testi: aggiunge, corregge un campo solo, spegne, toglie; testo vuoto o troppo lungo 400
"""
from __future__ import annotations

import json
import tempfile
import unittest
from io import BytesIO
from pathlib import Path
from typing import Any
from unittest.mock import patch
from uuid import uuid4

from django.core.files.uploadedfile import SimpleUploadedFile
from django.db import connection, transaction
from PIL import Image
from rest_framework.test import APIRequestFactory, force_authenticate

from apps.catalogo.api.views_articoli_contenuti import (
    ApiArticoloImmagine,
    ApiArticoloImmagineMiniatura,
    ApiArticoloImmagini,
    ApiArticoloImmaginiOrdine,
    ApiArticoloTesti,
    ApiArticoloTesto,
)
from apps.core.api.error_responses import exception_to_error_response
from apps.core.services.storage.filesystem import build_filesystem_storage
from apps.core.services.utente_per_id import utente_per_id
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)

_SERVICE = "apps.catalogo.services.articoli_contenuti_service"


def _file(colore: str = "red", formato: str = "PNG") -> SimpleUploadedFile:
    uscita = BytesIO()
    Image.new("RGB", (40, 40), colore).save(uscita, format=formato)
    return SimpleUploadedFile("foto.png", uscita.getvalue(), "image/png")


class ArticoliContenutiDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("catalogo.fn_togli_immagine_articolo(bigint)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        cartella = tempfile.TemporaryDirectory()
        self.addCleanup(cartella.cleanup)
        self.radice = Path(cartella.name)
        storage = build_filesystem_storage(root=self.radice, prefix="documenti")
        for bersaglio in (
            patch(f"{_SERVICE}.get_storage", return_value=storage),
            patch(f"{_SERVICE}.transaction.on_commit", side_effect=lambda fn: fn()),
            # La chiave la legge il middleware, che qui non c'e'.
            patch("apps.core.api.base_views.get_idempotency_key", return_value="test"),
        ):
            bersaglio.start()
            self.addCleanup(bersaglio.stop)
        with connection.cursor() as cur:
            # Due articoli, creati prima di entrare come operatore.
            sfx = uuid4().hex[:8]
            self.articolo, self.altro = (self._articolo(cur, f"IMG{n}-{sfx}") for n in (1, 2))
            cur.execute(
                "SELECT auth_user_id, identita_id FROM dbops.fn_pgtap_crea_emittente_operatore()"
            )
            self.utente_id, self.identita = cur.fetchone()
            apri_contesto_su(cur, self.utente_id)
        self._entra("TUTTO")

    @staticmethod
    def _articolo(cur, codice: str) -> str:
        cur.execute("SELECT dbops.fn_pgtap_crea_articolo(%s)::text", [codice])
        return cur.fetchone()[0]

    # La sessione dell'operatore, col suo livello sull'area catalogo.
    def _entra(self, livello: str) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'catalogo', %s::config.livello_accesso)",
                [self.utente_id, livello],
            )
            for guc, valore in (
                ("app.ruolo_applicativo", "OPERATORE"),
                ("app.current_user_id", self.utente_id),
                ("app.current_identita_id", self.identita),
                ("app.current_emittente_id", ""),
            ):
                cur.execute("SELECT set_config(%s, %s, true)", [guc, str(valore)])
        self.utente = utente_per_id(self.utente_id)

    # Una chiamata alla view, in un SAVEPOINT: un rifiuto del DB non deve
    # rovinare la transazione del test.
    def _chiama(self, view, metodo: str, dati: Any = None, *, etag: str | None = None, **kwargs):
        intestazioni = {"HTTP_IF_NONE_MATCH": etag} if etag else {}
        fabbrica = getattr(APIRequestFactory(), metodo)
        if view is ApiArticoloImmagini and metodo == "post":
            richiesta = fabbrica("/x/", dati or {}, format="multipart", **intestazioni)
        elif metodo in ("post", "put", "patch"):
            richiesta = fabbrica("/x/", dati, format="json", **intestazioni)
        else:
            richiesta = fabbrica("/x/", **intestazioni)
        force_authenticate(richiesta, user=self.utente)
        kwargs.setdefault("articolo_id", self.articolo)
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

    def _righe(self, risposta, stato: int = 200) -> list[dict[str, Any]]:
        self.assertEqual(stato, risposta.status_code, risposta.content)
        dati = json.loads(risposta.content)["data"]
        self.assertEqual(dati["count"], len(dati["results"]))
        return dati["results"]

    def _rifiuto(self, risposta, stato: int, codice: str) -> None:
        self.assertEqual(stato, risposta.status_code, risposta.content)
        self.assertEqual(codice, json.loads(risposta.content)["error"]["code"])

    def _carica(self, colore: str = "red", **kwargs) -> list[dict[str, Any]]:
        return self._righe(
            self._chiama(ApiArticoloImmagini, "post", {"file": _file(colore)}, **kwargs), 201,
        )

    def _nello_storage(self) -> int:
        return sum(1 for p in self.radice.rglob("*") if p.is_file())

    def test_le_immagini(self) -> None:
        self.assertEqual([], self._righe(self._chiama(ApiArticoloImmagini, "get")))
        self._carica("red")
        righe = self._carica("blue")
        prima, seconda = (r["id"] for r in righe)
        self.assertEqual([True, False], [r["principale"] for r in righe])
        self.assertNotIn("storage_key", righe[0])
        self.assertEqual(2, self._nello_storage())

        r = self._chiama(ApiArticoloImmagineMiniatura, "get", immagine_id=prima)
        self.assertEqual((200, "image/png"), (r.status_code, r["Content-Type"]))
        r = self._chiama(ApiArticoloImmagineMiniatura, "get", immagine_id=prima, etag=r["ETag"])
        self.assertEqual((304, b""), (r.status_code, r.content))

        righe = self._righe(self._chiama(
            ApiArticoloImmaginiOrdine, "put",
            {"immagine_ids": [seconda, prima], "principale_id": prima},
        ))
        self.assertEqual([(seconda, False), (prima, True)], [(r["id"], r["principale"]) for r in righe])

        # Tolta la principale, il DB ne sceglie un'altra; il file sparisce.
        righe = self._righe(self._chiama(ApiArticoloImmagine, "delete", immagine_id=prima))
        self.assertEqual([(seconda, True)], [(r["id"], r["principale"]) for r in righe])
        self.assertEqual(1, self._nello_storage())

    def test_i_rifiuti_del_file(self) -> None:
        self._rifiuto(
            self._chiama(ApiArticoloImmagini, "post", {"file": _file(formato="GIF")}),
            400, "E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO",
        )
        self._rifiuto(self._chiama(ApiArticoloImmagini, "post"), 400, "E_VALIDATION_INPUT")
        self.assertEqual(0, self._nello_storage())
        for corpo in ({}, {"immagine_ids": "x"}, {"immagine_ids": [1], "altro": 1}):
            with self.subTest(corpo):
                self._rifiuto(
                    self._chiama(ApiArticoloImmaginiOrdine, "put", corpo), 400, "E_VALIDATION_INPUT",
                )

    def test_elenco_incompleto_e_sola_lettura(self) -> None:
        self._carica()
        righe = self._carica("blue")
        self._rifiuto(
            self._chiama(ApiArticoloImmaginiOrdine, "put", {"immagine_ids": [righe[0]["id"]]}),
            409, "E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO",
        )
        self._entra("LETTURA")
        r = self._chiama(ApiArticoloImmagini, "post", {"file": _file()})
        self.assertEqual(403, r.status_code)
        self.assertEqual(2, self._nello_storage())
        self.assertEqual(2, len(self._righe(self._chiama(ApiArticoloImmagini, "get"))))

    def test_di_un_altro_articolo(self) -> None:
        immagine = self._carica(articolo_id=self.altro)[0]["id"]
        testo = self._righe(self._chiama(
            ApiArticoloTesti, "post", {"descrizione": "Altrui"}, articolo_id=self.altro), 201)[0]["id"]
        casi: tuple[tuple[Any, str, Any, dict[str, int], str], ...] = (
            (ApiArticoloImmagineMiniatura, "get", None, {"immagine_id": immagine}, "E_ARTICOLO_IMMAGINE_NON_TROVATA"),
            (ApiArticoloImmagine, "delete", None, {"immagine_id": immagine}, "E_ARTICOLO_IMMAGINE_NON_TROVATA"),
            (ApiArticoloTesto, "patch", {"attivo": False}, {"testo_id": testo}, "E_ARTICOLO_TESTO_NON_TROVATO"),
            (ApiArticoloTesto, "delete", None, {"testo_id": testo}, "E_ARTICOLO_TESTO_NON_TROVATO"),
        )
        for view, metodo, dati, chiave, codice in casi:
            with self.subTest(f"{view.__name__} {metodo}"):
                self._rifiuto(self._chiama(view, metodo, dati, **chiave), 404, codice)
        assente = str(uuid4())
        assenti: tuple[tuple[Any, str, Any], ...] = (
            (ApiArticoloImmagini, "get", None),
            (ApiArticoloImmagini, "post", {"file": _file()}),
            (ApiArticoloTesti, "get", None),
            (ApiArticoloTesti, "post", {"descrizione": "x"}),
        )
        for view, metodo, dati in assenti:
            with self.subTest(f"assente: {view.__name__} {metodo}"):
                self._rifiuto(
                    self._chiama(view, metodo, dati, articolo_id=assente), 404, "E_ARTICOLO_NOT_FOUND",
                )
        self.assertEqual(1, self._nello_storage())

    def test_i_testi(self) -> None:
        self._righe(self._chiama(ApiArticoloTesti, "post", {"descrizione": "Primo"}), 201)
        righe = self._righe(self._chiama(ApiArticoloTesti, "post", {"descrizione": "Secondo"}), 201)
        self.assertEqual(["Primo", "Secondo"], [r["descrizione"] for r in righe])
        primo = righe[0]
        righe = self._righe(self._chiama(
            ApiArticoloTesto, "patch", {"attivo": False}, testo_id=primo["id"]))
        self.assertEqual({**primo, "attivo": False}, next(r for r in righe if r["id"] == primo["id"]))
        righe = self._righe(self._chiama(
            ApiArticoloTesto, "patch", {"descrizione": "Corretto"}, testo_id=primo["id"]))
        self.assertEqual(
            {**primo, "attivo": False, "descrizione": "Corretto"},
            next(r for r in righe if r["id"] == primo["id"]),
        )
        for corpo in ({}, {"descrizione": " "}, {"descrizione": "x" * 2001}, {"altro": 1}):
            with self.subTest(str(corpo)[:40]):
                self._rifiuto(
                    self._chiama(ApiArticoloTesto, "patch", corpo, testo_id=primo["id"]),
                    400, "E_VALIDATION_INPUT",
                )
        righe = self._righe(self._chiama(ApiArticoloTesto, "delete", testo_id=primo["id"]))
        self.assertEqual(["Secondo"], [r["descrizione"] for r in righe])
