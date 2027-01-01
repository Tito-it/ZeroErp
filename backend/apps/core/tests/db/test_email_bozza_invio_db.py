# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il percorso della bozza email sul DATABASE VERO, dal backend: la
#        bozza nasce dalla stampa di un documento, si modifica, si conferma e
#        si spedisce (console), si annulla; i rifiuti li da' il DB.
# Note: ⭐ Prova la GIUNTURA fra il backend e i verbi del DB
#       (`config.fn_email_bozza_*`, brief-db-email-documenti-stampati lotto G):
#       le chiamate sono REALI, non mockate — un nome di funzione, un cast o
#       una firma sbagliata qui sono rossi. Le regole dei verbi le prova il
#       pgTAP `config/test-email-verbi-bozza-v1`.
#       ⚠️ Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI). Il mondo si
#       COSTRUISCE (regola zero): azienda e operatore con l'azione
#       `invia_email`, un preventivo, la sua stampa e il contatto predefinito
#       del cliente. Il canale d'invio e' forzato a console: nessuna mail
#       parte. Tutto in transazione ANNULLATA.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) EmailBozzaInvioDbTests.test_la_bozza_nasce_dalla_stampa
   `da_documento`: la bozza e' DRAFT, dell'operatore, con la controparte del
   documento, il destinatario predefinito, il file della stampa allegato e il
   testo di `INVIO_DOCUMENTO` reso, con la data del documento; i destinatari
   proposti hanno il predefinito.
2) EmailBozzaInvioDbTests.test_la_conferma_spedisce_e_chiude_bozza_e_registro
   `confirm_and_send` in console: bozza SIMULATA, la riga del registro porta
   autore, azienda, controparte, la bozza e la copia dell'allegato.
3) EmailBozzaInvioDbTests.test_lo_storico_trova_la_mail_per_ogni_filtro
   `list_logs` trova la mail spedita per controparte, stampa, documento
   (tipo + chiave) e autore; il dettaglio del registro ha l'allegato.
3-ter) EmailBozzaInvioDbTests.test_la_lista_conta_gli_allegati_di_ogni_mail
   `list_logs` porta `allegati_count`, la spia della colonna «Allegati»: 1 per
   la mail partita con la stampa, 0 per quella a cui l'allegato e' stato tolto
   prima dell'invio; e la lista si ordina su quel campo.
4) EmailBozzaInvioDbTests.test_annullare_la_bozza_toglie_gli_allegati
   Dopo l'annullo la bozza e' CANCELLED e non ha piu' righe di allegato.
5) EmailBozzaInvioDbTests.test_dopo_l_invio_l_allegato_non_si_toglie
   `remove_attachment` su una mail spedita: `E_EMAIL_NON_BOZZA` dal verbo.
6) EmailBozzaInvioDbTests.test_modificare_la_bozza_scrive_i_cc_come_array
   `update_draft` scrive `destinatari_cc` come `text[]`; una chiave estranea
   e' `E_CAMPO_NON_AMMESSO` dal verbo.
6-bis) EmailBozzaInvioDbTests.test_l_ambito_si_cambia_dalla_patch_e_si_rilegge
   `update_draft(ambito=…)`: la chiave arriva al verbo, la bozza resa porta
   l'ambito e il reparto scritti dal DB; `SISTEMA` e'
   `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO`. Lo stesso `AZIENDA` chiesto da una
   persona (R-17), dalla modifica, dalla bozza di una stampa e dalla bozza da
   template: l'ambito e' nel vocabolario, ma lo usa il solo processo del negozio.
7) EmailBozzaInvioDbTests.test_un_formato_non_ammesso_e_rifiutato_e_il_file_tolto
   `add_attachment` con un MIME fuori elenco: `E_EMAIL_FORMATO_NON_AMMESSO`
   dal DB, e il file scritto prima si toglie dal disco.
8) EmailBozzaInvioDbTests.test_senza_invia_email_la_bozza_non_nasce
   Un operatore della stessa azienda senza l'azione: `E_PERMESSO_NEGATO`.
9) EmailBozzaInvioDbTests.test_la_lista_delle_stampe_dice_se_si_puo_spedire
   `list_documenti_per_sorgente` porta la capability: motivo NULL sulla
   stampa col file.
2-bis) EmailBozzaInvioDbTests.test_il_primo_invio_fallito_lascia_la_bozza_in_invio
   D-28 dal percorso vero del BE: lo SMTP che non parte scrive `FAILED` col
   verbo dell'esito, la bozza resta `READY` e un secondo «invia» e' rifiutato.
9-bis) EmailBozzaInvioDbTests.test_i_due_filtri_per_documento_sono_sql_valido
   Il filtro dello storico ha un letterale per colonna della chiave (id, uid):
   il caso 3 attraversa quello per uid (il preventivo); quello per id si prova
   qui col piano, sulle colonne vere.
10) EmailLogDelCollegaDbTests.test_la_lista_del_log_non_mostra_la_mail_del_collega
   ⛔ La lista del log e' aperta a ogni operatore (skip d'area, 2026-09-26):
   la query della view (`list_logs`) da' la propria mail `OPERATORE` e non
   quella di un collega DELLO STESSO emittente.
"""
from __future__ import annotations

import os
import tempfile
import unittest
from unittest.mock import patch

from django.db import DatabaseError, connection, transaction
from django.test import override_settings

from apps.core.tests.db_e2e import (
    Annulla,
    ContestoSu,
    apri_contesto_su,
    esegui_fixture,
    richiedi_db_provvisto,
)

# ⭐ Il mondo PRIMA del contesto, come il pgTAP dei verbi: l'operatore con
#    l'azione, il preventivo, la sua stampa e il contatto predefinito del
#    cliente (la cascata dei contatti lo propone).
_FIXTURE: tuple[str | ContestoSu, ...] = (
    """
    CREATE TEMP TABLE _mondo AS
    SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona => true) m
    """,
    "SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondo), 'invia_email')",
    ContestoSu("_mondo"),
    """
    CREATE TEMP TABLE _prev AS
    SELECT p.preventivo_uid, p.cliente_soggetto_ruolo_id
      FROM dbops.fn_pgtap_crea_preventivo('email bozza invio BE', 'DRAFT') p
    """,
    """
    CREATE TEMP TABLE _stampa AS
    SELECT s.documento_generato_id, s.file_id
      FROM dbops.fn_pgtap_crea_stampa(
             'PREVENTIVO', NULL, (SELECT preventivo_uid FROM _prev),
             (SELECT emittente_fiscale_id FROM _mondo)) s
    """,
    """
    INSERT INTO anagrafiche.contatti
           (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, email, is_default)
    SELECT t.id, sr.soggetto_id, sr.id, 'BE predefinito', 'cliente.be@example.invalid', true
      FROM anagrafiche.soggetti_ruoli sr
      JOIN config.tipi_contatti t ON t.codice_interno = 'PRINCIPALE'
     WHERE sr.id = (SELECT cliente_soggetto_ruolo_id FROM _prev)
    """,
)

_EMAIL_PREDEFINITA = "cliente.be@example.invalid"


class EmailBozzaInvioDbTests(unittest.TestCase):
    def setUp(self):
        # La sonda e' il verbo della rotta `da-documento`: senza, il database e'
        # precedente al lotto G e questi test non hanno materia.
        richiedi_db_provvisto(
            "config.fn_email_bozza_da_documento(bigint,character varying,text,text,text,integer,jsonb)"
        )

    # Scopo: costruisce il mondo; torna un dict coi suoi id.
    def _costruisci(self, cur) -> dict:
        esegui_fixture(cur, _FIXTURE)
        cur.execute(
            "SELECT m.emittente_fiscale_id, m.auth_user_id, p.preventivo_uid::text,"
            "       p.cliente_soggetto_ruolo_id, s.documento_generato_id, s.file_id"
            "  FROM _mondo m, _prev p, _stampa s"
        )
        emittente, operatore, uid, cliente, documento, file_id = cur.fetchone()
        cur.execute(
            "SELECT sorgente_tipo_id FROM documenti.documenti_generati WHERE id = %s",
            [documento],
        )
        return {
            "emittente": emittente, "operatore": operatore, "preventivo_uid": uid,
            "cliente": cliente, "documento": documento, "file_id": file_id,
            "sorgente_tipo_id": cur.fetchone()[0],
        }

    # Scopo: la bozza della stampa, dal service vero.
    def _bozza(self, mondo: dict) -> dict:
        from apps.core.services.email_outbox_service import EmailOutboxService

        return EmailOutboxService().da_documento(
            documento_generato_id=mondo["documento"], ambito="OPERATORE",
            operatore="Operatore di prova",
        )

    # Scopo: spedisce la bozza dal service vero, col canale forzato a console.
    def _spedisci(self, outbox_id: int) -> dict:
        from apps.core.services.email_outbox_service import EmailOutboxService
        from apps.core.services.email_service import CANALE_CONSOLE, EmailDispatchService

        with patch.object(EmailDispatchService, "canale_invio", return_value=CANALE_CONSOLE):
            return EmailOutboxService().confirm_and_send(outbox_id)

    # 1. La bozza nasce dalla stampa: il verbo decide, il BE rende il testo.
    def test_la_bozza_nasce_dalla_stampa(self):
        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)

                esito = self._bozza(mondo)

                bozza = esito["bozza"]
                self.assertEqual(bozza["stato"], "DRAFT")
                self.assertEqual(bozza["creato_da_user_id"], mondo["operatore"])
                self.assertEqual(bozza["soggetto_ruolo_id"], mondo["cliente"])
                self.assertEqual(bozza["destinatario"], _EMAIL_PREDEFINITA)
                self.assertEqual(
                    [a["documento_generato_file_id"] for a in bozza["allegati"]],
                    [mondo["file_id"]],
                )
                # ⭐ Il testo e' reso dal BE (D-32): nessuna variabile risolta
                #    resta scritta fra graffe.
                self.assertNotIn("{{documento_tipo}}", bozza["oggetto"])
                self.assertNotIn("{{azienda}}", bozza["oggetto"])
                self.assertIn("Operatore di prova", bozza["corpo_html"])
                # ⭐ La data del documento arriva dal catalogo delle sorgenti
                #    (D-34, `data_selector`): il preventivo la dichiara, e nel
                #    testo non resta la variabile.
                cur.execute(
                    "SELECT to_char(data, 'DD-MM-YYYY') FROM vendite.preventivi WHERE uid = %s",
                    [mondo["preventivo_uid"]],
                )
                self.assertEqual(
                    bozza["contesto_json"]["documento_data"], cur.fetchone()[0],
                )
                for testo in (bozza["oggetto"], bozza["corpo_html"]):
                    self.assertNotIn("{{documento_data}}", testo)
                predefiniti = [d["email"] for d in esito["destinatari_proposti"] if d["predefinito"]]
                self.assertEqual(predefiniti, [_EMAIL_PREDEFINITA])
                raise Annulla
        except Annulla:
            pass

    # 2. La conferma fa nascere la riga del registro, che si spedisce.
    def test_la_conferma_spedisce_e_chiude_bozza_e_registro(self):
        from apps.core.db.email_repository import EmailRepository

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                outbox_id = self._bozza(mondo)["bozza"]["id"]

                esito = self._spedisci(outbox_id)

                self.assertEqual(esito["stato"], "SIMULATA")
                log = EmailRepository().get_log(esito["email_log_id"])
                self.assertIsNotNone(log)
                self.assertEqual(log["stato"], "SIMULATA")
                self.assertEqual(
                    (log["creato_da_user_id"], log["emittente_fiscale_id"],
                     log["soggetto_ruolo_id"], log["email_outbox_id"]),
                    (mondo["operatore"], mondo["emittente"], mondo["cliente"], outbox_id),
                )
                copie = EmailRepository().list_allegati_by_log(log["id"])
                self.assertEqual(
                    [a["documento_generato_file_id"] for a in copie], [mondo["file_id"]],
                )
                raise Annulla
        except Annulla:
            pass

    # 2-bis. Il fallimento passa dallo stesso verbo dell'esito, come
    #    applicazione: tentativi residui → la riga torna in coda per il job e
    #    la bozza resta READY. ⛔ Non torna DRAFT: un secondo «invia» farebbe
    #    partire la mail due volte (W1 del brief).
    def test_il_primo_invio_fallito_lascia_la_bozza_in_invio(self):
        from apps.core.db.email_repository import EmailRepository
        from apps.core.services import email_service
        from apps.core.services.db_error_fields import db_error_code
        from apps.core.services.email_outbox_service import EmailOutboxService
        from apps.core.services.email_service import CANALE_SMTP, EmailDispatchService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                outbox_id = self._bozza(mondo)["bozza"]["id"]

                # Lo SMTP non parte: la sessione non si apre (o la password
                # manca, che e' lo stesso esito registrato).
                with patch.object(EmailDispatchService, "canale_invio", return_value=CANALE_SMTP), \
                     patch.object(email_service.crypto_service, "decrypt", return_value="x"), \
                     patch.object(email_service, "apri_sessione_smtp", side_effect=OSError("rete giu'")):
                    esito = EmailOutboxService().confirm_and_send(outbox_id)

                self.assertEqual(esito["stato"], "READY")
                log = EmailRepository().get_log(esito["email_log_id"])
                self.assertEqual((log["stato"], log["tentativi"]), ("FAILED", 1))
                self.assertLess(log["tentativi"], log["max_tentativi"])

                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    EmailRepository().bozza_conferma(outbox_id)
                self.assertEqual(db_error_code(ctx.exception), "E_EMAIL_NON_BOZZA")
                raise Annulla
        except Annulla:
            pass

    # 3. Lo storico: ogni filtro dichiarato trova la mail spedita.
    def test_lo_storico_trova_la_mail_per_ogni_filtro(self):
        from apps.core.db.email_repository import EmailRepository

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                outbox_id = self._bozza(mondo)["bozza"]["id"]
                log_id = self._spedisci(outbox_id)["email_log_id"]
                repo = EmailRepository()

                filtri = {
                    "controparte": {"soggetto_ruolo_id": mondo["cliente"]},
                    "stampa": {"documento_generato_id": mondo["documento"]},
                    "documento": {
                        "sorgente_tipo_id": mondo["sorgente_tipo_id"],
                        "sorgente_chiave": mondo["preventivo_uid"],
                    },
                    "autore": {"creato_da_user_id": mondo["operatore"]},
                }
                for nome, filtro in filtri.items():
                    with self.subTest(filtro=nome):
                        trovate = {r["id"] for r in repo.list_logs(limit=200, **filtro)[0]}
                        self.assertIn(log_id, trovate)
                raise Annulla
        except Annulla:
            pass

    # 3-ter. La spia degli allegati nella lista (2026-12-21): il conteggio e'
    #        delle righe del TENTATIVO, quelle partite, non della bozza.
    def test_la_lista_conta_gli_allegati_di_ogni_mail(self):
        from apps.core.db.email_repository import EmailRepository
        from apps.core.services.email_outbox_service import EmailOutboxService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                con = self._spedisci(self._bozza(mondo)["bozza"]["id"])["email_log_id"]
                bozza = self._bozza(mondo)["bozza"]
                for allegato in bozza["allegati"]:
                    EmailOutboxService().remove_attachment(allegato["id"])
                senza = self._spedisci(bozza["id"])["email_log_id"]

                for verso in ("asc", "desc"):
                    with self.subTest(ordine=verso):
                        righe = EmailRepository().list_logs(
                            limit=200, creato_da_user_id=mondo["operatore"],
                            order_by="allegati_count", order_dir=verso,
                        )[0]
                        conteggi = {r["id"]: r["allegati_count"] for r in righe}
                        self.assertEqual(conteggi[con], 1)
                        self.assertEqual(conteggi[senza], 0)
                        ordinati = [r["allegati_count"] for r in righe]
                        self.assertEqual(ordinati, sorted(ordinati, reverse=verso == "desc"))
                raise Annulla
        except Annulla:
            pass

    # 9-bis. ⚠️ Presidio di FORMA, dichiarato: il ramo per id non ha qui un
    #    documento che lo attraversi (servirebbe una stampa di un tipo con
    #    `key_selector = 'id'`). Il piano prova nomi di colonna e tipi dei due
    #    letterali; che il ramo per uid trovi la mail lo prova il caso 3.
    def test_i_due_filtri_per_documento_sono_sql_valido(self):
        from apps.core.db import email_repository as modulo

        for nome, letterale, chiave in (
            ("id", modulo._STAMPE_DEL_DOCUMENTO_PER_ID, 1),
            ("uid", modulo._STAMPE_DEL_DOCUMENTO_PER_UID, "00000000-0000-0000-0000-000000000000"),
        ):
            with self.subTest(chiave=nome), connection.cursor() as cur:
                cur.execute(
                    "EXPLAIN SELECT 1 FROM config.email_log el WHERE " + letterale,
                    [1, chiave],
                )
                self.assertTrue(cur.fetchall())

    # 4. L'annullo toglie le righe degli allegati e chiude la bozza.
    def test_annullare_la_bozza_toglie_gli_allegati(self):
        from apps.core.db.email_repository import EmailRepository
        from apps.core.services.email_outbox_service import EmailOutboxService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                outbox_id = self._bozza(mondo)["bozza"]["id"]

                esito = EmailOutboxService().cancel_draft(outbox_id)

                self.assertEqual(esito["stato"], "CANCELLED")
                self.assertEqual(EmailRepository().list_allegati_by_outbox(outbox_id), [])
                raise Annulla
        except Annulla:
            pass

    # 5. Dopo l'invio l'allegato e' storia: il verbo rifiuta di toglierlo.
    def test_dopo_l_invio_l_allegato_non_si_toglie(self):
        from apps.core.services.db_error_fields import db_error_code
        from apps.core.services.email_outbox_service import EmailOutboxService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                bozza = self._bozza(mondo)["bozza"]
                self._spedisci(bozza["id"])

                # ⚠️ Savepoint: il rifiuto interrompe la transazione.
                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    EmailOutboxService().remove_attachment(bozza["allegati"][0]["id"])
                self.assertEqual(db_error_code(ctx.exception), "E_EMAIL_NON_BOZZA")
                raise Annulla
        except Annulla:
            pass

    # 6. La modifica: `destinatari_cc` come `text[]`; una chiave estranea la
    #    rifiuta il verbo.
    def test_modificare_la_bozza_scrive_i_cc_come_array(self):
        from apps.core.services.db_error_fields import db_error_code
        from apps.core.services.email_outbox_service import EmailOutboxService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                outbox_id = self._bozza(mondo)["bozza"]["id"]

                EmailOutboxService().update_draft(
                    outbox_id, oggetto="Offerta rivista",
                    destinatari_cc=["uno@esempio.test", "due@esempio.test"],
                )
                cur.execute(
                    "SELECT oggetto, destinatari_cc FROM config.email_outbox WHERE id = %s",
                    [outbox_id],
                )
                self.assertEqual(
                    cur.fetchone(),
                    ("Offerta rivista", ["uno@esempio.test", "due@esempio.test"]),
                )

                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    EmailOutboxService().update_draft(outbox_id, stato="SENT")
                self.assertEqual(db_error_code(ctx.exception), "E_CAMPO_NON_AMMESSO")
                raise Annulla
        except Annulla:
            pass

    # 6-bis. L'ambito in composizione (D-36 … D-39): la chiave arriva al verbo,
    #    e l'ambito VERO e' quello della bozza riletta. ⚠️ Prova la giuntura: le
    #    regole (solo l'autore, chi non ha un reparto resta OPERATORE, l'account
    #    segue) le prova il pgTAP `config/test-email-bozza-ambito-v1`, che il
    #    reparto se lo costruisce.
    def test_l_ambito_si_cambia_dalla_patch_e_si_rilegge(self):
        from apps.core.services.db_error_fields import db_error_code
        from apps.core.services.email_outbox_service import EmailOutboxService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                outbox_id = self._bozza(mondo)["bozza"]["id"]

                bozza = EmailOutboxService().update_draft(outbox_id, ambito="REPARTO")

                cur.execute(
                    "SELECT ambito, unita_organizzativa_id FROM config.email_outbox WHERE id = %s",
                    [outbox_id],
                )
                ambito, reparto = cur.fetchone()
                self.assertEqual((bozza["ambito"], bozza["unita_organizzativa_id"]), (ambito, reparto))
                # Di reparto col reparto, personale senza: mai a meta' (D-37).
                self.assertIn((ambito, reparto is not None), {("REPARTO", True), ("OPERATORE", False)})

                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    EmailOutboxService().update_draft(outbox_id, ambito="SISTEMA")
                self.assertEqual(db_error_code(ctx.exception), "E_EMAIL_BOZZA_AMBITO_NON_AMMESSO")

                # `AZIENDA` e' un ambito vero, ma non di una persona: nessuna
                # delle tre porte della bozza lo concede a chi non e' il processo.
                servizio = EmailOutboxService()
                porte = {
                    "modifica": lambda: servizio.update_draft(outbox_id, ambito="AZIENDA"),
                    "stampa": lambda: servizio.da_documento(
                        documento_generato_id=mondo["documento"], ambito="AZIENDA", operatore="Operatore di prova",
                    ),
                    "template": lambda: servizio.prepare_draft(
                        codice_template="INVIO_DOCUMENTO", destinatario="a@example.invalid", variabili={},
                        ambito="AZIENDA", emittente_fiscale_id=mondo["emittente"],
                    ),
                }
                for nome, porta in porte.items():
                    with self.subTest(porta=nome):
                        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                            porta()
                        self.assertEqual(db_error_code(ctx.exception), "E_EMAIL_BOZZA_AMBITO_NON_AMMESSO")
                raise Annulla
        except Annulla:
            pass

    # 7. Il formato lo giudica il DB; il file scritto prima si toglie.
    def test_un_formato_non_ammesso_e_rifiutato_e_il_file_tolto(self):
        from apps.core.services.db_error_fields import db_error_code
        from apps.core.services.email_outbox_service import EmailOutboxService

        with tempfile.TemporaryDirectory() as radice, override_settings(EMAIL_ATTACHMENTS_ROOT=radice):
            try:
                with transaction.atomic(), connection.cursor() as cur:
                    mondo = self._costruisci(cur)
                    outbox_id = self._bozza(mondo)["bozza"]["id"]

                    with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                        EmailOutboxService().add_attachment(
                            outbox_id, "script.exe", b"MZ", "application/x-msdownload",
                        )
                    self.assertEqual(db_error_code(ctx.exception), "E_EMAIL_FORMATO_NON_AMMESSO")
                    rimasti = [f for _, _, files in os.walk(radice) for f in files]
                    self.assertEqual(rimasti, [], "il file rifiutato e' rimasto sul disco")
                    raise Annulla
            except Annulla:
                pass

    # 8. Senza l'azione `invia_email` la bozza non nasce: lo dice il verbo.
    def test_senza_invia_email_la_bozza_non_nasce(self):
        from apps.core.services.db_error_fields import db_error_code

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)
                cur.execute(
                    "SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email BE senza azione')"
                )
                senza = cur.fetchone()[0]
                cur.execute(
                    "SELECT dbops.fn_pgtap_sposta_scope_operatore(%s, %s)",
                    [senza, mondo["emittente"]],
                )
                apri_contesto_su(cur, senza)

                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    self._bozza(mondo)
                self.assertEqual(db_error_code(ctx.exception), "E_PERMESSO_NEGATO")
                raise Annulla
        except Annulla:
            pass

    # 9. La capability della lista delle stampe: motivo NULL sulla stampa
    #    col file.
    def test_la_lista_delle_stampe_dice_se_si_puo_spedire(self):
        from apps.documenti.db.documenti_repository import DocumentiRepository

        try:
            with transaction.atomic(), connection.cursor() as cur:
                mondo = self._costruisci(cur)

                righe, _ = DocumentiRepository().list_documenti_per_sorgente(
                    sorgente_tipo_id=mondo["sorgente_tipo_id"], sorgente_id=None,
                    sorgente_uid=mondo["preventivo_uid"], sorgente_riga=None,
                    emittente_ids_scope=None, limit=20, offset=0,
                )
                riga = next(r for r in righe if r["id"] == mondo["documento"])
                self.assertIn("invia_email_blocco_reason", riga)
                self.assertIsNone(riga["invia_email_blocco_reason"])
                self.assertIsNone(riga["invia_email_blocco_reason_key"])
                self.assertNotIn("_pos", riga)
                raise Annulla
        except Annulla:
            pass


class EmailLogDelCollegaDbTests(unittest.TestCase):
    def setUp(self):
        richiedi_db_provvisto(
            "script.fn_scope_email_ambito(integer,character varying,bigint,integer,integer,text)"
        )
        # ⛔ Un no-leak provato da un ruolo che salta la RLS non prova niente.
        from apps.core.tests.db_e2e import richiedi_ruolo_soggetto_a_rls

        richiedi_ruolo_soggetto_a_rls("config.email_log")

    # Scopo: scrive una mail OPERATORE come `autore`, attraverso la policy.
    def _mail_di(self, cur, autore: int, emittente: int, oggetto: str) -> int:
        apri_contesto_su(cur, autore)
        cur.execute(
            """
            INSERT INTO config.email_log
                   (destinatario, oggetto, stato, ambito, emittente_fiscale_id, creato_da_user_id)
            VALUES ('x@esempio.test', %s, 'SENT', 'OPERATORE', %s, %s)
            RETURNING id
            """,
            [oggetto, emittente, autore],
        )
        return cur.fetchone()[0]

    # 10. Stesso emittente, due autori: ciascuno vede solo la sua.
    def test_la_lista_del_log_non_mostra_la_mail_del_collega(self):
        from apps.core.db.email_repository import EmailRepository

        try:
            with transaction.atomic(), connection.cursor() as cur:
                # ⚠️ Ogni builder in un'istruzione sua: scrive una saga.
                cur.execute("SELECT emittente_fiscale_id FROM dbops.fn_pgtap_crea_emittente()")
                emittente = cur.fetchone()[0]
                cur.execute("SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email io')")
                io = cur.fetchone()[0]
                cur.execute("SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('email collega')")
                collega = cur.fetchone()[0]
                # Lo scope lo cambia solo un SUPER_ADMIN (giro 10 di
                # brief-db-porte-aperte-dalla-sola-guc §10): il builder ne
                # costruisce uno, chiama il verbo e rimette il contesto.
                for operatore in (io, collega):
                    cur.execute(
                        "SELECT dbops.fn_pgtap_sposta_scope_operatore(%s, %s)",
                        [operatore, emittente],
                    )
                mia = self._mail_di(cur, io, emittente, "mail mia")
                sua = self._mail_di(cur, collega, emittente, "mail del collega")

                apri_contesto_su(cur, io)
                visti = {r["id"] for r in EmailRepository().list_logs(limit=200)[0]}

                self.assertIn(mia, visti)
                self.assertNotIn(
                    sua, visti,
                    "la lista del log mostra la mail OPERATORE di un collega dello "
                    "stesso emittente: aperta a ogni operatore, sarebbe una fuga",
                )
                raise Annulla
        except Annulla:
            pass
