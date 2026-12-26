# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La sessione JWT sul DB vero (S-3 di
#        brief-be-fe-db-verifica-sicurezza-2026-12, D-VS-2): i rinnovi non ne
#        spostano la fine, un refresh gia' ruotato che torna indietro la
#        chiude, la revoca di una veste vede anche una sessione mai rinnovata,
#        rinnovo e revoca prendono lo stesso lucchetto, il cambio di emittente
#        ruota il refresh come il rinnovo.
# Note: transazione annullata, l'operatore si COSTRUISCE. La fila fra due
#       connessioni (9) usa invece una credenziale gia' a DB: una transazione
#       annullata non mostra la sua a un'altra connessione. Ne tiene solo la
#       riga, e non scrive niente.
# ------------------------------------------------------------
"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_il_rinnovo_non_sposta_la_fine
2. test_il_riuso_oltre_la_tolleranza_chiude_la_sessione
2b. test_l_audit_che_fallisce_non_annulla_la_chiusura
3. test_due_schede_insieme_non_la_chiudono
4. test_la_revoca_della_veste_chiude_una_sessione_mai_rinnovata
5. test_rinnovo_e_revoca_prendono_la_riga_della_credenziale
6. test_il_cambio_di_emittente_ruota_il_refresh (B-4)
7. test_il_blocco_dell_amministratore_ferma_il_rinnovo (B-29)
8. test_l_apertura_rilegge_blocco_e_password_sotto_il_lucchetto (B-29)
9. ApreInFilaDbTests.test_l_apertura_aspetta_chi_blocca_e_ne_vede_l_esito (B-29):
   due connessioni reali
"""

from __future__ import annotations

import threading
import unittest
from datetime import timedelta
from unittest.mock import patch

from django.contrib.auth.models import User
from django.db import connection
from django.test import override_settings
from django.test.utils import CaptureQueriesContext
from django.utils import timezone
from rest_framework.test import APIClient
from rest_framework_simplejwt.token_blacklist.models import BlacklistedToken
from rest_framework_simplejwt.state import token_backend

from apps.core.api.auth_views import apri_sessione
from apps.core.api.multi_veste_token_serializer import emetti_refresh_veste
from apps.core.db.session_audit_repository import SessionAuditRepository
from apps.core.api.refresh_cookie import ANTI_CSRF_HEADER, ANTI_CSRF_VALORE, REFRESH_COOKIE_NAME
from apps.core.services.revoca_token import (
    TOLLERANZA_RIUSO_REFRESH,
    blocca_token_sessioni,
    lucchetto_sessioni,
    sessione_aperta,
)
from apps.core.services.service_errors import ServiceError
from apps.core.services.sfida_secondo_fattore import impronta_password
from apps.core.tests.db_e2e import (
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)

_URL = "/api/v1/admin/token/refresh/"


class SessioneFineERiusoDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: Una sessione d'operatore iniziata un'ora fa, col refresh del login.
    def setUp(self) -> None:
        apri_transazione_annullata(self)
        impostazioni = override_settings(TRUSTED_PROXY_COUNT=0, REQUEST_LOG_ENABLED=False)
        impostazioni.enable()
        self.addCleanup(impostazioni.disable)
        with connection.cursor() as cur:
            self.uid = apri_super_admin_costruito(cur, etichetta="sessione fine")
            cur.execute(
                "SELECT id FROM anagrafiche.identita_digitali"
                " WHERE auth_user_id = %s AND ruolo_applicativo = 'OPERATORE'",
                [self.uid],
            )
            self.veste = cur.fetchone()[0]
        self.fine = (timezone.now() + timedelta(hours=11)).replace(microsecond=0)
        self.refresh = emetti_refresh_veste(
            User.objects.get(pk=self.uid),
            {"id": self.veste, "ruolo_applicativo": "OPERATORE"},
            fine=self.fine,
        )
        self.sid = str(self.refresh["sid"])

    def _rinnova(self, refresh: str):
        client = APIClient(headers={ANTI_CSRF_HEADER: ANTI_CSRF_VALORE})
        client.cookies[REFRESH_COOKIE_NAME] = refresh
        return client.post(_URL, {}, format="json", REMOTE_ADDR="198.51.100.77")

    def _rinnovato(self, refresh: str) -> str:
        r = self._rinnova(refresh)
        self.assertEqual(r.status_code, 200, r.content)
        return r.cookies[REFRESH_COOKIE_NAME].value

    def test_il_rinnovo_non_sposta_la_fine(self) -> None:
        primo = self._rinnovato(str(self.refresh))
        secondo = self._rinnovato(primo)
        self.assertNotEqual(primo, secondo)
        for token in (primo, secondo):
            self.assertEqual(token_backend.decode(token, verify=False)["exp"], self.refresh["exp"])
        with lucchetto_sessioni(self.uid):
            self.assertEqual(sessione_aperta(self.uid, self.sid), self.fine)

    def test_il_riuso_oltre_la_tolleranza_chiude_la_sessione(self) -> None:
        successore = self._rinnovato(str(self.refresh))
        BlacklistedToken.objects.filter(token__jti=self.refresh["jti"]).update(
            blacklisted_at=timezone.now() - TOLLERANZA_RIUSO_REFRESH - timedelta(seconds=5),
        )
        self.assertEqual(self._rinnova(str(self.refresh)).status_code, 401)
        # Anche il successore, chiunque lo abbia: la sessione e' finita.
        self.assertEqual(self._rinnova(successore).status_code, 401)
        self.assertIsNone(sessione_aperta(self.uid, self.sid))

    # La riga di audit e' best-effort, la chiusura no: un INSERT di audit che
    # fallisce dentro il lucchetto non deve portarsi via la blacklist appena
    # scritta (senza il savepoint di `_log_event` la transazione resta guasta).
    def test_l_audit_che_fallisce_non_annulla_la_chiusura(self) -> None:
        successore = self._rinnovato(str(self.refresh))
        BlacklistedToken.objects.filter(token__jti=self.refresh["jti"]).update(
            blacklisted_at=timezone.now() - TOLLERANZA_RIUSO_REFRESH - timedelta(seconds=5),
        )

        def _guasto(_repo, **_kwargs) -> None:
            with connection.cursor() as cur:
                cur.execute("SELECT 1/0")

        with patch.object(SessionAuditRepository, "log_session_event", _guasto):
            self.assertEqual(self._rinnova(str(self.refresh)).status_code, 401)
        self.assertIsNone(sessione_aperta(self.uid, self.sid))
        self.assertEqual(self._rinnova(successore).status_code, 401)

    def test_due_schede_insieme_non_la_chiudono(self) -> None:
        successore = self._rinnovato(str(self.refresh))
        self.assertEqual(self._rinnova(str(self.refresh)).status_code, 401)
        self._rinnovato(successore)

    def test_la_revoca_della_veste_chiude_una_sessione_mai_rinnovata(self) -> None:
        self.assertEqual(blocca_token_sessioni(self.uid, identita_id=self.veste), 1)
        self.assertEqual(self._rinnova(str(self.refresh)).status_code, 401)

    def test_rinnovo_e_revoca_prendono_la_riga_della_credenziale(self) -> None:
        for nome, gesto in (
            ("rinnovo", lambda: self._rinnovato(str(self.refresh))),
            ("revoca", lambda: blocca_token_sessioni(self.uid)),
        ):
            with self.subTest(nome), CaptureQueriesContext(connection) as query:
                gesto()
                lucchetti = [q["sql"] for q in query.captured_queries if "FOR NO KEY UPDATE" in q["sql"]]
                self.assertTrue(lucchetti and all('"auth_user"' in sql for sql in lucchetti), lucchetti)

    # Il cambio di emittente riscrive un claim: il refresh di prima smette di
    # valere, il nuovo e' registrato (la revoca lo vede) e la fine non si sposta.
    def test_il_cambio_di_emittente_ruota_il_refresh(self) -> None:
        client = APIClient(headers={
            "Authorization": f"Bearer {self.refresh.access_token}",
            "Idempotency-Key": "prova-cambio-emittente",
        })
        client.cookies[REFRESH_COOKIE_NAME] = str(self.refresh)
        # L'operatore costruito non ha il secondo fattore: il suo cancello non
        # e' cio' che si prova qui.
        with patch("apps.core.api.cancello_obblighi.obblighi_in_vigore", return_value=()):
            r = client.post(
                "/api/v1/core/me/emittente-attivo/", {"emittente_fiscale_id": None},
                format="json", REMOTE_ADDR="198.51.100.77",
            )
        self.assertEqual(r.status_code, 200, r.content)
        nuovo = r.cookies[REFRESH_COOKIE_NAME].value
        claims = token_backend.decode(nuovo, verify=False)
        self.assertNotEqual(claims["jti"], self.refresh["jti"])
        self.assertEqual(claims["exp"], self.refresh["exp"])
        self.assertEqual(claims["sid"], self.sid)
        self.assertEqual(self._rinnova(str(self.refresh)).status_code, 401)
        self.assertEqual(blocca_token_sessioni(self.uid, lambda s: s == self.sid), 2)
        self.assertEqual(self._rinnova(nuovo).status_code, 401)

    # Scopo: Il blocco com'e' nel DB, senza la revoca che lo accompagna: e' la
    #        sessione aperta mentre il blocco arrivava. Il verbo vuole un altro
    #        amministratore (nessuno blocca se' stesso).
    def _blocca_credenziale(self) -> None:
        with connection.cursor() as cur:
            apri_super_admin_costruito(cur, etichetta="chi blocca")
            cur.execute("SELECT script.fn_blocca_credenziale(%s, %s)", [self.uid, "prova del test"])

    def test_il_blocco_dell_amministratore_ferma_il_rinnovo(self) -> None:
        self._blocca_credenziale()
        self.assertEqual(self._rinnova(str(self.refresh)).status_code, 401)
        self.assertIsNone(sessione_aperta(self.uid, self.sid))

    def _apri(self, impronta: str) -> None:
        apri_sessione(
            user=User.objects.get(pk=self.uid),
            identita={"id": self.veste, "ruolo_applicativo": "OPERATORE"},
            digest=b"x" * 32, provenienza="198.51.100.77", impronta=impronta,
            django_request=None,
        )

    def test_l_apertura_rilegge_blocco_e_password_sotto_il_lucchetto(self) -> None:
        user = User.objects.get(pk=self.uid)
        verificata = impronta_password(user)
        with patch("apps.core.api.auth_views.chiudi_accesso_riuscito", return_value=False):
            with CaptureQueriesContext(connection) as query:
                self._apri(verificata)
            sql = [q["sql"] for q in query.captured_queries]
            lucchetto = next(i for i, q in enumerate(sql) if "FOR NO KEY UPDATE" in q)
            blocco = next(i for i, q in enumerate(sql) if "fn_credenziale_bloccata" in q)
            self.assertLess(lucchetto, blocco)

            user.set_password("Un-Altra-Password-2026!")
            user.save(update_fields=["password"])
            with self.assertRaises(ServiceError) as cm:
                self._apri(verificata)
            self.assertEqual(cm.exception.code, "E_TOTP_SFIDA_NON_VALIDA")

            self._blocca_credenziale()
            with self.assertRaises(ServiceError) as cm:
                self._apri(impronta_password(user))
            self.assertEqual(cm.exception.code, "E_CREDENZIALE_BLOCCATA")


class ApreInFilaDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: Chi blocca tiene la riga della credenziale; un login della stessa
    #        credenziale, su un'altra connessione, aspetta, e quando passa legge
    #        l'esito del blocco. Il blocco e' finto (una scrittura non confermata
    #        l'altra connessione non la vedrebbe), la fila e' vera.
    def test_l_apertura_aspetta_chi_blocca_e_ne_vede_l_esito(self) -> None:
        user = User.objects.order_by("pk").first()
        if user is None:
            self.skipTest("nessuna credenziale confermata sul database")
        bloccata = False
        partito, esito = threading.Event(), []

        def _login() -> None:
            try:
                partito.set()
                apri_sessione(
                    user=user, identita={"id": 0, "ruolo_applicativo": "OPERATORE"},
                    digest=b"x" * 32, provenienza="198.51.100.77", impronta="",
                    django_request=None,
                )
            except Exception as exc:  # l'esito lo giudica il test
                esito.append(exc)
            finally:
                connection.close()

        filo = threading.Thread(target=_login, daemon=True)
        with patch(
            "apps.core.services.revoca_token.credenziale_bloccata", side_effect=lambda _u: bloccata,
        ):
            with lucchetto_sessioni(user.pk):
                filo.start()
                self.assertTrue(partito.wait(5))
                filo.join(1)
                self.assertTrue(filo.is_alive(), f"non ha aspettato: {esito}")
                bloccata = True
            filo.join(10)
        self.assertFalse(filo.is_alive())
        self.assertEqual([getattr(e, "code", e) for e in esito], ["E_CREDENZIALE_BLOCCATA"])
