# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test su DB reale dei token monouso di una VESTE (L-3 del
#        piano-be-fe-accessi-credenziale-e-vesti). Due vesti della stessa
#        porta (cliente e fornitore portale della stessa persona) condividono i
#        tipi di token: l'invito dell'una non deve spegnere quello dell'altra.
#        E il reset della password, dalla richiesta alla conferma.
#        Tutto sul DB vero, dentro una transazione annullata, su due vesti VERE
#        della stessa credenziale.
#        ⛔ Nessuna istruzione su `config.token_monouso`: l'app perde ogni
#        privilegio sulla tabella (Q-P26-1 (a), 2026-12-10,
#        brief-db-accessi-area-clienti §5.15.16 F). I token si scrivono e si
#        leggono dai verbi, come fa il backend; cio' che i verbi scrivono
#        nella riga (ip, meta, colonna della veste) lo prova il pgTAP
#        `config/test-token-verbi-v1`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) TokenVesteDbTests.test_emissione_bb_spegne_solo_il_link_precedente_della_veste
2) TokenVesteDbTests.test_il_link_dice_credenziale_veste_e_tipo — non da un'altra porta
3) TokenVesteDbTests.test_una_veste_accesa_non_si_invita (Q-P26-3)
3-ter) TokenVesteDbTests.test_attivazione_dal_verbo_accende_la_veste_e_mette_la_password
3-quater) TokenVesteDbTests.test_link_usato_non_attiva_di_nuovo
3-quinquies) TokenVesteDbTests.test_link_spento_dopo_la_lettura_lascia_la_riga_di_sicurezza
4) ResetPasswordDbTests.test_vale_solo_l_ultimo_link
5) ResetPasswordDbTests.test_reset_chiesto_con_l_email_senza_maiuscole (L-4)
6) ResetPasswordDbTests.test_fuori_dalle_porte_senza_operatore_nessun_link — nessun token
7) ResetPasswordDbTests.test_la_conferma_cambia_la_password_e_toglie_i_freni — e brucia il link
8) ResetPasswordDbTests.test_password_rifiutata_non_brucia_il_link
9) ResetPasswordDbTests.test_credenziale_spenta_il_link_non_vale (Q-P26-2)
10) ResetPasswordDbTests.test_la_mail_si_registra_dopo_la_risposta (B-6) — col servizio vero
"""

from __future__ import annotations

import unittest
import uuid
from unittest.mock import patch

from django.contrib.auth.hashers import make_password
from django.contrib.auth.models import User
from django.db import DatabaseError, connection, transaction
from django.test import override_settings
from rest_framework.test import APIClient

from apps.core.api.throttling import (
    ConfermaTokenRateThrottle,
    PasswordResetRateThrottle,
    VerificaTokenRateThrottle,
)
from apps.core.db.auth_repository import AuthRepository
from apps.core.db.token_repository import TokenRepository
from apps.core.services.db_error_fields import structured_db_error_code
from apps.core.services.email_service import CANALE_CONSOLE, EmailDispatchService
from apps.core.services.invito_veste import PORTA_OPERATORE, PORTA_PORTALE, InvitoVeste, attiva_veste
from apps.core.services.nome_tentato import digest_nome_tentato
from apps.core.services.service_errors import ServiceError
from apps.core.services.token_service import TokenService
from apps.core.tests.db_e2e import (
    apri_super_admin_costruito,
    apri_transazione_annullata,
    crea_veste_cliente,
    richiedi_db_provvisto,
)

# La password scelta all'attivazione: passa i validatori di Django.
_PASSWORD = "Zq8-Lontana-dal-nome"  # password di test, non un segreto  # gitleaks:allow

# Con la credenziale il DB non legge l'impronta, ma la pretende.
_IMPRONTA = digest_nome_tentato("impronta-non-letta-con-la-credenziale")


# Scopo: Credenziale fabbricata senza password vera (come quella di un invito).
def _credenziale() -> User:
    nome = f"test_token_{uuid.uuid4().hex[:12]}"
    return User.objects.create(
        username=nome, email=f"{nome}@example.invalid", password=make_password(None),
    )


class _TransazioneAnnullata(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)


class TokenVesteDbTests(_TransazioneAnnullata):
    tokens = TokenService()

    def _vale(self, token: str) -> bool:
        return self.tokens.invito_del_token(token, PORTA_PORTALE.token_tipi) is not None

    # Scopo: Due vesti VERE e spente della credenziale `uid` (cliente e
    #        fornitore portale) e il contesto di un SUPER_ADMIN costruito, per
    #        il test che passa dall'emissione del BB. Ritorna (admin, veste
    #        cliente, veste fornitore). ⚠️ I builder PRIMA del contesto.
    # ⭐ Dal 2026-12-04 la veste del cliente e' CLIENTE, per azienda: il BB
    #    `crea_veste_cliente` (la madre non e' eseguibile dall'app, e la tabella
    #    rifiuta una veste CLIENTE senza conto: `E_VESTE_AZIENDA_SENZA_CONTO`).
    #    Tutte e due spente.
    def _vesti_vere(self, uid: int) -> tuple[int, int, int]:
        with connection.cursor() as cur:
            veste = crea_veste_cliente(cur, uid, etichetta="token veste", attiva=False)
            cliente = veste.identita_id
            # ⭐ Dal 2026-12-04 (§5.14.6 punto 8) togliere la revoca a una veste
            #    CLIENTE vuole la porta principale della sua azienda
            #    (`E_AZIENDA_SENZA_PORTA`): `fn_pgtap_crea_mondo_cliente` non
            #    la apre. ⚠️ Fino alla verifica di quel giorno il test non
            #    l'apriva, ed era rosso.
            cur.execute("SELECT dbops.fn_pgtap_crea_porta(%s)", [veste.azienda])
            cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg(%s)", ["Token FO"])
            soggetto = cur.fetchone()[0]
            cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_ruolo(%s, 'FO')", [soggetto])
            ruolo_fornitore = cur.fetchone()[0]
            cur.execute(
                "SELECT dbops.fn_pgtap_crea_veste(%s, %s, 'FORNITORE_PORTALE', NULL, false)",
                [uid, ruolo_fornitore],
            )
            fornitore = cur.fetchone()[0]
            admin = apri_super_admin_costruito(cur, etichetta="token admin")
        return admin, cliente, fornitore

    # Scopo: Il BB emette sulla veste: il link precedente di QUELLA veste si
    # spegne (uno vivo per veste), quello dell'altra veste resta.
    def test_emissione_bb_spegne_solo_il_link_precedente_della_veste(self):
        uid = _credenziale().id
        admin, veste_cliente, veste_fornitore = self._vesti_vere(uid)
        invito = InvitoVeste()
        fornitore = invito.emetti(
            PORTA_PORTALE, auth_user_id=uid, identita_id=veste_fornitore,
            ruolo_applicativo="FORNITORE_PORTALE", invitato_da_user_id=admin,
        )
        primo = invito.emetti(
            PORTA_PORTALE, auth_user_id=uid, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        self.assertTrue(self._vale(primo.token))
        secondo = invito.emetti(
            PORTA_PORTALE, auth_user_id=uid, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        self.assertFalse(self._vale(primo.token))
        self.assertTrue(self._vale(secondo.token))
        self.assertTrue(self._vale(fornitore.token))

    # Scopo: La lettura dell'attivazione ritrova credenziale, veste e tipo del
    # link; dai tipi di un'altra porta il link non vale.
    def test_il_link_dice_credenziale_veste_e_tipo(self):
        uid = _credenziale().id
        admin, veste_cliente, _ = self._vesti_vere(uid)
        emissione = InvitoVeste().emetti(
            PORTA_PORTALE, auth_user_id=uid, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        self.assertEqual(
            self.tokens.invito_del_token(emissione.token, PORTA_PORTALE.token_tipi),
            (uid, veste_cliente, PORTA_PORTALE.token_invito),
        )
        self.assertIsNone(self.tokens.invito_del_token(emissione.token, PORTA_OPERATORE.token_tipi))

    # Scopo: Q-P26-3 — il verbo rifiuta la veste gia' accesa, anche se il
    # controllo del servizio non c'e' passato.
    def test_una_veste_accesa_non_si_invita(self):
        uid = _credenziale().id
        admin, veste_cliente, _ = self._vesti_vere(uid)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_imposta_veste(%s, '{\"attivo\": true}'::jsonb)", [veste_cliente],
            )
        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            InvitoVeste().emetti(
                PORTA_PORTALE, auth_user_id=uid, identita_id=veste_cliente,
                ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
            )
        self.assertEqual(structured_db_error_code(ctx.exception), "E_INVITO_PORTALE")

    # Scopo: Il giro intero dell'attivazione sul DB vero (§5.15.16 punto 12,
    # 2026-12-07): il verbo `fn_accetta_invito_veste` consuma il token e
    # accende la veste dell'invito, e nella stessa transazione la credenziale
    # prende la password. L'altra veste della credenziale resta spenta.
    def test_attivazione_dal_verbo_accende_la_veste_e_mette_la_password(self):
        utente = _credenziale()
        admin, veste_cliente, veste_fornitore = self._vesti_vere(utente.id)
        emissione = InvitoVeste().emetti(
            PORTA_PORTALE, auth_user_id=utente.id, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        self.assertFalse(emissione.is_cross)
        esito = attiva_veste(
            PORTA_PORTALE, token=emissione.token,
            new_password=_PASSWORD, new_password_confirm=_PASSWORD, ip="203.0.113.9",
        )
        self.assertEqual((esito.auth_user_id, esito.identita_id), (utente.id, veste_cliente))
        self.assertFalse(esito.is_cross)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT id, attivo FROM anagrafiche.identita_digitali WHERE id IN (%s, %s) ORDER BY id",
                [veste_cliente, veste_fornitore],
            )
            self.assertEqual(dict(cur.fetchall()), {veste_cliente: True, veste_fornitore: False})
        self.assertFalse(self._vale(emissione.token))
        utente.refresh_from_db()
        self.assertTrue(utente.check_password(_PASSWORD))

    # Scopo: Il link si usa una volta: il secondo giro si ferma alla lettura,
    # col codice della porta, e la password non cambia.
    def test_link_usato_non_attiva_di_nuovo(self):
        utente = _credenziale()
        admin, veste_cliente, _ = self._vesti_vere(utente.id)
        emissione = InvitoVeste().emetti(
            PORTA_PORTALE, auth_user_id=utente.id, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        attiva_veste(
            PORTA_PORTALE, token=emissione.token,
            new_password=_PASSWORD, new_password_confirm=_PASSWORD, ip=None,
        )
        with self.assertRaises(ServiceError) as ctx:
            attiva_veste(
                PORTA_PORTALE, token=emissione.token,
                new_password="Altra-Password-77", new_password_confirm="Altra-Password-77", ip=None,
            )
        self.assertEqual(ctx.exception.code, PORTA_PORTALE.codice_attivazione)
        utente.refresh_from_db()
        self.assertTrue(utente.check_password(_PASSWORD))

    # Scopo: La corsa: il link vale alla lettura e non piu' al verbo (spento
    # nel mezzo da un reinvio). Il verbo rifiuta, il rollback lascia la password com'era, e
    # resta la riga di sicurezza col codice del DB letto dal campo dell'errore.
    # ⭐ Dal 2026-12-08: la riga era sparita quando il rifiuto e' passato al
    #    verbo, ed e' tornata.
    def test_link_spento_dopo_la_lettura_lascia_la_riga_di_sicurezza(self):
        utente = _credenziale()
        admin, veste_cliente, _ = self._vesti_vere(utente.id)
        emissione = InvitoVeste().emetti(
            PORTA_PORTALE, auth_user_id=utente.id, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        password_prima = utente.password
        leggi = TokenService.invito_del_token

        def leggi_poi_reinvia(svc, token, tipi):
            risolto = leggi(svc, token, tipi)
            InvitoVeste().emetti(
                PORTA_PORTALE, auth_user_id=utente.id, identita_id=veste_cliente,
                ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
            )
            return risolto

        with (
            patch.object(TokenService, "invito_del_token", leggi_poi_reinvia),
            self.assertRaises(DatabaseError),
            self.assertLogs("security", "WARNING") as log,
        ):
            attiva_veste(
                PORTA_PORTALE, token=emissione.token,
                new_password=_PASSWORD, new_password_confirm=_PASSWORD, ip=None,
            )
        righe = [r for r in log.output if "security.attivazione_veste_fallita" in r]
        self.assertEqual(len(righe), 1, log.output)
        self.assertIn(f"user_id={utente.id} identita_id={veste_cliente}", righe[0])
        self.assertIn("motivo=E_TOKEN", righe[0])
        utente.refresh_from_db()
        self.assertEqual(utente.password, password_prima)


# Scopo: Il reset della password dagli endpoint veri, coi verbi del DB.
class ResetPasswordDbTests(_TransazioneAnnullata):

    def setUp(self) -> None:
        super().setUp()
        self.enterContext(override_settings(TRUSTED_PROXY_COUNT=0, REQUEST_LOG_ENABLED=False))
        self.enterContext(patch.object(PasswordResetRateThrottle, "allow_request", return_value=True))
        self.enterContext(patch.object(ConfermaTokenRateThrottle, "allow_request", return_value=True))
        self.enterContext(patch.object(VerificaTokenRateThrottle, "allow_request", return_value=True))
        self.email = self.enterContext(
            patch("apps.core.api.password_reset_views._email_service")
        )

    # Scopo: Una credenziale di OPERATORE costruita, con l'email: la richiesta
    #        arriva da `testserver`, che non e' una porta, e fuori dalle porte
    #        il link lo riceve solo l'operatore (§5.14.6 punto 4). Cosi' la
    #        sua veste la cerca la regola vera (`list_vesti_della_porta`), non
    #        un finto.
    def _operatore(self) -> User:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano(%s, false)",
                ["reset token"],
            )
            utente = User.objects.get(id=int(cur.fetchone()[0]))
        if not utente.email:
            utente.email = f"{utente.username}@example.invalid"
            utente.save(update_fields=["email"])
        return utente

    def _chiedi(self, identificativo: str) -> str:
        r = APIClient().post(
            "/api/v1/auth/password-reset-request/", {"identificativo": identificativo}, format="json",
        )
        self.assertEqual(r.status_code, 200, r.content)
        link = self.email.send_email.call_args.kwargs["variabili"]["link"]
        return link.rstrip("/").rsplit("/", 1)[1]

    # Scopo: La risposta di `password-reset-validate` sul link.
    def _valida(self, token: str) -> bool:
        r = APIClient().post(
            "/api/v1/auth/password-reset-validate/", {"token": token}, format="json",
        )
        self.assertEqual(r.status_code, 200, r.content)
        return r.json()["data"]["valid"]

    # Scopo: `password-reset-confirm`. ⚠️ Un rifiuto del DB interrompe la
    #        transazione del test (in esercizio ogni richiesta ha la sua): il
    #        savepoint la riporta a prima della chiamata.
    def _conferma(self, token: str, password: str):
        sid = transaction.savepoint_create()
        r = APIClient().post(
            "/api/v1/auth/password-reset-confirm/",
            {"token": token, "new_password": password, "new_password_confirm": password},
            format="json",
        )
        if r.status_code == 200:
            transaction.savepoint_commit(sid)
        else:
            transaction.savepoint_rollback(sid)
        return r

    # Scopo: La credenziale e' frenata dalla provenienza dei tentativi?
    def _frenato(self, uid: int) -> bool:
        try:
            with transaction.atomic():
                AuthRepository().check_blocco_login(
                    uid, nome_digest=_IMPRONTA, provenienza="198.51.100.1",
                )
        except DatabaseError as exc:
            self.assertEqual(structured_db_error_code(exc), "E_UTENTE_BLOCCATO")
            return True
        return False

    def test_vale_solo_l_ultimo_link(self):
        utente = self._operatore()
        primo = self._chiedi(utente.username)
        secondo = self._chiedi(utente.username)
        self.assertIs(self._valida(primo), False)
        self.assertIs(self._valida(secondo), True)

    # Scopo: B-6: dopo la risposta il contesto della richiesta non c'e' piu', e
    # la mail si registra e si chiude lo stesso. Il canale e' la console: non
    # parte niente.
    def test_la_mail_si_registra_dopo_la_risposta(self):
        utente = self._operatore()
        servizio = EmailDispatchService()
        self.email.send_email.side_effect = servizio.send_email
        with patch.object(EmailDispatchService, "canale_invio", return_value=CANALE_CONSOLE), patch.object(
            EmailDispatchService, "_send_console",
        ), patch.object(servizio._repo, "update_log_stato", wraps=servizio._repo.update_log_stato) as esito:
            self._chiedi(utente.username)
        self.assertEqual(esito.call_args.args[1], "SIMULATA")
        self.assertEqual(esito.call_args.kwargs["ambito"], "SISTEMA")

    # Scopo: L-4, D-9: il reset si chiede anche con l'email, senza badare alle
    # maiuscole (la regola del DB, `fn_get_auth_user_id_for_email`), e il link
    # e' della credenziale di quell'email.
    def test_reset_chiesto_con_l_email_senza_maiuscole(self):
        utente = self._operatore()
        token = self._chiedi(f"  {utente.email.upper()} ")
        self.assertEqual(self.email.send_email.call_args.kwargs["destinatario"], utente.email)
        self.assertEqual(TokenService().credenziale_del_reset(token), utente.id)

    # Scopo: ⛔ Nessuna porta, nessun link: una credenziale senza veste
    # OPERATORE che chiede il reset fuori dalle porte non riceve niente, e
    # sul DB non nasce nessun token. La risposta e' la stessa.
    def test_fuori_dalle_porte_senza_operatore_nessun_link(self):
        utente = _credenziale()
        with patch.object(TokenRepository, "emetti_reset_password", autospec=True) as emetti:
            r = APIClient().post(
                "/api/v1/auth/password-reset-request/", {"identificativo": utente.username}, format="json",
            )
        self.assertEqual(r.status_code, 200, r.content)
        self.email.send_email.assert_not_called()
        emetti.assert_not_called()

    # Scopo: La conferma: password nuova, cambio obbligatorio spento, freni di
    # ogni provenienza tolti (D-2), link bruciato.
    def test_la_conferma_cambia_la_password_e_toglie_i_freni(self):
        utente = self._operatore()
        repo = AuthRepository()
        repo.set_deve_cambiare_password(utente.id, True)
        with connection.cursor() as cur:
            cur.execute("SELECT max_tentativi FROM script.fn_login_parametri()")
            n = cur.fetchone()[0]
        for _ in range(n):
            repo.registra_tentativo_login(
                utente.id, nome_digest=_IMPRONTA, provenienza="198.51.100.1", successo=False,
            )
        self.assertTrue(self._frenato(utente.id))
        token = self._chiedi(utente.username)

        r = self._conferma(token, _PASSWORD)

        self.assertEqual(r.status_code, 200, r.content)
        utente.refresh_from_db()
        self.assertTrue(utente.check_password(_PASSWORD))
        self.assertFalse(repo.get_deve_cambiare_password(utente.id))
        self.assertFalse(self._frenato(utente.id))
        r = self._conferma(token, "Altra-Password-77")
        self.assertEqual((r.status_code, r.json()["error"]["code"]), (400, "E_TOKEN"), r.content)
        utente.refresh_from_db()
        self.assertTrue(utente.check_password(_PASSWORD))

    # Scopo: Una password che i validatori rifiutano non brucia il link.
    def test_password_rifiutata_non_brucia_il_link(self):
        token = self._chiedi(self._operatore().username)
        r = self._conferma(token, "123")
        self.assertEqual((r.status_code, r.json()["error"]["code"]), (400, "E_RESET_PASSWORD"), r.content)
        self.assertIs(self._valida(token), True)

    # Scopo: Q-P26-2 — spenta la credenziale, il link emesso prima non vale, e
    # uno nuovo non si emette. La risposta alla richiesta e' la stessa.
    def test_credenziale_spenta_il_link_non_vale(self):
        utente = self._operatore()
        token = self._chiedi(utente.username)
        User.objects.filter(id=utente.id).update(is_active=False)
        self.assertIs(self._valida(token), False)
        r = self._conferma(token, _PASSWORD)
        self.assertEqual((r.status_code, r.json()["error"]["code"]), (400, "E_TOKEN"), r.content)
        self.assertIsNone(TokenService().emetti_reset(utente.id, scadenza_ore=1))
