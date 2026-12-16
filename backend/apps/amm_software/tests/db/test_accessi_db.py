# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'area «Accessi» sul DB vero (brief-db-be-fe-area-accessi): la
#        partizione delle credenziali fra i tre tab, le due liste nuove con
#        OGNI filtro e OGNI chiave d'ordinamento attraversati, lo stato della
#        credenziale, blocco e sblocco coi verbi veri, l'eliminazione col verbo
#        vero (brief-db-elimina-credenziale-senza-veste) e la porta degli
#        operatori chiusa a chi operatore non e'.
# Note: in transazione annullata. I casi si COSTRUISCONO (operatore, cliente
#       con la veste CLIENTE, credenziale senza vesti): i dati di oggi non decidono
#       niente. Il contesto e' quello di un SUPER_ADMIN costruito, perche' i
#       verbi del blocco lo pretendono (`fn_guard_super_admin`).
# ------------------------------------------------------------

"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_ogni_credenziale_sta_in_un_tab_solo
2. test_altri_accessi_ogni_filtro_e_ogni_ordinamento
3. test_accessi_sistema_ogni_filtro_e_ogni_ordinamento
4. test_gli_stati_del_filtro_sono_quelli_del_db
5. test_blocca_e_sblocca_coi_verbi_veri
6. test_il_blocco_vuole_il_motivo
7. test_la_porta_operatori_non_apre_altre_categorie
8. test_lo_stato_della_veste_della_scheda_cliente_viene_dal_db — due referenti, uno fuori porta
9. test_la_credenziale_di_sistema_non_si_blocca
10. test_la_capability_dell_eliminazione_viene_dalla_check
11. test_elimina_la_credenziale_senza_vesti
12. test_la_credenziale_con_vesti_non_si_elimina
13. test_la_credenziale_con_storia_non_si_elimina
14. test_il_filtro_sulla_veste_trova_le_vesti_della_riga
15. test_la_pagina_paga_le_sole_righe_mostrate

⭐ 10, 11 e 13 provano DUE MONDI, come il pgTAP `test-elimina-credenziale-v1`:
dove le FK del ponte django esistono (dbdev) il verbo elimina; dove non ci sono
(CI: Liquibase prima di `manage.py migrate`) la check e' fail-closed e il verbo
rifiuta con `E_CREDENZIALE_STORIA_NON_VERIFICABILE`. Nessun ramo e' saltato.
"""

from __future__ import annotations

import re
import unittest
from unittest.mock import patch

from django.db import DatabaseError, connection, transaction

from apps.amm_software.db.accessi_repository import (
    ACCESSI_ALTRI_ORDER_COLUMNS,
    ACCESSI_SISTEMA_ORDER_COLUMNS,
    STATI_ACCESSO,
    AccessiRepository,
)
from apps.amm_software.db.amm_software_repository import AmmSoftwareRepository
from apps.amm_software.services.accessi_service import _RUOLI_FILTRABILI, AccessiService
from apps.amm_software.services.amm_software_service import AmmSoftwareService
from apps.core.db import _helpers as _helpers_mod
from apps.core.services.db_error_fields import structured_db_error_code
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_super_admin_costruito,
    apri_transazione_annullata,
    crea_veste_cliente,
    richiedi_db_provvisto,
)
from apps.core.tests._helpers.parametro_di_prova import crea_parametro_di_prova
from apps.portale.db.portale_repository import PortaleRepository


class AccessiDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: Costruisce i tre casi di persona e apre il contesto di un
    #        SUPER_ADMIN costruito. ⚠️ I builder PRIMA del contesto, e ognuno
    #        in un'istruzione sua (scrivono una saga).
    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.cur = connection.cursor()
        self.addCleanup(self.cur.close)
        cur = self.cur
        cur.execute("SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano('accessi operatore')")
        self.operatore = cur.fetchone()[0]
        self.cliente = self._credenziale("accessi_solo_cliente")
        self.nuda = self._credenziale("accessi_senza_vesti")
        cur.execute("SELECT m.auth_user_id FROM dbops.fn_pgtap_crea_emittente_operatore() m")
        self.macchina = cur.fetchone()[0]
        # ⭐ Dal 2026-12-04 la veste del cliente e' CLIENTE, per azienda: il BB
        #    `crea_veste_cliente` (il mondo apre il contesto sul suo operatore).
        #    Un PRIVATO: chi entra per una societa' ha l'obbligo del secondo
        #    fattore, e il filtro sull'obbligo vuole qui chi non ce l'ha.
        veste = crea_veste_cliente(cur, self.cliente, etichetta="Cliente accessi", privato=True)
        self.azienda, self.azienda_codice, self.ruolo_cliente = veste.azienda, veste.azienda_codice, veste.ruolo_cliente
        self.admin = apri_super_admin_costruito(cur, etichetta="accessi admin")

    # Scopo: Il mondo in cui gira il test: la FK di `identita_digitali` verso
    #        `django.auth_user` c'e'? E' la stessa domanda della check (D-4).
    def _ponte_django(self) -> bool:
        self.cur.execute(
            "SELECT EXISTS (SELECT 1 FROM pg_constraint c WHERE c.contype = 'f' "
            "AND c.conrelid = 'anagrafiche.identita_digitali'::regclass "
            "AND c.confrelid = to_regclass('django.auth_user'))"
        )
        return self.cur.fetchone()[0]

    # Scopo: Le righe di «Altri accessi» di UNA credenziale costruita dal test,
    #        cercata per username: `{auth_user_id: riga}`.
    # ⚠️ Non la prima pagina della lista intera: con piu' credenziali ALTRO
    #    della pagina la riga cercata sta oltre, e un `assertNotIn` passerebbe
    #    a vuoto — verde per sottrazione.
    def _righe_altri(self, username: str) -> dict[int, dict]:
        righe, _ = AccessiRepository().list_accessi_altri(search=username, limit=200, offset=0)
        return {r["auth_user_id"]: r for r in righe}

    def _credenziale(self, username: str) -> int:
        self.cur.execute(
            "INSERT INTO auth_user (username, password, is_superuser, first_name, last_name, "
            "email, is_staff, is_active, date_joined) "
            "VALUES (%s, '!', false, '', '', '', false, true, now()) RETURNING id",
            [username],
        )
        return self.cur.fetchone()[0]

    def test_ogni_credenziale_sta_in_un_tab_solo(self):
        repo = AmmSoftwareRepository()
        self.assertEqual(repo.get_categoria_accesso(self.operatore), "OPERATORE")
        self.assertEqual(repo.get_categoria_accesso(self.cliente), "ALTRO")
        self.assertEqual(repo.get_categoria_accesso(self.nuda), "ALTRO")

        operatori, _ = repo.list_operatori(limit=200)
        altri, _ = AccessiRepository().list_accessi_altri(limit=200, offset=0)
        id_operatori = {r["auth_user_id"] for r in operatori}
        id_altri = {r["auth_user_id"] for r in altri}
        self.assertIn(self.operatore, id_operatori)
        self.assertNotIn(self.operatore, id_altri)
        self.assertIn(self.cliente, id_altri)
        self.assertNotIn(self.cliente, id_operatori)

        nuda = next(r for r in altri if r["auth_user_id"] == self.nuda)
        self.assertIs(nuda["nessun_accesso"], True)
        self.assertEqual(nuda["stato_accesso"], "NESSUNO")
        self.assertEqual(nuda["vesti"], [])
        cliente = next(r for r in altri if r["auth_user_id"] == self.cliente)
        # `vesti` arriva DECODIFICATO: una lista, non la stringa del driver.
        self.assertIsInstance(cliente["vesti"], list)
        self.assertEqual([v["ruolo_applicativo"] for v in cliente["vesti"]], ["CLIENTE"])
        self.assertEqual(cliente["vesti"][0]["stato"], "ATTIVO")
        # L'azienda della veste (dal 2026-12-04): la chiave e il codice.
        self.assertEqual(cliente["vesti"][0]["emittente_soggetto_ruolo_id"], self.azienda)
        self.assertEqual(cliente["vesti"][0]["azienda"], self.azienda_codice)

    # Scopo: Ogni filtro e ogni chiave d'ordinamento si eseguono sul DB vero
    #        (una colonna sbagliata e' un 500, non un errore educato), e i
    #        filtri tengono dentro e fuori i casi costruiti.
    def test_altri_accessi_ogni_filtro_e_ogni_ordinamento(self):
        repo = AccessiRepository()
        for chiave in ACCESSI_ALTRI_ORDER_COLUMNS:
            for verso in ("asc", "desc"):
                with self.subTest(order_by=chiave, order_dir=verso):
                    repo.list_accessi_altri(limit=5, offset=0, order_by=chiave, order_dir=verso)

        def ids(**filtri) -> set[int]:
            righe, _ = repo.list_accessi_altri(limit=200, offset=0, **filtri)
            return {r["auth_user_id"] for r in righe}

        self.assertIn(self.cliente, ids(ruolo_applicativo="CLIENTE"))
        self.assertNotIn(self.nuda, ids(ruolo_applicativo="CLIENTE"))
        self.assertIn(self.nuda, ids(nessun_accesso=True))
        self.assertNotIn(self.cliente, ids(nessun_accesso=True))
        self.assertIn(self.nuda, ids(stato_accesso="NESSUNO"))
        self.assertIn(self.cliente, ids(stato_accesso="ATTIVO"))
        self.assertIn(self.cliente, ids(secondo_fattore_stato="ASSENTE"))
        self.assertIn(self.cliente, ids(secondo_fattore_obbligatorio=False))
        self.assertIn(self.cliente, ids(bloccata=False))
        self.assertIn(self.cliente, ids(search="accessi_solo_cliente"))
        self.assertNotIn(self.nuda, ids(search="accessi_solo_cliente"))

    # Scopo: Il filtro legge `vesti_elenco` e la riga mostra `vesti`: per ogni
    #        ruolo filtrabile le credenziali trovate sono quelle che fra le loro
    #        `vesti` hanno quel ruolo. Il caso che li distingue e' costruito: una
    #        credenziale con DUE ruoli, di cui uno spento, che deve uscire da
    #        tutti e due i filtri (un confronto col testo intero la perderebbe).
    def test_il_filtro_sulla_veste_trova_le_vesti_della_riga(self):
        self.cur.execute(
            "SELECT dbops.fn_pgtap_crea_soggetto_ruolo(dbops.fn_pgtap_crea_soggetto_pg('accessi due vesti'), 'FO')"
        )
        ruolo_fornitore = self.cur.fetchone()[0]
        self.cur.execute(
            "SELECT dbops.fn_pgtap_crea_veste(%s, %s, 'FORNITORE_PORTALE', NULL, false)",
            [self.cliente, ruolo_fornitore],
        )
        self.assertEqual(
            self._righe_altri("accessi_solo_cliente")[self.cliente]["vesti_elenco"], "CLIENTE, FORNITORE_PORTALE",
        )
        for ruolo in _RUOLI_FILTRABILI:
            with self.subTest(ruolo=ruolo):
                self.cur.execute(
                    "SELECT v.auth_user_id FROM anagrafiche.vw_accessi_altri v WHERE v.vesti @> "
                    "jsonb_build_array(jsonb_build_object('ruolo_applicativo', %s::text))",
                    [ruolo],
                )
                attese = {r[0] for r in self.cur.fetchall()}
                # Una pagina sola non basta: si legge fino in fondo.
                trovate: set[int] = set()
                while True:
                    righe, totale = AccessiRepository().list_accessi_altri(
                        ruolo_applicativo=ruolo, limit=200, offset=len(trovate),
                    )
                    trovate |= {r["auth_user_id"] for r in righe}
                    if not righe or len(trovate) >= totale:
                        break
                self.assertEqual(trovate, attese)
                self.assertNotIn(self.nuda, trovate)
                if ruolo in ("CLIENTE", "FORNITORE_PORTALE"):
                    self.assertIn(self.cliente, trovate)

    # Scopo: ⭐ La check dell'eliminazione e le vesti si calcolano per le righe
    #        MOSTRATE, non per quelle che la `COUNT(*) OVER ()` conta: senza
    #        filtri e col filtro sulla veste (che su `v.vesti` le farebbe
    #        comporre tutte). Si leggono i giri del piano e non i tempi.
    def test_la_pagina_paga_le_sole_righe_mostrate(self):
        for n in range(3):
            self.cur.execute(
                "SELECT dbops.fn_pgtap_crea_veste(%s, %s, 'CLIENTE', %s, true)",
                [self._credenziale(f"accessi_pagina_{n}"), self.ruolo_cliente, self.azienda],
            )

        def _nodi(nodo):
            yield nodo
            for figlio in nodo.get("Plans", []):
                yield from _nodi(figlio)

        def _piano(**filtri):
            catturata: dict = {}

            def _cattura(data_sql, params, **_kw):
                catturata["sql"], catturata["params"] = data_sql, params
                return [], 0

            with patch.object(_helpers_mod, "fetch_paged_with_total", _cattura):
                AccessiRepository().list_accessi_altri(limit=2, offset=0, **filtri)
            self.cur.execute(
                "EXPLAIN (ANALYZE, VERBOSE, TIMING OFF, BUFFERS OFF, FORMAT JSON) " + catturata["sql"],
                catturata["params"],
            )
            return list(_nodi(self.cur.fetchone()[0][0]["Plan"]))

        for filtri in ({}, {"ruolo_applicativo": "CLIENTE"}):
            nodi = _piano(**filtri)
            finestra = next(n for n in nodi if n["Node Type"] == "WindowAgg")
            self.assertGreaterEqual(finestra["Actual Rows"], 4, "la lista non ha piu' righe della pagina")
            for funzione in ("fn_check_credenziale_eliminabile(", "fn_veste_utilizzabile("):
                with self.subTest(filtri=filtri, funzione=funzione):
                    giri = {
                        n["Actual Loops"] for n in nodi
                        if funzione in str({k: v for k, v in n.items() if k != "Plans"})
                    }
                    self.assertEqual(giri, {2})

    def test_accessi_sistema_ogni_filtro_e_ogni_ordinamento(self):
        repo = AccessiRepository()
        for chiave in ACCESSI_SISTEMA_ORDER_COLUMNS:
            for verso in ("asc", "desc"):
                with self.subTest(order_by=chiave, order_dir=verso):
                    repo.list_accessi_sistema(limit=5, offset=0, order_by=chiave, order_dir=verso)
        for filtri in ({"tipo": "PROCESSO"}, {"tipo": "API_CLIENT"}, {"emittente_fiscale_id": 1},
                       {"identita_attiva": True}, {"bloccata": False}, {"search": "draina"}):
            with self.subTest(**filtri):
                righe, _ = repo.list_accessi_sistema(limit=5, offset=0, **filtri)
                # Nessuna persona costruita qui e' una macchina.
                self.assertFalse({self.operatore, self.cliente, self.nuda} & {r["auth_user_id"] for r in righe})

    # Scopo: Il vocabolario del filtro `stato_accesso` e' uno specchio del DB,
    #        letto dalle DUE sedi che lo producono: ogni stato e' uno stato di
    #        `script.fn_stato_veste` (NESSUNO a parte: lo dichiara la vista) E
    #        un valore che `vw_accessi_altri.stato_accesso` sa dare, perche' il
    #        filtro legge quella colonna. Uno stato che la vista non produce e'
    #        un filtro che risponde sempre la lista vuota, senza errore.
    # ⚠️ Fino al 2026-11-26 si guardava solo il corpo della funzione, e il
    #    presidio non vedeva che l'aggregato della vista non conosce
    #    `REVOCATA` (brief-db-accessi-area-clienti §4.2, R-3b-1).
    def test_gli_stati_del_filtro_sono_quelli_del_db(self):
        # ⚠️ `pg_get_functiondef` e non `prosrc`: una funzione `BEGIN ATOMIC`
        #    ha il corpo gia' analizzato, e `prosrc` e' vuoto.
        self.cur.execute("SELECT pg_get_functiondef('script.fn_stato_veste(bigint)'::regprocedure)")
        corpo = self.cur.fetchone()[0]
        self.cur.execute("SELECT pg_get_viewdef('anagrafiche.vw_accessi_altri'::regclass)")
        vista = self.cur.fetchone()[0]
        for stato in STATI_ACCESSO:
            with self.subTest(stato=stato):
                if stato != "NESSUNO":
                    self.assertIn(f"'{stato}'", corpo)
                self.assertIn(f"'{stato}'", vista)

    # Scopo: Il verso opposto: ogni stato che `script.fn_stato_veste` sa dare
    #        sta nel filtro. L'aggregato della vista li porta tutti (dal
    #        2026-11-27 anche `REVOCATA`, D-3c-2 di brief-db-accessi-area-clienti
    #        §5.3), quindi uno stato nuovo della funzione fuori dal filtro e' un
    #        400 su una lista che quello stato lo mostra.
    # ⚠️ Gli stati si leggono dai rami del `CASE` della funzione (`THEN` /
    #    `ELSE '<stato>'::text`), non da un elenco scritto qui: un elenco nel
    #    test proverebbe se stesso. Un corpo senza rami e' un rosso, non un
    #    insieme vuoto che rende verde il confronto.
    def test_ogni_stato_della_veste_entra_nel_filtro(self):
        self.cur.execute("SELECT pg_get_functiondef('script.fn_stato_veste(bigint)'::regprocedure)")
        corpo = self.cur.fetchone()[0]
        stati_veste = set(re.findall(r"(?:THEN|ELSE)\s+'([A-Z_]+)'::text", corpo))
        self.assertTrue(stati_veste, "nessun ramo letto dal corpo di script.fn_stato_veste")
        self.assertEqual(stati_veste | {"NESSUNO"}, set(STATI_ACCESSO))

    def test_blocca_e_sblocca_coi_verbi_veri(self):
        servizio = AccessiService()
        prima = servizio.get_credenziale(self.cliente)
        self.assertIs(prima["bloccata"], False)
        self.assertIs(prima["can_block"], True)

        dopo = servizio.blocca_credenziale(self.cliente, "prova del test")
        self.assertIs(dopo["bloccata"], True)
        self.assertEqual(dopo["motivo_blocco"], "prova del test")
        self.cur.execute("SELECT username FROM auth_user WHERE id = %s", [self.admin])
        self.assertEqual(dopo["bloccata_da"], self.cur.fetchone()[0])
        altri, _ = AccessiRepository().list_accessi_altri(limit=200, offset=0, bloccata=True)
        self.assertIn(self.cliente, {r["auth_user_id"] for r in altri})

        sbloccata = servizio.sblocca_credenziale(self.cliente)
        self.assertIs(sbloccata["bloccata"], False)
        self.assertIsNone(sbloccata["motivo_blocco"])

    # Scopo: La capability del blocco e il rifiuto del verbo vengono dalla
    #        stessa check del DB (`fn_check_credenziale_bloccabile`): su una
    #        credenziale di sistema «Blocca» e' spento col motivo del DB, e il
    #        verbo rifiuta con lo stesso. Lo sblocco resta aperto (l'uscita).
    def test_la_credenziale_di_sistema_non_si_blocca(self):
        servizio = AccessiService()
        cred = servizio.get_credenziale(self.macchina)
        self.assertEqual(cred["categoria"], "SISTEMA")
        self.assertIs(cred["can_block"], False)
        self.assertEqual(cred["block_reason"], "CREDENZIALE_DI_SISTEMA")
        self.assertEqual(
            cred["block_reason_key"], "amministrazione.accessi.blocca_reason.credenziale_di_sistema",
        )

        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            servizio.blocca_credenziale(self.macchina, "chiave sospetta")
        self.assertEqual(structured_db_error_code(ctx.exception), "E_CREDENZIALE_DI_SISTEMA")
        self.assertIs(servizio.get_credenziale(self.macchina)["bloccata"], False)

        self.assertIs(servizio.sblocca_credenziale(self.macchina)["bloccata"], False)

    # Scopo: La capability dell'eliminazione, sulla riga di lista e sul
    #        dettaglio, e' il primo motivo di `fn_check_credenziale_eliminabile`:
    #        una veste (anche accesa) la spegne con CON_VESTI; la credenziale
    #        senza vesti si elimina dove il ponte c'e', ed e' fail-closed dove
    #        manca.
    def test_la_capability_dell_eliminazione_viene_dalla_check(self):
        servizio = AccessiService()
        for fonte, cliente, nuda in (
            ("lista", self._righe_altri("accessi_solo_cliente")[self.cliente],
             self._righe_altri("accessi_senza_vesti")[self.nuda]),
            ("dettaglio", servizio.get_credenziale(self.cliente), servizio.get_credenziale(self.nuda)),
        ):
            with self.subTest(fonte=fonte):
                self.assertIs(cliente["can_delete"], False)
                self.assertEqual(cliente["delete_reason"], "CON_VESTI")
                self.assertEqual(cliente["delete_reason_key"], "amministrazione.accessi.elimina_reason.con_vesti")
                # Il dettaglio arriva DECODIFICATO: un oggetto, non la stringa del driver.
                self.assertIsInstance(cliente["delete_dettaglio"], dict)
                if self._ponte_django():
                    self.assertIs(nuda["can_delete"], True)
                    self.assertIsNone(nuda["delete_reason"])
                    self.assertIsNone(nuda["delete_dettaglio"])
                else:
                    self.assertIs(nuda["can_delete"], False)
                    self.assertEqual(nuda["delete_reason"], "STORIA_NON_VERIFICABILE")

    # Scopo: Il verbo vero: col ponte la credenziale senza vesti se ne va,
    #        esce dalla lista e lascia la traccia (chi l'ha eliminata, e il suo
    #        username); senza il ponte rifiuta e la credenziale resta.
    def test_elimina_la_credenziale_senza_vesti(self):
        servizio = AccessiService()
        if not self._ponte_django():
            with self.assertRaises(DatabaseError) as ctx:
                servizio.elimina_credenziale(self.nuda)
            self.assertEqual(structured_db_error_code(ctx.exception), "E_CREDENZIALE_STORIA_NON_VERIFICABILE")
            self.assertEqual(servizio.get_credenziale(self.nuda)["auth_user_id"], self.nuda)
            return

        # La stessa ricerca la trova PRIMA: l'`assertNotIn` sotto non e' a vuoto.
        self.assertIn(self.nuda, self._righe_altri("accessi_senza_vesti"))
        self.assertEqual(servizio.elimina_credenziale(self.nuda), {"status": "ok", "auth_user_id": self.nuda})
        self.assertIsNone(AccessiRepository().get_credenziale(self.nuda))
        self.assertNotIn(self.nuda, self._righe_altri("accessi_senza_vesti"))
        self.cur.execute(
            "SELECT username, eliminata_da FROM config.credenziali_eliminate WHERE auth_user_id = %s",
            [self.nuda],
        )
        self.assertEqual(self.cur.fetchall(), [("accessi_senza_vesti", self.admin)])

    # Scopo: Una veste, accesa o spenta, ferma l'eliminazione col codice del
    #        primo motivo, in ogni mondo (le vesti si guardano per prime).
    def test_la_credenziale_con_vesti_non_si_elimina(self):
        self.cur.execute(
            "SELECT dbops.fn_pgtap_imposta_veste(id, '{\"attivo\": false}'::jsonb)"
            "  FROM anagrafiche.identita_digitali WHERE auth_user_id = %s",
            [self.cliente],
        )
        with self.assertRaises(DatabaseError) as ctx:
            AccessiService().elimina_credenziale(self.cliente)
        self.assertEqual(structured_db_error_code(ctx.exception), "E_CREDENZIALE_CON_VESTI")
        self.assertEqual(AccessiService().get_credenziale(self.cliente)["auth_user_id"], self.cliente)

    # Scopo: Una credenziale senza vesti ma con una storia (un override di
    #        parametro a suo nome, FK NO ACTION) non si elimina, e il rifiuto
    #        nomina la tabella; senza il ponte e' il fail-closed.
    def test_la_credenziale_con_storia_non_si_elimina(self):
        # Il parametro si costruisce: quello col primo id del seed vale per
        # tutti, e il guard ne rifiuta l'override (brief-db-parametri-senza-override).
        param_id, _ = crea_parametro_di_prova(self.cur, codice="ZZ_TEST_ACCESSI_STORIA")
        self.cur.execute(
            "INSERT INTO config.parameter_overrides (parameter_id, overridden_value, django_user_id) "
            "VALUES (%s, 'test accessi', %s)",
            [param_id, self.nuda],
        )
        ponte = self._ponte_django()
        cred = AccessiService().get_credenziale(self.nuda)
        self.assertIs(cred["can_delete"], False)
        if ponte:
            self.assertEqual(cred["delete_reason"], "CON_STORIA")
            self.assertIn("config.parameter_overrides", cred["delete_dettaglio"]["dove"])

        with self.assertRaises(DatabaseError) as ctx:
            AccessiService().elimina_credenziale(self.nuda)
        if ponte:
            self.assertEqual(structured_db_error_code(ctx.exception), "E_CREDENZIALE_CON_STORIA")
            self.assertIn("config.parameter_overrides", str(ctx.exception))
        else:
            self.assertEqual(structured_db_error_code(ctx.exception), "E_CREDENZIALE_STORIA_NON_VERIFICABILE")
        self.assertEqual(AccessiService().get_credenziale(self.nuda)["auth_user_id"], self.nuda)

    def test_il_blocco_vuole_il_motivo(self):
        with self.assertRaises(DatabaseError) as ctx:
            AccessiService().blocca_credenziale(self.cliente, None)
        self.assertEqual(structured_db_error_code(ctx.exception), "E_CREDENZIALE_MOTIVO_OBBLIGATORIO")

    # Scopo: Le rotte `/operatori/<id>/` valgono per la categoria OPERATORE:
    #        un cliente o una credenziale senza vesti rispondono 404,
    #        e niente si scrive sulle loro vesti.
    def test_la_porta_operatori_non_apre_altre_categorie(self):
        servizio = AmmSoftwareService()
        self.assertEqual(servizio.get_operatore(self.operatore)["auth_user_id"], self.operatore)
        for uid in (self.cliente, self.nuda):
            with self.subTest(auth_user_id=uid), self.assertRaises(ServiceError) as ctx:
                servizio.disabilita_operatore(uid)
            self.assertEqual(ctx.exception.code, "E_AMM_OPERATORE_NOT_FOUND")
        self.cur.execute(
            "SELECT attivo FROM anagrafiche.identita_digitali WHERE auth_user_id = %s", [self.cliente],
        )
        self.assertEqual(self.cur.fetchall(), [(True,)])

    # Scopo: La scheda del cliente legge i REFERENTI dal DB (giro 4 del
    #        brief-db-accessi-area-clienti, D-M7): due vesti accese dello stesso
    #        tipo sullo stesso cliente, una per persona, ognuna col suo stato e
    #        con `utilizzabile`. Il secondo referente e' accesa ma valida da
    #        domani: `ATTIVO` e fuori porta (D-G3-1). Il caso si costruisce.
    def test_lo_stato_della_veste_della_scheda_cliente_viene_dal_db(self):
        secondo = self._credenziale("accessi_secondo_referente")
        self.cur.execute(
            "SELECT dbops.fn_pgtap_crea_veste(%s, %s, 'CLIENTE', %s, true)",
            [secondo, self.ruolo_cliente, self.azienda],
        )
        veste_secondo = self.cur.fetchone()[0]
        self.cur.execute(
            "SELECT dbops.fn_pgtap_imposta_veste(%s, jsonb_build_object("
            "'valido_dal', script.fn_data_operativa() + 1))",
            [veste_secondo],
        )
        repo = PortaleRepository()

        referenti = repo.list_referenti(self.ruolo_cliente, "CLIENTE")
        self.assertEqual([v["auth_user_id"] for v in referenti], [self.cliente, secondo])
        self.assertEqual([v["stato"] for v in referenti], ["ATTIVO", "ATTIVO"])
        self.assertEqual([v["utilizzabile"] for v in referenti], [True, False])
        # Ogni voce porta l'azienda della veste (2026-12-04).
        self.assertEqual({v["azienda"] for v in referenti}, {self.azienda_codice})
        self.assertEqual(repo.list_referenti(self.ruolo_cliente, "FORNITORE_PORTALE"), [])

        # Una veste sola, se e' di questo soggetto e di questo tipo.
        sola = repo.list_referenti(self.ruolo_cliente, "CLIENTE", identita_id=veste_secondo)
        self.assertEqual([v["identita_id"] for v in sola], [veste_secondo])
        self.assertEqual(
            repo.list_referenti(self.ruolo_cliente, "FORNITORE_PORTALE", identita_id=veste_secondo), [],
        )

        # La veste di una persona su un'azienda: quella dell'altro referente
        # non si trova, e nemmeno la sua su un'altra azienda.
        self.assertEqual(
            repo.find_veste_credenziale(secondo, self.ruolo_cliente, "CLIENTE", self.azienda)["identita_id"],
            veste_secondo,
        )
        self.assertIsNone(repo.find_veste_credenziale(self.nuda, self.ruolo_cliente, "CLIENTE", self.azienda))
        self.assertIsNone(repo.find_veste_credenziale(secondo, self.ruolo_cliente, "CLIENTE", None))
