# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Gli schemi OpenAPI del soggetto pubblicano cio' che il service accetta:
#        la PATCH ometteva ragione sociale, natura e dati societari.
# ------------------------------------------------------------

from __future__ import annotations

from django.test import SimpleTestCase
from rest_framework import serializers

from apps.anagrafiche.api import _schema_soggetti as schema
from apps.anagrafiche.services import soggetti_service as svc


class SchemaSoggettiTests(SimpleTestCase):
    def test_la_patch_pubblica_il_suo_contratto(self):
        campi = schema.SOGGETTO_UPDATE_REQUEST.fields
        self.assertEqual(set(campi), set(svc.UPDATE_KEYS_SOGGETTO))
        self.assertFalse([k for k, f in campi.items() if f.required])

    # Chi completa la natura svuota il nome che non vale piu'.
    def test_i_nomi_ammettono_null_nella_patch(self):
        campi = schema.SOGGETTO_UPDATE_REQUEST.fields
        for chiave in ("ragione_sociale", "cognome", "nome"):
            with self.subTest(chiave):
                self.assertTrue(campi[chiave].allow_null)

    def test_i_dati_societari_pubblicano_la_sezione_intera(self):
        for corpo in (schema.SOGGETTO_CREATE_REQUEST, schema.SOGGETTO_UPDATE_REQUEST):
            with self.subTest(type(corpo).__name__):
                sezione = corpo.fields["dati_societari"]
                assert isinstance(sezione, serializers.Serializer)
                self.assertEqual(set(sezione.fields), set(svc.DATI_SOCIETARI_KEYS))

    # Il codice fiscale di societa' ed enti e' facoltativo.
    def test_la_creazione_chiede_solo_natura_e_contatto(self):
        campi = schema.SOGGETTO_CREATE_REQUEST.fields
        self.assertEqual(
            {k for k, f in campi.items() if f.required},
            {"tipo_soggetto_dettaglio_id", "contatto"},
        )
