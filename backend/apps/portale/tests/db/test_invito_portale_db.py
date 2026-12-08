# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La veste dell'invito del portale sul DB vero
#        (`InvitoPortaleService._veste_dell_invito`): la credenziale dell'email
#        letta con `AuthRepository.get_credenziale_per_email`, la veste cercata
#        per credenziale, e il verbo `fn_invita_veste` con l'email. I mock dei
#        test di service non vedono il binding: e' per questo che il percorso
#        si prova qui.
# Note: ⭐ Nato il 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto
#       11): la credenziale dell'email la trova o la crea il DB, e una che
#       c'e' la riusa solo col consenso. In transazione annullata; i casi si
#       COSTRUISCONO (un mondo cliente con la porta, un SUPER_ADMIN).
# ------------------------------------------------------------
"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_email_nuova_credenziale_e_veste_spenta — `riusata` false, la credenziale
   ha l'email
2. test_reinvio_della_veste_spenta_senza_consenso — la credenziale ha gia' la
   veste: la stessa veste, nessun verbo, nessun consenso
3. test_email_con_credenziale_vuole_il_consenso — un altro cliente:
   `E_CREDENZIALE_DA_CONFERMARE`, poi col consenso la credenziale si riusa
4. test_veste_accesa_e_un_errore — `E_INVITO_PORTALE`
5. test_la_credenziale_del_dialog_ha_le_vesti_del_perimetro — la veste CLIENTE
   la vede chi l'ha invitata, non l'operatore di un'altra azienda (Q-FE-C11-2)
"""

from __future__ import annotations

import unittest
import uuid

from django.db import DatabaseError, connection, transaction

from apps.core.services.db_error_fields import structured_db_error_code
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_operatore_costruito,
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)
from apps.portale.services.invito_portale_service import InvitoPortaleService


class VesteDellInvitoDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("dbops.fn_pgtap_crea_mondo_cliente(text,character varying)")

    # Scopo: Due clienti della stessa azienda, con la porta principale, e un
    #        SUPER_ADMIN di contesto. ⚠️ I builder PRIMA del contesto.
    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT emittente_soggetto_ruolo_id, cliente_soggetto_ruolo_id "
                "FROM dbops.fn_pgtap_crea_mondo_cliente('INVPORT')"
            )
            self.azienda, self.cliente_a = (int(v) for v in cur.fetchone())
            # Il secondo mondo, col contesto aperto dal primo: il cliente
            # nuovo e' legato all'azienda di chi agisce, la stessa.
            cur.execute(
                "SELECT emittente_soggetto_ruolo_id, cliente_soggetto_ruolo_id "
                "FROM dbops.fn_pgtap_crea_mondo_cliente('INVPORT2')"
            )
            azienda_b, self.cliente_b = (int(v) for v in cur.fetchone())
            self.assertEqual(self.azienda, azienda_b)
            cur.execute("SELECT dbops.fn_pgtap_crea_porta(%s)", [self.azienda])
            apri_super_admin_costruito(cur, etichetta="invito portale admin")
        self.email = f"e2e_invport_{uuid.uuid4().hex[:10]}@example.test"
        self.svc = InvitoPortaleService()

    def _veste(self, soggetto_ruolo_id: int, riusa: int | None = None) -> tuple[int, int, bool]:
        return self.svc._veste_dell_invito(
            email=self.email,
            soggetto_ruolo_id=soggetto_ruolo_id,
            ruolo_applicativo="CLIENTE",
            emittente_soggetto_ruolo_id=self.azienda,
            riusa_auth_user_id=riusa,
            nome_destinatario="Mario Rossi",
        )

    def _attivo(self, identita_id: int) -> bool:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT attivo FROM anagrafiche.identita_digitali WHERE id = %s",
                [identita_id],
            )
            return bool(cur.fetchone()[0])

    def test_email_nuova_credenziale_e_veste_spenta(self):
        auth_user_id, identita_id, riusata = self._veste(self.cliente_a)
        self.assertIs(riusata, False)
        self.assertIs(self._attivo(identita_id), False)
        credenziale = self.svc._auth_repo.get_credenziale_per_email(self.email.upper())
        assert credenziale is not None
        self.assertEqual(auth_user_id, credenziale["auth_user_id"])

    def test_reinvio_della_veste_spenta_senza_consenso(self):
        primo = self._veste(self.cliente_a)
        # La stessa quaterna: e' il reinvio, la veste e' quella di prima.
        self.assertEqual(self._veste(self.cliente_a), (primo[0], primo[1], True))

    def test_email_con_credenziale_vuole_il_consenso(self):
        auth_user_id, _, _ = self._veste(self.cliente_a)
        cliente_b = self.cliente_b
        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            self._veste(cliente_b)
        self.assertEqual("E_CREDENZIALE_DA_CONFERMARE", structured_db_error_code(ctx.exception))

        riusata_id, identita_b, riusata = self._veste(cliente_b, riusa=auth_user_id)
        self.assertEqual((riusata_id, riusata), (auth_user_id, True))
        self.assertIs(self._attivo(identita_b), False)

    def test_veste_accesa_e_un_errore(self):
        _, identita_id, _ = self._veste(self.cliente_a)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_imposta_veste(%s, '{\"attivo\": true}'::jsonb)",
                [identita_id],
            )
        with self.assertRaises(ServiceError) as ctx:
            self._veste(self.cliente_a)
        self.assertEqual("E_INVITO_PORTALE", ctx.exception.code)

    # ⭐ Q-FE-C11-2 (Tid, 2026-12-07): il dialog del consenso mostra le sole
    # vesti del perimetro di chi chiede. Lo decide la row level security, non
    # il backend: l'operatore di un'altra azienda legge la credenziale
    # (username, id: il DB la rivela comunque col suo rifiuto) ma non la veste
    # CLIENTE del cliente di questa azienda.
    def test_la_credenziale_del_dialog_ha_le_vesti_del_perimetro(self):
        auth_user_id, _, _ = self._veste(self.cliente_a)
        vista = self.svc.get_credenziale_per_email(self.email)
        assert vista is not None
        self.assertEqual(["CLIENTE"], [v["ruolo_applicativo"] for v in vista["vesti"]])

        with connection.cursor() as cur:
            apri_operatore_costruito(cur)
        fuori = self.svc.get_credenziale_per_email(self.email)
        assert fuori is not None
        self.assertEqual(auth_user_id, fuori["auth_user_id"])
        self.assertEqual([], fuori["vesti"])
