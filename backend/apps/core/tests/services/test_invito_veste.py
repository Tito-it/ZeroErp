# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari del building block `invito_veste` (L-3): le porte,
#        l'emissione e la spedizione dell'invito, l'attivazione e le due view
#        generiche. ⭐ Sostituiscono le tre copie dei test di attivazione
#        (portale, shop, operatore): il comportamento si prova UNA volta qui,
#        e per ogni porta resta solo il test del cablaggio (quale porta usa
#        la view), nei test dell'app della veste. Mock di repository, token
#        ed email: compatibile CI.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  PorteTests.test_ogni_veste_invitabile_ha_la_sua_porta
2)  PorteTests.test_veste_senza_porta_esplode
3)  PorteTests.test_maschera_email
3b) PorteTests.test_nome_visualizzato_* — ragione sociale, poi nome e cognome, poi username
4)  EmettiTests.test_senza_password_vera_token_invito
5)  EmettiTests.test_con_password_vera_token_cross
6)  EmettiTests.test_il_rifiuto_del_verbo_sale — nessuna emissione
7)  EmettiTests.test_veste_fuori_dalla_porta_esplode
7c) EmettiTests.test_la_porta_shop_non_emette (Q-RT-1)
7a) InvitaTests.test_veste_e_token_insieme_poi_la_spedizione (Q-BE-B6-1)
7b) InvitaTests.test_senza_veste_niente
8)  SpedisciTests.test_email_partita_segna_l_invito
8a) SpedisciTests.test_email_non_partita_non_segna_l_invito (F-3)
8c) SpedisciTests.test_email_con_eccezione_non_solleva_e_non_segna_l_invito
8b) SpedisciTests.test_il_flusso_sceglie_il_template_della_porta
8f) SpedisciTests.test_la_porta_shop_non_spedisce (Q-RT-1) — niente mail
8d) SpedisciTests.test_con_azienda_il_link_parte_dalla_porta_principale
8g) SpedisciTests.test_nome_azienda_nelle_email_ripieghi (Q-A-EMAIL-1)
8h) SpedisciTests.test_nome_azienda_non_letto_e_una_mail_non_partita
8e) SpedisciTests.test_azienda_senza_porta_l_invito_non_parte — sale col suo codice, niente mail
9)  AttivaTests.test_con_password_il_verbo_poi_la_password
10) AttivaTests.test_rifiuto_del_verbo_niente_password — e la riga di sicurezza
10b) AttivaTests.test_credenziale_diversa_dal_verbo_niente_password — e la riga di sicurezza
11) AttivaTests.test_con_password_senza_password_solleva_senza_consumare
12) AttivaTests.test_conferma_diversa_solleva_senza_consumare
13) AttivaTests.test_policy_password_rifiutata_non_brucia_il_token
14) AttivaTests.test_cross_non_tocca_la_password_anche_se_passata
15) AttivaTests.test_token_invito_ma_password_vera_diventa_un_clic
16) AttivaTests.test_token_mancante_solleva
17) AttivaTests.test_token_non_valido_solleva
18) (ritirato il 2026-12-10: un token senza veste non si legge, caso 17 e pgTAP `config/test-token-verbi-v1`)
19) ViewTests.test_validate_dice_se_chiedere_la_password
20) ViewTests.test_validate_token_non_valido
21) ChiudiVesteSpentaTests.test_sessioni_della_veste_e_cache_a_commit
22) ChiudiVesteSpentaTests.test_chiusura_fallita_propaga_e_non_tocca_la_cache
"""

from __future__ import annotations

import json
from unittest import TestCase
from unittest.mock import MagicMock, patch

from rest_framework.test import APIRequestFactory

from django.core.exceptions import ValidationError as DjangoValidationError
from django.db import DatabaseError
from django.test import override_settings

from apps.core.services.invito_veste import (
    PORTA_OPERATORE,
    PORTA_PORTALE,
    PORTA_SHOP,
    InvitoSpedito,
    InvitoVeste,
    VesteDaInvitare,
    attiva_veste,
    maschera_email,
    nome_azienda_nelle_email,
    nome_visualizzato,
    porta_della_veste,
)
from apps.core.services.service_errors import ServiceError

_BB = "apps.core.services.invito_veste"


class PorteTests(TestCase):

    # Scopo: Ogni veste che si invita ha una porta, e quella giusta.
    def test_ogni_veste_invitabile_ha_la_sua_porta(self):
        self.assertIs(porta_della_veste("OPERATORE"), PORTA_OPERATORE)
        # CLIENTE sta anche nella porta shop (i token gia' emessi), ma la
        # porta che invita e' il portale.
        self.assertIs(porta_della_veste("CLIENTE"), PORTA_PORTALE)
        self.assertIs(porta_della_veste("FORNITORE_PORTALE"), PORTA_PORTALE)

    # Scopo: I tipi ritirati non hanno porta (dal 2026-12-04).
    def test_tipi_ritirati_senza_porta(self):
        for ruolo in ("CLIENTE_PORTALE", "SHOP_CUSTOMER"):
            with self.subTest(ruolo=ruolo), self.assertRaises(ValueError):
                porta_della_veste(ruolo)

    # Scopo: La porta shop attiva ancora i token gia' emessi: la veste e' CLIENTE.
    def test_porta_shop_attiva_vesti_cliente(self):
        self.assertEqual(PORTA_SHOP.ruoli, ("CLIENTE",))

    # Scopo: Una veste senza porta e' un errore del chiamante: esplode.
    def test_veste_senza_porta_esplode(self):
        with self.assertRaises(ValueError):
            porta_della_veste("API_CLIENT")

    def test_maschera_email(self):
        self.assertEqual(maschera_email("mario@x.it"), "m***@x.it")
        self.assertEqual(maschera_email("a@x.it"), "*@x.it")
        self.assertEqual(maschera_email(""), "***")

    # Scopo: Il nome delle email: la ragione sociale del soggetto prima di
    #        tutto (decisione di Tid, 2026-10-02), poi i ripieghi.
    def test_nome_visualizzato_ragione_sociale_prima(self):
        repo = MagicMock()
        nomi = {"first_name": "Soggetto1773959838", "last_name": "SmokeTest", "username": "smoke"}
        repo.get_nomi_credenziale.return_value = {**nomi, "ragione_sociale_completa": "Test Smoke"}
        self.assertEqual(nome_visualizzato(7, repo), "Test Smoke")
        repo.get_nomi_credenziale.return_value = {**nomi, "ragione_sociale_completa": ""}
        self.assertEqual(nome_visualizzato(7, repo), "Soggetto1773959838 SmokeTest")

    def test_nome_visualizzato_ripieghi(self):
        repo = MagicMock()
        repo.get_nomi_credenziale.return_value = {
            "first_name": "", "last_name": "", "username": "smoke", "ragione_sociale_completa": "",
        }
        self.assertEqual(nome_visualizzato(7, repo), "smoke")
        repo.get_nomi_credenziale.return_value = None
        self.assertEqual(nome_visualizzato(7, repo), "Amministratore")


def _invito(ha_password: bool) -> tuple[InvitoVeste, MagicMock, MagicMock, MagicMock]:
    repo, tokens, email = MagicMock(), MagicMock(), MagicMock()
    repo.auth_user_ha_password.return_value = ha_password
    tokens.emetti_invito.return_value = "tok-in-chiaro"
    # `(log_id, partita)`, come il vero: un MagicMock qui non si spacchetta.
    email.send_email.return_value = (1, True)
    # La porta dell'azienda e' del DB: qui una finta, raggiungibile da
    # `invito._porte_repo` per chi la deve guardare.
    porte = MagicMock()
    porte.url_porta_principale.return_value = "https://www.clienti.azienda.test/rossi"
    porte.nome_azienda.return_value = "Rossi Energia Srl"
    invito = InvitoVeste(auth_repo=repo, token_service=tokens, email_service=email, porte_repo=porte)
    return invito, repo, tokens, email


@patch(f"{_BB}.transaction")
class EmettiTests(TestCase):

    # Scopo: Credenziale senza password vera → token INVITO (la sceglie).
    def test_senza_password_vera_token_invito(self, _tx):
        invito, _, tokens, _ = _invito(ha_password=False)
        esito = invito.emetti(
            PORTA_OPERATORE, auth_user_id=42, identita_id=700,
            ruolo_applicativo="OPERATORE", invitato_da_user_id=1,
        )
        self.assertFalse(esito.is_cross)
        # La veste e' un argomento del verbo, non una chiave del meta.
        tokens.emetti_invito.assert_called_once_with(
            700, tipo="INVITO_OPERATORE", scadenza_ore=PORTA_OPERATORE.scadenza_ore,
            meta={"invitato_da_user_id": 1, "ruolo_applicativo": "OPERATORE"},
        )
        self.assertEqual(esito.token, "tok-in-chiaro")

    # Scopo: Credenziale con password vera → token CROSS (un clic).
    def test_con_password_vera_token_cross(self, _tx):
        invito, _, tokens, _ = _invito(ha_password=True)
        esito = invito.emetti(
            PORTA_PORTALE, auth_user_id=42, identita_id=500,
            ruolo_applicativo="FORNITORE_PORTALE", invitato_da_user_id=1,
            meta={"entita": "Fornitore 9"},
        )
        self.assertTrue(esito.is_cross)
        kwargs = tokens.emetti_invito.call_args.kwargs
        self.assertEqual(kwargs["tipo"], "ATTIVAZIONE_PORTALE_CROSS")
        self.assertEqual(kwargs["meta"]["entita"], "Fornitore 9")

    # Scopo: Il rifiuto del verbo (veste gia' accesa, Q-P26-3; azienda senza
    # porta) sale com'e': nessuna emissione da spedire.
    def test_il_rifiuto_del_verbo_sale(self, _tx):
        invito, _, tokens, _ = _invito(ha_password=False)
        tokens.emetti_invito.side_effect = DatabaseError("E_INVITO_PORTALE")
        with self.assertRaisesRegex(DatabaseError, "E_INVITO_PORTALE"):
            invito.emetti(
                PORTA_PORTALE, auth_user_id=42, identita_id=600,
                ruolo_applicativo="CLIENTE", invitato_da_user_id=1,
            )

    # Scopo: Una veste che non e' della porta e' un errore del chiamante.
    def test_veste_fuori_dalla_porta_esplode(self, _tx):
        invito, _, tokens, _ = _invito(ha_password=False)
        with self.assertRaises(ValueError):
            invito.emetti(
                PORTA_PORTALE, auth_user_id=42, identita_id=1,
                ruolo_applicativo="OPERATORE", invitato_da_user_id=1,
            )
        tokens.emetti_invito.assert_not_called()

    # Scopo: Q-RT-1 — la porta shop attiva i link gia' spediti, non ne emette
    # di nuovi: nessun token, e nessun template da spedire.
    def test_la_porta_shop_non_emette(self, _tx):
        invito, _, tokens, _ = _invito(ha_password=False)
        with self.assertRaises(ValueError):
            invito.emetti(
                PORTA_SHOP, auth_user_id=42, identita_id=1,
                ruolo_applicativo="CLIENTE", invitato_da_user_id=1,
            )
        tokens.emetti_invito.assert_not_called()


@patch(f"{_BB}.transaction")
class InvitaTests(TestCase):
    """Il giro intero (Q-BE-B6-1): la veste e il token nella stessa
    transazione, la spedizione dopo; senza veste, niente."""

    # Scopo: Ordine: entra, veste, emetti, esce, spedisci. Il risultato porta
    # la veste e i due esiti.
    def test_veste_e_token_insieme_poi_la_spedizione(self, mock_tx):
        invito, _, _, _ = _invito(ha_password=False)
        ordine = MagicMock()
        mock_tx.atomic.return_value.__enter__.side_effect = lambda: ordine.entra()
        mock_tx.atomic.return_value.__exit__.side_effect = lambda *a: ordine.esce()
        emissione = MagicMock(is_cross=False)
        with patch.object(invito, "emetti", side_effect=lambda *a, **k: (ordine.emetti(k), emissione)[1]), \
                patch.object(invito, "spedisci", side_effect=lambda *a, **k: (ordine.spedisci(k), True)[1]):
            spedito = invito.invita(
                PORTA_OPERATORE,
                veste=lambda: (ordine.veste(), VesteDaInvitare(auth_user_id=42, identita_id=700))[1],
                ruolo_applicativo="OPERATORE", invitato_da_user_id=1,
                destinatario="m@x.it", variabili={"nome": "Mario"},
                unita_organizzativa_id=9,
            )
        self.assertEqual(
            [c[0] for c in ordine.mock_calls], ["entra", "veste", "emetti", "esce", "spedisci"],
        )
        self.assertEqual(
            spedito, InvitoSpedito(auth_user_id=42, identita_id=700, is_cross=False, inviato=True),
        )
        emessa = ordine.emetti.call_args.args[0]
        self.assertEqual((emessa["auth_user_id"], emessa["identita_id"]), (42, 700))
        spedita = ordine.spedisci.call_args.args[0]
        self.assertEqual(spedita["destinatario"], "m@x.it")
        self.assertEqual(spedita["unita_organizzativa_id"], 9)

    # Scopo: La veste che non c'e' (None) → nessun token, nessuna email, None.
    def test_senza_veste_niente(self, _tx):
        invito, _, tokens, email = _invito(ha_password=False)
        spedito = invito.invita(
            PORTA_OPERATORE, veste=lambda: None,
            ruolo_applicativo="OPERATORE", invitato_da_user_id=1,
            destinatario="m@x.it", variabili={},
        )
        self.assertIsNone(spedito)
        tokens.emetti_invito.assert_not_called()
        email.send_email.assert_not_called()


class SpedisciTests(TestCase):

    # Scopo: Email partita → `True`, e la veste segna l'invito. Link dalla porta.
    @patch(f"{_BB}.nome_visualizzato", return_value="Admin")
    def test_email_partita_segna_l_invito(self, _nome):
        from apps.core.services.invito_veste import EmissioneInvito

        invito, repo, _, email = _invito(ha_password=False)
        with override_settings(FRONTEND_URL="https://erp.example"):
            partita = invito.spedisci(
                PORTA_PORTALE, EmissioneInvito(token="abc", is_cross=True),
                auth_user_id=42, identita_id=500, destinatario="m@x.it",
                invitato_da_user_id=1, variabili={"nome": "Mario"},
            )
        self.assertTrue(partita)
        variabili = email.send_email.call_args.kwargs["variabili"]
        self.assertEqual(variabili["link"], "https://erp.example/attivazione-portale/abc")
        self.assertEqual(variabili["nome"], "Mario")
        repo.segna_invito_inviato.assert_called_once_with(500)

    # Scopo: ⭐ La veste CLIENTE: il link parte dalla porta principale della
    # sua azienda, non da `FRONTEND_URL` (brief-db-accessi-area-clienti
    # §5.14.6 punto 3).
    @patch(f"{_BB}.nome_visualizzato", return_value="Admin")
    def test_con_azienda_il_link_parte_dalla_porta_principale(self, _nome):
        from apps.core.services.invito_veste import EmissioneInvito

        invito, _, _, email = _invito(ha_password=False)
        with override_settings(FRONTEND_URL="https://erp.example"):
            invito.spedisci(
                PORTA_PORTALE, EmissioneInvito(token="abc", is_cross=True),
                auth_user_id=42, identita_id=500, destinatario="m@x.it",
                invitato_da_user_id=1, variabili={}, emittente_soggetto_ruolo_id=77,
            )
        invito._porte_repo.url_porta_principale.assert_called_once_with(77)
        self.assertEqual(
            email.send_email.call_args.kwargs["variabili"]["link"],
            "https://www.clienti.azienda.test/rossi/attivazione-portale/abc",
        )
        # Q-A-EMAIL-1: l'email nomina l'azienda, non il prodotto.
        invito._porte_repo.nome_azienda.assert_called_once_with(77)
        self.assertEqual(email.send_email.call_args.kwargs["variabili"]["azienda"], "Rossi Energia Srl")

    # Scopo: Senza azienda (l'operatore, il fornitore) firma il prodotto, senza
    # cercare nessun nome; e cosi' l'azienda che non ha un nominativo.
    def test_nome_azienda_nelle_email_ripieghi(self):
        porte = MagicMock()
        self.assertEqual(nome_azienda_nelle_email(None, porte), "ZeroErp")
        porte.nome_azienda.assert_not_called()
        porte.nome_azienda.return_value = None
        self.assertEqual(nome_azienda_nelle_email(77, porte), "ZeroErp")

    # Scopo: Il nome dell'azienda che non si legge non solleva: il token e' gia'
    # emesso e vale, quindi e' una mail non partita (`False`), e la veste non si segna.
    @patch(f"{_BB}.nome_visualizzato", return_value="Admin")
    def test_nome_azienda_non_letto_e_una_mail_non_partita(self, _nome):
        from apps.core.services.invito_veste import EmissioneInvito

        invito, repo, _, email = _invito(ha_password=False)
        invito._porte_repo.nome_azienda.side_effect = RuntimeError("DB")
        with self.assertLogs("security", level="ERROR"):
            partita = invito.spedisci(
                PORTA_PORTALE, EmissioneInvito(token="abc", is_cross=True),
                auth_user_id=42, identita_id=500, destinatario="m@x.it",
                invitato_da_user_id=1, variabili={}, emittente_soggetto_ruolo_id=77,
            )
        self.assertFalse(partita)
        email.send_email.assert_not_called()
        repo.segna_invito_inviato.assert_not_called()

    # Scopo: ⭐ Senza porta principale l'invito NON parte, e il rifiuto sale
    # col suo codice: non e' una «mail non partita» (che torna `False`).
    @patch(f"{_BB}.nome_visualizzato", return_value="Admin")
    def test_azienda_senza_porta_l_invito_non_parte(self, _nome):
        from apps.core.services.invito_veste import EmissioneInvito

        invito, repo, _, email = _invito(ha_password=False)
        invito._porte_repo.url_porta_principale.side_effect = RuntimeError("E_AZIENDA_SENZA_PORTA")
        with self.assertRaisesRegex(RuntimeError, "E_AZIENDA_SENZA_PORTA"):
            invito.spedisci(
                PORTA_PORTALE, EmissioneInvito(token="abc", is_cross=True),
                auth_user_id=42, identita_id=500, destinatario="m@x.it",
                invitato_da_user_id=1, variabili={}, emittente_soggetto_ruolo_id=77,
            )
        email.send_email.assert_not_called()
        repo.segna_invito_inviato.assert_not_called()

    # Scopo: ⭐ Il rifiuto del verbo che segna l'invito NON si ingoia
    # (2026-11-27, passo 3c): fino ad allora un `UPDATE` senza riga finiva in
    # un warning. Il permesso l'ha gia' chiesto `emetti`, nella stessa
    # richiesta: un rifiuto qui e' un difetto, e la lista direbbe «invito non
    # spedito» per una mail partita.
    @patch(f"{_BB}.nome_visualizzato", return_value="Admin")
    def test_il_rifiuto_del_verbo_che_segna_l_invito_sale(self, _nome):
        from apps.core.services.invito_veste import EmissioneInvito

        invito, repo, _, _email = _invito(ha_password=False)
        repo.segna_invito_inviato.side_effect = RuntimeError("E_PERMESSO_NEGATO")
        with self.assertRaises(RuntimeError):
            invito.spedisci(
                PORTA_PORTALE, EmissioneInvito(token="abc", is_cross=True),
                auth_user_id=42, identita_id=500, destinatario="m@x.it",
                invitato_da_user_id=1, variabili={"nome": "Mario"},
            )

    # Scopo: ⭐ F-3 — l'email che NON parte senza eccezione (SMTP fallito,
    # canale non configurato: `send_email` torna `False`) non e' un invito
    # inviato. Non solleva (il token vale), ma torna `False`, lo logga e non
    # segna `invito_inviato_at`. Fino al 2026-09-28 l'esito si scartava.
    @patch(f"{_BB}.nome_visualizzato", return_value="Admin")
    def test_email_non_partita_non_segna_l_invito(self, _nome):
        from apps.core.services.invito_veste import EmissioneInvito

        invito, repo, _, email = _invito(ha_password=False)
        email.send_email.return_value = (7, False)
        with self.assertLogs("security", level="ERROR"):
            partita = invito.spedisci(
                PORTA_OPERATORE, EmissioneInvito(token="abc", is_cross=False),
                auth_user_id=42, identita_id=500, destinatario="m@x.it",
                invitato_da_user_id=1, variabili={},
            )
        self.assertFalse(partita)
        repo.segna_invito_inviato.assert_not_called()

    # Scopo: L'eccezione (template o account che mancano) e' la stessa cosa:
    # non solleva, torna `False`, non segna l'invito.
    @patch(f"{_BB}.nome_visualizzato", return_value="Admin")
    def test_email_con_eccezione_non_solleva_e_non_segna_l_invito(self, _nome):
        from apps.core.services.invito_veste import EmissioneInvito

        invito, repo, _, email = _invito(ha_password=False)
        email.send_email.side_effect = RuntimeError("smtp giu'")
        with self.assertLogs("security", level="ERROR"):
            partita = invito.spedisci(
                PORTA_PORTALE, EmissioneInvito(token="abc", is_cross=True),
                auth_user_id=42, identita_id=500, destinatario="m@x.it",
                invitato_da_user_id=1, variabili={"nome": "Mario"},
            )
        self.assertFalse(partita)
        repo.segna_invito_inviato.assert_not_called()

    # Scopo: B-16 — il flusso sceglie il TESTO, non una variabile: nuovo →
    # template della porta, un clic → il suo `_CROSS`. `is_cross` non viaggia
    # piu' fra le variabili (il motore non ha rami, il testo non la usava).
    @patch(f"{_BB}.nome_visualizzato", return_value="Admin")
    def test_il_flusso_sceglie_il_template_della_porta(self, _nome):
        from apps.core.services.invito_veste import EmissioneInvito

        casi = (
            (PORTA_OPERATORE, False, "INVITO_OPERATORE"),
            (PORTA_OPERATORE, True, "INVITO_OPERATORE_CROSS"),
            (PORTA_PORTALE, False, "INVITO_PORTALE"),
            (PORTA_PORTALE, True, "INVITO_PORTALE_CROSS"),
        )
        for porta, is_cross, atteso in casi:
            with self.subTest(porta=porta.nome, is_cross=is_cross):
                invito, _, _, email = _invito(ha_password=False)
                with override_settings(FRONTEND_URL="https://erp.example"):
                    invito.spedisci(
                        porta, EmissioneInvito(token="abc", is_cross=is_cross),
                        auth_user_id=42, identita_id=500, destinatario="m@x.it",
                        invitato_da_user_id=1, variabili={},
                    )
                kwargs = email.send_email.call_args.kwargs
                self.assertEqual(kwargs["codice_template"], atteso)
                self.assertNotIn("is_cross", kwargs["variabili"])

    # Scopo: Q-RT-1 — la porta shop non ha template: spedire da lei e' un
    # errore del chiamante, e nessuna mail parte.
    def test_la_porta_shop_non_spedisce(self):
        from apps.core.services.invito_veste import EmissioneInvito

        for is_cross in (False, True):
            with self.subTest(is_cross=is_cross):
                invito, _, _, email = _invito(ha_password=False)
                with self.assertRaises(ValueError):
                    invito.spedisci(
                        PORTA_SHOP, EmissioneInvito(token="abc", is_cross=is_cross),
                        auth_user_id=42, identita_id=500, destinatario="m@x.it",
                        invitato_da_user_id=1, variabili={},
                    )
                email.send_email.assert_not_called()


@patch(f"{_BB}.transaction")
@patch(f"{_BB}.apply_new_password")
@patch("apps.core.services.auth_helpers.validate_password")
@patch(f"{_BB}.User")
class AttivaTests(TestCase):

    def _mocks(self, *, tipo: str, ha_password: bool = False):
        repo, tokens = MagicMock(), MagicMock()
        # Il link vale solo se il suo tipo e' fra quelli della porta.
        tokens.invito_del_token.side_effect = (
            lambda tok, tipi: (42, 700, tipo) if tipo in tipi else None
        )
        repo.auth_user_ha_password.return_value = ha_password
        # Il verbo rende credenziale, veste e tipo dalle colonne del token.
        tokens.accetta_invito_veste.return_value = (42, 700, tipo)
        return repo, tokens

    def _attiva(self, repo, tokens, *, token="tk", pw="Str0ng!pass", conferma=None):
        return attiva_veste(
            PORTA_OPERATORE, token=token, new_password=pw,
            new_password_confirm=pw if conferma is None else conferma,
            ip="203.0.113.7", auth_repo=repo, token_service=tokens,
        )

    # Scopo: Flusso con password: il verbo del DB consuma e ACCENDE la veste
    # (tipi e vesti della porta), POI la password (§5.15.16 punto 12).
    def test_con_password_il_verbo_poi_la_password(self, MockUser, _vp, mock_apply, _tx):
        repo, tokens = self._mocks(tipo="INVITO_OPERATORE")
        ordine = MagicMock()
        tokens.accetta_invito_veste.side_effect = lambda *a: (ordine.verbo(), (42, 700, "INVITO_OPERATORE"))[1]
        mock_apply.side_effect = lambda *a, **k: ordine.password()
        esito = self._attiva(repo, tokens)
        self.assertFalse(esito.is_cross)
        self.assertEqual(esito.identita_id, 700)
        tokens.accetta_invito_veste.assert_called_once_with(
            "tk", PORTA_OPERATORE.token_tipi, ("OPERATORE",), "203.0.113.7",
        )
        self.assertEqual([c[0] for c in ordine.mock_calls], ["verbo", "password"])
        self.assertFalse(mock_apply.call_args.kwargs["blacklist_tokens"])

    # Scopo: Il verbo rifiuta (token consumato fra lettura e verbo, veste
    # sparita o revocata): l'errore del DB risale com'e', e la password non
    # si tocca (la transazione annulla tutto).
    def test_rifiuto_del_verbo_niente_password(self, MockUser, _vp, mock_apply, _tx):
        repo, tokens = self._mocks(tipo="INVITO_OPERATORE")
        tokens.accetta_invito_veste.side_effect = DatabaseError("E_TOKEN")
        with self.assertRaises(DatabaseError), self.assertLogs("security", "WARNING") as log:
            self._attiva(repo, tokens)
        mock_apply.assert_not_called()
        # La traccia di sicurezza del rifiuto, col codice del verbo.
        self.assertEqual(len(log.output), 1)
        self.assertIn("security.attivazione_veste_fallita", log.output[0])
        self.assertIn("user_id=42 identita_id=700", log.output[0])
        self.assertIn("motivo=E_TOKEN", log.output[0])

    # Scopo: ⛔ La password va solo alla credenziale letta prima: se il verbo
    # ne rendesse un'altra, si annulla senza toccarla.
    def test_credenziale_diversa_dal_verbo_niente_password(self, MockUser, _vp, mock_apply, _tx):
        repo, tokens = self._mocks(tipo="INVITO_OPERATORE")
        tokens.accetta_invito_veste.return_value = (43, 700, "INVITO_OPERATORE")
        with self.assertRaises(ServiceError) as ctx, self.assertLogs("security", "WARNING") as log:
            self._attiva(repo, tokens)
        self.assertEqual(ctx.exception.code, "E_ATTIVAZIONE")
        mock_apply.assert_not_called()
        self.assertIn("security.attivazione_veste_fallita", log.output[0])
        self.assertIn("user_id=42", log.output[0])

    def test_con_password_senza_password_solleva_senza_consumare(self, MockUser, _vp, _apply, _tx):
        repo, tokens = self._mocks(tipo="INVITO_OPERATORE")
        with self.assertRaises(ServiceError):
            self._attiva(repo, tokens, pw="")
        tokens.accetta_invito_veste.assert_not_called()

    def test_conferma_diversa_solleva_senza_consumare(self, MockUser, _vp, _apply, _tx):
        repo, tokens = self._mocks(tipo="INVITO_OPERATORE")
        with self.assertRaises(ServiceError):
            self._attiva(repo, tokens, conferma="altra")
        tokens.accetta_invito_veste.assert_not_called()

    # Scopo: Una password rifiutata dalla policy non brucia il link.
    def test_policy_password_rifiutata_non_brucia_il_token(self, MockUser, mock_vp, _apply, _tx):
        repo, tokens = self._mocks(tipo="INVITO_OPERATORE")
        mock_vp.side_effect = DjangoValidationError(["Troppo corta."])
        with self.assertRaises(ServiceError) as ctx:
            self._attiva(repo, tokens)
        self.assertIn("Troppo corta", ctx.exception.message)
        tokens.accetta_invito_veste.assert_not_called()

    # Scopo: Con un clic la password passata si IGNORA: mai sovrascrivere
    # quella che la persona usa gia'.
    def test_cross_non_tocca_la_password_anche_se_passata(self, MockUser, _vp, mock_apply, _tx):
        repo, tokens = self._mocks(tipo="ATTIVAZIONE_OPERATORE_CROSS", ha_password=True)
        esito = self._attiva(repo, tokens, pw="Digitata-per-sbaglio1")
        self.assertTrue(esito.is_cross)
        mock_apply.assert_not_called()
        tokens.accetta_invito_veste.assert_called_once()

    # Scopo: Token INVITO, ma nel frattempo la credenziale ha una password
    # vera (ha attivato un'altra veste): decide la credenziale ADESSO, e
    # quella password non si sovrascrive.
    def test_token_invito_ma_password_vera_diventa_un_clic(self, MockUser, _vp, mock_apply, _tx):
        repo, tokens = self._mocks(tipo="INVITO_OPERATORE", ha_password=True)
        esito = self._attiva(repo, tokens)
        self.assertTrue(esito.is_cross)
        mock_apply.assert_not_called()
        tokens.accetta_invito_veste.assert_called_once()

    def test_token_mancante_solleva(self, MockUser, _vp, _apply, _tx):
        repo, tokens = self._mocks(tipo="INVITO_OPERATORE")
        with self.assertRaises(ServiceError):
            self._attiva(repo, tokens, token="")
        tokens.invito_del_token.assert_not_called()

    def test_token_non_valido_solleva(self, MockUser, _vp, _apply, _tx):
        repo, tokens = self._mocks(tipo="NESSUNO")
        with self.assertRaises(ServiceError) as ctx:
            self._attiva(repo, tokens)
        self.assertIn("non valido", ctx.exception.message)


# Scopo: la richiesta della verifica, col token nel corpo.
def _richiesta_token(token: str):
    return APIRequestFactory().post("/", {"token": token}, format="json")


class ViewTests(TestCase):

    # Scopo: La verifica dice alla pagina se chiedere la password: la
    # decide la credenziale (INVITO + nessuna password vera).
    @patch("apps.core.api.attivazione_veste_views.richiede_password")
    @patch("apps.core.api.attivazione_veste_views.risolvi_token")
    def test_validate_dice_se_chiedere_la_password(self, mock_risolvi, mock_richiede):
        from apps.shop.api.views_attivazione import AttivazioneShopValidateView

        mock_risolvi.return_value = (42, 600, "INVITO_SHOP")
        for richiede in (True, False):
            mock_richiede.return_value = richiede
            body = json.loads(AttivazioneShopValidateView.as_view()(_richiesta_token("tk")).content)["data"]
            self.assertTrue(body["valid"])
            self.assertEqual(body["token_type"], "INVITO_SHOP")
            self.assertIs(body["requires_password"], richiede)
        mock_richiede.assert_called_with(PORTA_SHOP, "INVITO_SHOP", 42)

    @patch("apps.core.api.attivazione_veste_views.risolvi_token", return_value=None)
    def test_validate_token_non_valido(self, _risolvi):
        from apps.portale.api.views import AttivazionePortaleValidateView

        body = json.loads(AttivazionePortaleValidateView.as_view()(_richiesta_token("x")).content)["data"]
        self.assertFalse(body["valid"])
        self.assertNotIn("token_type", body)


# Scopo: `chiudi_veste_spenta` — cio' che resta aperto di una veste spenta, per
#        ogni porta (regola del 2, 2026-10-03: operatore e portale/shop).
@patch(f"{_BB}.invalidate_user")
@patch(f"{_BB}.blocca_token_sessioni")
@patch(f"{_BB}.transaction")
class ChiudiVesteSpentaTests(TestCase):

    # Scopo: Sessioni della SOLA veste (per `identita_id`), cache della
    #        credenziale a COMMIT avvenuto. Gli inviti pendenti li spegne il
    #        verbo della revoca: si provano sul DB (`test_revoca_veste_db`).
    def test_sessioni_della_veste_e_cache_a_commit(self, mock_tx, mock_blocca, mock_invalidate):
        invito, _, _, _ = _invito(ha_password=True)
        invito.chiudi_veste_spenta(auth_user_id=42, identita_id=700)

        mock_blocca.assert_called_once_with(42, identita_id=700)
        # La cache aspetta il commit: prima, una richiesta concorrente la
        # ricaricherebbe dalla veste ancora accesa.
        mock_invalidate.assert_not_called()
        (callback,), _ = mock_tx.on_commit.call_args
        callback()
        mock_invalidate.assert_called_once_with(42)

    # Scopo: Una chiusura fallita PROPAGA (il chiamante annulla anche lo
    #        spegnimento) e non prenota l'invalidazione della cache.
    def test_chiusura_fallita_propaga_e_non_tocca_la_cache(self, mock_tx, mock_blocca, _invalidate):
        invito, _, _, _ = _invito(ha_password=True)
        mock_blocca.side_effect = RuntimeError("scrittura blacklist fallita")
        with self.assertRaises(RuntimeError):
            invito.chiudi_veste_spenta(auth_user_id=42, identita_id=700)
        mock_tx.on_commit.assert_not_called()
