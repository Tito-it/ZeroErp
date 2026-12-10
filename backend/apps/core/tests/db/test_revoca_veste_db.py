# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La revoca di una veste sul DB vero, dai punti del backend che la
#        usano (passo 3b del brief-db-accessi-area-clienti §4.1, R2-a e R2-b):
#        `AuthRepository.revoca_veste` col verbo vero,
#        il nuovo invito di `InvitoVeste.emetti` che toglie il segno, la
#        disattivazione del portale e «Disabilita» dell'operatore che
#        lasciano il segno, il link di una veste revocata che non vale piu'.
# Note: in transazione annullata. I casi si COSTRUISCONO (un SUPER_ADMIN di
#       contesto, una credenziale con una veste CLIENTE, un operatore): i dati di
#       oggi non decidono niente. I mock dei test di service non vedono il
#       binding dei verbi: e' per questo che il percorso si prova qui.
# ------------------------------------------------------------
"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_la_revoca_di_una_veste_accesa_la_spegne_col_segno
2. test_la_revoca_di_una_veste_spenta_mette_il_segno
3. test_la_revoca_spegne_il_link_pendente — un link gia' spedito non riaccende la veste
4. test_il_nuovo_invito_toglie_il_segno
5. test_il_nuovo_invito_senza_porta_e_rifiutato
6. test_la_disattivazione_della_veste_portale_e_una_revoca
7. test_disabilita_operatore_lascia_il_segno
"""

from __future__ import annotations

import unittest

from django.db import DatabaseError, connection, transaction

from apps.amm_software.db.amm_software_repository import AmmSoftwareRepository
from apps.core.db.auth_repository import AuthRepository
from apps.core.services.db_error_fields import structured_db_error_code
from apps.core.services.invito_veste import PORTA_PORTALE, InvitoVeste
from apps.core.services.token_service import TokenService
from apps.core.tests.db_e2e import (
    apri_super_admin_costruito,
    apri_transazione_annullata,
    crea_veste_cliente,
    richiedi_db_provvisto,
)
from apps.portale.services.invito_portale_service import InvitoPortaleService


class RevocaVesteDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: Costruisce un SUPER_ADMIN di contesto, una credenziale con una
    #        veste CLIENTE accesa su un cliente (con la sua azienda) e un
    #        operatore. ⚠️ I
    #        builder PRIMA del contesto, ognuno in un'istruzione sua.
    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.cur = connection.cursor()
        self.addCleanup(self.cur.close)
        cur = self.cur

        cur.execute("SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('revoca operatore')")
        self.operatore = cur.fetchone()[0]

        cur.execute(
            "INSERT INTO auth_user (username, password, is_superuser, first_name, last_name, "
            "email, is_staff, is_active, date_joined) "
            "VALUES ('revoca_cliente', '!', false, '', '', '', false, true, now()) RETURNING id"
        )
        self.cliente = cur.fetchone()[0]
        # ⭐ Dal 2026-12-04 la veste del cliente e' CLIENTE, per azienda: il BB
        #    `crea_veste_cliente` (il mondo apre il contesto sul suo operatore).
        veste = crea_veste_cliente(cur, self.cliente, etichetta="revoca veste")
        self.ruolo_cliente, self.veste_cliente = veste.ruolo_cliente, veste.identita_id
        self.azienda = veste.azienda

        self.admin = apri_super_admin_costruito(cur, etichetta="revoca admin")

    # Scopo: Lo stato di una veste (`script.fn_stato_veste`), il suo `attivo`
    #        e chi l'ha revocata.
    def _veste(self, identita_id: int) -> tuple[str, bool, int | None]:
        self.cur.execute(
            "SELECT sv.stato, idg.attivo, idg.revocata_da_user_id "
            "FROM anagrafiche.identita_digitali idg "
            "CROSS JOIN LATERAL script.fn_stato_veste(idg.id) sv WHERE idg.id = %s",
            [identita_id],
        )
        return self.cur.fetchone()

    def test_la_revoca_di_una_veste_accesa_la_spegne_col_segno(self):
        self.assertIs(AuthRepository().revoca_veste(self.veste_cliente), True)
        self.assertEqual(self._veste(self.veste_cliente), ("REVOCATA", False, self.admin))
        # Idempotente: la seconda dice «era spenta» e tiene il segno.
        self.assertIs(AuthRepository().revoca_veste(self.veste_cliente), False)
        self.assertEqual(self._veste(self.veste_cliente)[0], "REVOCATA")

    def test_la_revoca_di_una_veste_spenta_mette_il_segno(self):
        self.cur.execute(
            "SELECT dbops.fn_pgtap_imposta_veste(%s, '{\"attivo\": false}'::jsonb)",
            [self.veste_cliente],
        )
        self.assertEqual(self._veste(self.veste_cliente)[0], "DISATTIVO")
        self.assertIs(AuthRepository().revoca_veste(self.veste_cliente), False)
        self.assertEqual(self._veste(self.veste_cliente)[0], "REVOCATA")

    # ⭐ Dal 2026-12-10 il link pendente lo spegne il verbo della revoca
    #    (Q-P26-1, §5.15.16 F), non piu' il BE: l'accettazione risponde
    #    `E_TOKEN`, e la veste resta spenta.
    def test_la_revoca_spegne_il_link_pendente(self):
        self.cur.execute("SELECT dbops.fn_pgtap_crea_porta(%s)", [self.azienda])
        AuthRepository().revoca_veste(self.veste_cliente)
        emissione = InvitoVeste().emetti(
            PORTA_PORTALE,
            auth_user_id=self.cliente,
            identita_id=self.veste_cliente,
            ruolo_applicativo="CLIENTE",
            invitato_da_user_id=self.admin,
        )
        tokens = TokenService()
        self.assertIsNotNone(tokens.invito_del_token(emissione.token, PORTA_PORTALE.token_tipi))
        AuthRepository().revoca_veste(self.veste_cliente)
        self.assertIsNone(tokens.invito_del_token(emissione.token, PORTA_PORTALE.token_tipi))
        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            tokens.accetta_invito_veste(
                emissione.token, PORTA_PORTALE.token_tipi, PORTA_PORTALE.ruoli, None,
            )
        self.assertEqual(structured_db_error_code(ctx.exception), "E_TOKEN")
        self.assertEqual(self._veste(self.veste_cliente)[:2], ("REVOCATA", False))

    # Il nuovo invito toglie il segno nella transazione del token, e la veste
    # resta spenta finche' il link non la accende.
    # ⭐ Dal 2026-12-04 il nuovo invito di una veste CLIENTE vuole la porta
    #    principale dell'azienda (`fn_togli_revoca_veste` →
    #    `fn_url_porta_principale`, brief-db-accessi-area-clienti §5.14.6
    #    punto 8): il mondo nasce senza, la si apre qui.
    def test_il_nuovo_invito_toglie_il_segno(self):
        self.cur.execute("SELECT dbops.fn_pgtap_crea_porta(%s)", [self.azienda])
        AuthRepository().revoca_veste(self.veste_cliente)
        emissione = InvitoVeste().emetti(
            PORTA_PORTALE,
            auth_user_id=self.cliente,
            identita_id=self.veste_cliente,
            ruolo_applicativo="CLIENTE",
            invitato_da_user_id=self.admin,
        )
        stato, attivo, revocata_da = self._veste(self.veste_cliente)
        self.assertNotEqual(stato, "REVOCATA")
        self.assertIs(attivo, False)
        self.assertIsNone(revocata_da)
        # Il link del nuovo invito la accende: il verbo rende la veste.
        self.assertEqual(
            TokenService().accetta_invito_veste(
                emissione.token, PORTA_PORTALE.token_tipi, PORTA_PORTALE.ruoli, None,
            )[:2],
            (self.cliente, self.veste_cliente),
        )
        self.assertIs(self._veste(self.veste_cliente)[1], True)

    # Senza porta principale il nuovo invito non parte: `E_AZIENDA_SENZA_PORTA`,
    # e la veste resta revocata (D-PO-3).
    def test_il_nuovo_invito_senza_porta_e_rifiutato(self):
        AuthRepository().revoca_veste(self.veste_cliente)
        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            InvitoVeste().emetti(
                PORTA_PORTALE,
                auth_user_id=self.cliente,
                identita_id=self.veste_cliente,
                ruolo_applicativo="CLIENTE",
                invitato_da_user_id=self.admin,
            )
        self.assertEqual("E_AZIENDA_SENZA_PORTA", structured_db_error_code(ctx.exception))
        self.assertEqual(self._veste(self.veste_cliente)[0], "REVOCATA")

    # «Disattiva» del portale revoca SEMPRE: anche la veste gia' spenta.
    def test_la_disattivazione_della_veste_portale_e_una_revoca(self):
        esito = InvitoPortaleService()._disattiva_veste_common(
            soggetto_ruolo_id=self.ruolo_cliente,
            ruolo_applicativo="CLIENTE",
            identita_id=self.veste_cliente,
            disattivato_da_user_id=self.admin,
        )
        self.assertEqual(esito["stato"], "REVOCATA")
        self.assertIs(esito["disattivato"], True)
        self.assertEqual(self._veste(self.veste_cliente)[0], "REVOCATA")
        di_nuovo = InvitoPortaleService()._disattiva_veste_common(
            soggetto_ruolo_id=self.ruolo_cliente,
            ruolo_applicativo="CLIENTE",
            identita_id=self.veste_cliente,
            disattivato_da_user_id=self.admin,
        )
        self.assertIs(di_nuovo["disattivato"], False)

    def test_disabilita_operatore_lascia_il_segno(self):
        repo = AmmSoftwareRepository()
        veste = repo.get_veste_operatore_id(self.operatore)
        self.assertIsNotNone(veste)
        assert veste is not None
        self.cur.execute(
            "SELECT dbops.fn_pgtap_imposta_veste(%s, '{\"attivo\": true}'::jsonb)", [veste],
        )
        repo.disabilita_operatore(self.operatore)
        self.assertEqual(self._veste(veste), ("REVOCATA", False, self.admin))
