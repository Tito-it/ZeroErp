# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test su DB reale dei token monouso di una VESTE (L-3 del
#        piano-be-fe-accessi-credenziale-e-vesti). Due vesti della stessa
#        porta (cliente e fornitore portale della stessa persona) condividono i
#        tipi di token: l'invito dell'una non deve spegnere quello dell'altra.
#        ⛔ Fino al 2026-09-25 `TokenRepository.create` invalidava per tipo e
#        credenziale, e la regola «per veste» del building block era vera solo
#        nei test con i mock. Qui i token si fabbricano sul DB vero, dentro una
#        transazione annullata, su due vesti VERE della stessa credenziale.
#        ⭐ Dal 2026-12-07 la veste del token sta nella colonna `identita_id`
#        (brief-db-accessi-area-clienti §5.15.16 punto 13), con la FK
#        composita verso la veste della credenziale: fino ad allora i test 1 e
#        2 usavano due `identita_id` finti nel meta, che la FK rifiuta.
#        `InvitoVeste.emetti` toglie anche il segno della revoca col verbo del
#        DB (R2-b, §4.1), che vuole un amministratore di contesto.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) TokenVesteDbTests.test_create_non_spegne_il_token_di_un_altra_veste
2) TokenVesteDbTests.test_invalida_la_veste_e_non_l_altra
3) TokenVesteDbTests.test_emissione_bb_spegne_solo_il_link_precedente_della_veste
3-bis) TokenVesteDbTests.test_la_veste_sta_in_colonna_non_nel_meta
3-ter) TokenVesteDbTests.test_attivazione_dal_verbo_accende_la_veste_e_mette_la_password
3-quater) TokenVesteDbTests.test_link_usato_non_attiva_di_nuovo
3-quinquies) TokenVesteDbTests.test_link_consumato_dopo_la_lettura_lascia_la_riga_di_sicurezza
4) ResetPasswordDbTests.test_vale_solo_l_ultimo_link
5) ResetPasswordDbTests.test_reset_chiesto_con_l_email_senza_maiuscole (L-4)
6) ResetPasswordDbTests.test_fuori_dalle_porte_senza_operatore_nessun_link — nessun token
"""

from __future__ import annotations

import unittest
import uuid
from unittest.mock import patch

from django.contrib.auth.hashers import make_password
from django.contrib.auth.models import User
from django.db import DatabaseError, connection
from django.test import override_settings
from rest_framework.test import APIClient

from apps.core.api.throttling import ConfermaTokenRateThrottle, PasswordResetRateThrottle
from apps.core.services.invito_veste import PORTA_PORTALE, InvitoVeste, attiva_veste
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

    def _crea(self, uid: int, identita_id: int) -> str:
        return self.tokens.create(
            tipo=PORTA_PORTALE.token_invito, auth_user_id=uid, scadenza_ore=1,
            identita_id=identita_id,
        )

    def _vale(self, token: str) -> bool:
        return self.tokens.validate(token, PORTA_PORTALE.token_invito) is not None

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

    # Scopo: Il token della seconda veste non spegne quello della prima.
    def test_create_non_spegne_il_token_di_un_altra_veste(self):
        uid = _credenziale().id
        _, veste_cliente, veste_fornitore = self._vesti_vere(uid)
        cliente = self._crea(uid, veste_cliente)
        fornitore = self._crea(uid, veste_fornitore)
        self.assertTrue(self._vale(cliente))
        self.assertTrue(self._vale(fornitore))

    # Scopo: L'invalidazione per veste spegne quella veste e non l'altra.
    def test_invalida_la_veste_e_non_l_altra(self):
        uid = _credenziale().id
        _, veste_cliente, veste_fornitore = self._vesti_vere(uid)
        cliente = self._crea(uid, veste_cliente)
        fornitore = self._crea(uid, veste_fornitore)
        n = self.tokens.invalidate_for_identita(PORTA_PORTALE.token_tipi, uid, veste_cliente)
        self.assertEqual(n, 1)
        self.assertFalse(self._vale(cliente))
        self.assertTrue(self._vale(fornitore))

    # Scopo: Il BB emette sulla veste: il link precedente di QUELLA veste si
    # spegne (uno vivo per veste), quello dell'altra veste resta.
    def test_emissione_bb_spegne_solo_il_link_precedente_della_veste(self):
        uid = _credenziale().id
        admin, veste_cliente, veste_fornitore = self._vesti_vere(uid)
        fornitore = self._crea(uid, veste_fornitore)
        invito = InvitoVeste()
        primo = invito.emetti(
            PORTA_PORTALE, auth_user_id=uid, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        secondo = invito.emetti(
            PORTA_PORTALE, auth_user_id=uid, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        self.assertFalse(self._vale(primo.token))
        self.assertTrue(self._vale(secondo.token))
        self.assertTrue(self._vale(fornitore))

    # Scopo: L'emissione scrive la veste nella colonna, e il meta non la porta
    # piu': il ponte del DB (`trg_token_monouso_a01_…`) non ha niente da
    # copiare, e si puo' ritirare. La lettura dell'attivazione la ritrova.
    def test_la_veste_sta_in_colonna_non_nel_meta(self):
        uid = _credenziale().id
        admin, veste_cliente, _ = self._vesti_vere(uid)
        emissione = InvitoVeste().emetti(
            PORTA_PORTALE, auth_user_id=uid, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        with connection.cursor() as cur:
            cur.execute(
                "SELECT identita_id, meta ? 'identita_id' FROM config.token_monouso "
                "WHERE auth_user_id = %s AND NOT utilizzato",
                [uid],
            )
            self.assertEqual(cur.fetchall(), [(veste_cliente, False)])
        self.assertEqual(
            self.tokens.validate_veste(emissione.token, PORTA_PORTALE.token_invito),
            (uid, veste_cliente),
        )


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
            cur.execute(
                "SELECT utilizzato, host(ip_utilizzo) FROM config.token_monouso "
                "WHERE auth_user_id = %s AND identita_id = %s",
                [utente.id, veste_cliente],
            )
            self.assertEqual(cur.fetchall(), [(True, "203.0.113.9")])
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

    # Scopo: La corsa: il link vale alla lettura e non piu' al verbo (consumato
    # nel mezzo). Il verbo rifiuta, il rollback lascia la password com'era, e
    # resta la riga di sicurezza col codice del DB letto dal campo dell'errore.
    # ⭐ Dal 2026-12-08: la riga era sparita quando il rifiuto e' passato al
    #    verbo, ed e' tornata.
    def test_link_consumato_dopo_la_lettura_lascia_la_riga_di_sicurezza(self):
        utente = _credenziale()
        admin, veste_cliente, _ = self._vesti_vere(utente.id)
        emissione = InvitoVeste().emetti(
            PORTA_PORTALE, auth_user_id=utente.id, identita_id=veste_cliente,
            ruolo_applicativo="CLIENTE", invitato_da_user_id=admin,
        )
        password_prima = utente.password
        leggi = TokenService.validate_veste

        def leggi_poi_consuma(svc, token, tipo):
            risolto = leggi(svc, token, tipo)
            if risolto is not None:
                with connection.cursor() as cur:
                    cur.execute(
                        "UPDATE config.token_monouso SET utilizzato = true, utilizzato_at = now() "
                        "WHERE auth_user_id = %s AND identita_id = %s",
                        [utente.id, veste_cliente],
                    )
            return risolto

        with (
            patch.object(TokenService, "validate_veste", leggi_poi_consuma),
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


# Il reset password si appoggiava all'invalidazione dentro `create`: ora la fa
# da se', e qui si prova che il link precedente smette di valere.
class ResetPasswordDbTests(_TransazioneAnnullata):

    def setUp(self) -> None:
        super().setUp()
        self.enterContext(override_settings(TRUSTED_PROXY_COUNT=0, REQUEST_LOG_ENABLED=False))
        self.enterContext(patch.object(PasswordResetRateThrottle, "allow_request", return_value=True))
        self.enterContext(patch.object(ConfermaTokenRateThrottle, "allow_request", return_value=True))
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

    def test_vale_solo_l_ultimo_link(self):
        utente = self._operatore()
        primo = self._chiedi(utente.username)
        secondo = self._chiedi(utente.username)
        svc = TokenService()
        self.assertIsNone(svc.validate(primo, "RESET_PASSWORD"))
        self.assertIsNotNone(svc.validate(secondo, "RESET_PASSWORD"))
        with connection.cursor() as cur:
            cur.execute(
                "SELECT count(*) FROM config.token_monouso "
                "WHERE auth_user_id = %s AND tipo = 'RESET_PASSWORD' AND NOT utilizzato",
                [utente.id],
            )
            self.assertEqual(cur.fetchone()[0], 1)

    # Scopo: L-4, D-9: il reset si chiede anche con l'email, senza badare alle
    # maiuscole (la regola del DB, `fn_get_auth_user_id_for_email`), e il link
    # e' della credenziale di quell'email.
    def test_reset_chiesto_con_l_email_senza_maiuscole(self):
        utente = self._operatore()
        token = self._chiedi(f"  {utente.email.upper()} ")
        self.assertEqual(self.email.send_email.call_args.kwargs["destinatario"], utente.email)
        trovato = TokenService().validate(token, "RESET_PASSWORD")
        self.assertIsNotNone(trovato)
        assert trovato is not None
        self.assertEqual(trovato[0], utente.id)

    # Scopo: ⛔ Nessuna porta, nessun link: una credenziale senza veste
    # OPERATORE che chiede il reset fuori dalle porte non riceve niente, e
    # sul DB non nasce nessun token. La risposta e' la stessa.
    def test_fuori_dalle_porte_senza_operatore_nessun_link(self):
        utente = _credenziale()
        r = APIClient().post(
            "/api/v1/auth/password-reset-request/", {"identificativo": utente.username}, format="json",
        )
        self.assertEqual(r.status_code, 200, r.content)
        self.email.send_email.assert_not_called()
        with connection.cursor() as cur:
            cur.execute(
                "SELECT count(*) FROM config.token_monouso "
                "WHERE auth_user_id = %s AND tipo = 'RESET_PASSWORD'",
                [utente.id],
            )
            self.assertEqual(cur.fetchone()[0], 0)
