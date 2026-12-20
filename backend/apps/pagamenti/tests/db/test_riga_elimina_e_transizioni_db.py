# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Presidi sul DATABASE PROVVISTO per il seguito del collaudo del
#        2026-09-14 (D16/D17/D18): le colonne del blocco «elimina» esistono
#        davvero, la check che le alimenta esiste con la sua firma, i cinque
#        verbi della riga rispondono alle chiamate del service, le due matrici si leggono e ogni stato richiedibile e' raggiungibile.
#        ⭐ E il SECONDO TEMPO in modifica (Q-H, 2026-09-15), provato PER
#        INTERO contro il guard vero: il PATCH di un importo oltre la capienza
#        e' rifiutato «confermabile», e col `forzata` passa.
# Note: ⚠️ I mock non vedono l'SQL: un nome di colonna sbagliato in una
#       LATERAL o in un INSERT e' un 500 sul primo incasso digitato, non un
#       test rosso. Qui si parla col database vero, in transazione ANNULLATA
#       e col contesto operatore (senza, le tabelle sotto RLS rispondono zero
#       righe e sembrano un dato).
#       ⛔ Non si asserisce che `stato_info_key` sia NULL: sarebbe il test che
#       tiene fuori il dato il giorno in cui il seed (brief §4 P-8) arriva.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) ColonneTests.test_la_riga_porta_le_quattro_colonne_del_blocco_elimina
2) ColonneTests.test_anche_la_coda_le_porta
3) ColonneTests.test_la_testata_porta_stato_info_key
4) ColonneTests.test_la_check_esiste_con_la_firma_della_lateral
5) ScrittureTests.test_i_verbi_ci_sono_e_la_scrittura_diretta_no
6) ScrittureTests.test_i_cinque_gesti_dal_service_ai_verbi
7) LettureTests.test_get_riga_e_list_righe_eseguono_con_la_lateral
8) LettureTests.test_ogni_ordinamento_della_coda_esegue_con_la_lateral
9) MatriciTests.test_le_due_matrici_si_leggono_e_hanno_la_forma_attesa
10) MatriciTests.test_ogni_richiedibile_e_raggiungibile_in_matrice
11) MatriciTests.test_il_difetto_del_collaudo_non_e_piu_offerto
12) ModificaSecondoTempoTests.test_il_patch_oltre_la_capienza_e_rifiutato_confermabile
13) ModificaSecondoTempoTests.test_col_secondo_tempo_il_patch_passa_e_resta_scritto
14) ColonneTests.test_la_riga_porta_la_destinazione_leggibile
15) ColonneTests.test_anche_la_coda_porta_la_destinazione_leggibile
16) ColonneTests.test_il_numero_documento_viene_dalla_sede_unica
17) ColonneTests.test_la_testata_porta_l_emittente_e_il_registro
18) ColonneTests.test_il_verbo_accetta_l_emittente
19) NumerazioneSulRegistroTests.test_senza_emittente_la_distinta_e_della_sessione_e_numerata
20) NumerazioneSulRegistroTests.test_con_emittente_esplicito_arriva_com_e_e_riusa
21) SaldoPrimaDiSeTests.test_il_documento_esclude_la_riga_come_la_rata
22) SaldoPrimaDiSeTests.test_un_id_di_esclusione_non_positivo_e_un_guasto_dichiarato
23) LettureTests.test_ogni_ordinamento_delle_righe_della_distinta_esegue_con_la_lateral
24) LettureTests.test_la_lista_dice_lo_stesso_motivo_della_firma_per_id
25) LettureTests.test_la_check_della_coda_sta_sopra_la_window
26) ScrittureTests.test_un_importo_non_valido_dice_quale_campo_e_perche
27) NumerazioneSulRegistroTests.test_sul_centro_interno_la_distinta_a_mano_non_nasce
"""

from __future__ import annotations

import re
import unittest
from unittest.mock import patch
from decimal import Decimal

from django.db import DatabaseError, connection, transaction

from apps.core.db import _helpers as _helpers_mod
from apps.core.db.dbops_repository import DbopsRepository
from apps.core.services.fuso_aziendale import oggi_aziendale
from apps.core.services.db_error_fields import structured_db_error_code
from apps.core.services.error_manager import ServiceError
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.core.tests.db_e2e import ContestoSu, apri_contesto_operatore, esegui_fixture, richiedi_db_provvisto
from apps.pagamenti.db import pagamenti_repository as repo_mod
from apps.pagamenti.db.pagamenti_repository import (
    DISTINTA_RIGHE_SORT_COLUMNS,
    RIGHE_SORT_COLUMNS,
    PagamentiRepository,
)
from apps.pagamenti.services import pagamenti_service, saldi_service

_COLONNE_ELIMINA = (
    "elimina_blocco_reason",
    "elimina_blocco_reason_key",
    "elimina_blocco_dettaglio",
    "can_eliminare",
)

# ⭐ La destinazione LEGGIBILE (D19-b, 2026-09-17): il documento e la rata con
#    cui una persona li riconosce, non il contatore. Un nome sbagliato qui e'
#    un 500 sul dettaglio della distinta, e i mock non lo vedono.
_COLONNE_DESTINAZIONE = (
    "fattura_numero_documento",
    "fattura_data",
    "fattura_totale_doc",
    "fattura_registro_codice",
    # ⚠️ Senza il prefisso `fattura_` (dal 2026-09-18): e' la gemella che il
    #    `formato = natura_doc` della lista 69 legge dalla riga.
    "natura_doc_codice_interno",
    "natura_doc_descrizione",
    "scadenza_importo",
)

# ⭐ Di chi e' la distinta (D3, 2026-09-17): le tre forme dell'emittente che
#    il frontend legge, la chiave del DB e i due assi del contatore.
_COLONNE_EMITTENTE_TESTATA = (
    "emittente_soggetto_ruolo_id",
    "emittente_fiscale_id",
    "emittente_fiscale_codice",
    "emittente_ragione_sociale",
    "registro_id",
    "anno",
)


class _DbTestCase(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: esegue `azione(cursor)` col contesto operatore, in una transazione
    #        che viene SEMPRE annullata.
    def _con_operatore(self, azione):
        with transaction.atomic():
            try:
                with connection.cursor() as cur:
                    apri_contesto_operatore(cur)
                    return azione(cur)
            finally:
                transaction.set_rollback(True)

    # Scopo: i nomi delle colonne che una SELECT proietta, a zero righe.
    # ⭐ Le colonne le dichiara il CURSORE, non le righe: vale anche su un
    #    database senza incassi, che e' il caso in cui serve di piu'.
    def _colonne(self, sql: str, params: list) -> set[str]:
        def _leggi(cur):
            cur.execute(sql, params)
            return {c[0] for c in cur.description}
        return self._con_operatore(_leggi)


class ColonneTests(_DbTestCase):
    # Scopo: BE-4 — la terna + il flag sulla riga «nuda» (dettaglio e righe di
    #        una distinta). Dal 2026-10-21 le aggiunge `_sql_con_azioni` SOPRA
    #        la lettura: si prova la composizione che le letture eseguono.
    def test_la_riga_porta_le_quattro_colonne_del_blocco_elimina(self):
        colonne = self._colonne(
            repo_mod._sql_con_azioni(f"{repo_mod._RIGA_SELECT} WHERE r.id = %s"), [-1]
        )
        for nome in _COLONNE_ELIMINA:
            self.assertIn(nome, colonne)

    # Scopo: ...e sulla coda, con lo stesso frammento.
    def test_anche_la_coda_le_porta(self):
        colonne = self._colonne(
            repo_mod._sql_con_azioni(f"{repo_mod._RIGA_CODA_SELECT} WHERE r.id = %s"), [-1]
        )
        for nome in _COLONNE_ELIMINA:
            self.assertIn(nome, colonne)

    # Scopo: D19-b — le sette colonne con cui la riga racconta il SUO documento
    #        e la SUA rata (numero parlante, data, totale, registro, natura,
    #        importo della rata), sulla riga «nuda».
    def test_la_riga_porta_la_destinazione_leggibile(self):
        colonne = self._colonne(f"{repo_mod._RIGA_SELECT} WHERE r.id = %s", [-1])
        for nome in _COLONNE_DESTINAZIONE:
            self.assertIn(nome, colonne)

    # Scopo: ...e sulla coda, che condivide il frammento: il seed
    #        `pagamenti.righe` puo' prenderle quando vorra'.
    def test_anche_la_coda_porta_la_destinazione_leggibile(self):
        colonne = self._colonne(f"{repo_mod._RIGA_CODA_SELECT} WHERE r.id = %s", [-1])
        for nome in _COLONNE_DESTINAZIONE:
            self.assertIn(nome, colonne)

    # Scopo: il numero parlante NON e' composto nel repository: e' la sede unica
    #        del database a produrlo. Si asserisce sul FRAMMENTO, perche' la
    #        regola e' «si legge, non si compone» e una composizione a mano
    #        (`numero::text || ' - ' || serie`) darebbe le stesse colonne e
    #        passerebbe i due test sopra — sbagliando in silenzio sulla serie
    #        NULL, dove il numero sparirebbe. ⚠️ E' un presidio sulla FORMA
    #        (la chiamata alla fn c'e'), non un cancello contro ogni
    #        composizione possibile: quello non si scrive con una stringa.
    def test_il_numero_documento_viene_dalla_sede_unica(self):
        self.assertIn(
            "vendite.fn_numero_documento_fattura(f.numero, f.serie) AS fattura_numero_documento",
            repo_mod._RIGA_COLONNE,
        )

    # Scopo: FE-9 — la chiave della riga di stato si legge dal `meta` dello
    #        stato. Si asserisce che la COLONNA c'e', non il suo valore.
    def test_la_testata_porta_stato_info_key(self):
        colonne = self._colonne(
            f"{repo_mod._DISTINTA_SELECT}{repo_mod._TOTALI_LATERAL} WHERE c.id = %s", [-1]
        )
        self.assertIn("stato_info_key", colonne)

    # Scopo: ⭐ La distinta SA DI CHI E' (D3, 2026-09-17): la testata porta
    #        l'emittente nelle tre forme che il frontend legge (PK, sigla,
    #        ragione sociale) piu' la chiave del DB e i due assi del contatore.
    #        Si pianifica contro il database vero: `emittente_soggetto_ruolo_id`,
    #        `registro_id` e `anno` sono colonne nate col cantiere, e un nome
    #        sbagliato in un JOIN e' un 500 sull'elenco, non un test rosso.
    def test_la_testata_porta_l_emittente_e_il_registro(self):
        colonne = self._colonne(
            f"{repo_mod._DISTINTA_SELECT}{repo_mod._TOTALI_LATERAL} WHERE c.id = %s", [-1]
        )
        for nome in _COLONNE_EMITTENTE_TESTATA:
            self.assertIn(nome, colonne, f"manca {nome} nella testata")

    # Scopo: Il verbo `fn_apri_distinta` accetta i parametri NOMINATI con cui
    #        lo chiama il repository (R-G2a-1), emittente compreso: la chiamata
    #        si pianifica con la firma viva.
    #        ⚠️ EXPLAIN pianifica senza eseguire: nessuna distinta nasce.
    def test_il_verbo_accetta_l_emittente(self):
        def _pianifica(cur):
            cur.execute(
                """
                EXPLAIN SELECT pagamenti.fn_apri_distinta(
                    p_centro_riscossione_id := %s,
                    p_data_contabile        := %s,
                    p_ente_incasso_id       := %s,
                    p_importo_dichiarato    := %s,
                    p_data_registrazione    := %s,
                    p_emittente_fiscale_id  := %s)
                """,
                [1, oggi_aziendale(), None, None, None, None],
            )
            return cur.fetchall()
        self.assertTrue(self._con_operatore(_pianifica))

    # Scopo: La check che alimenta la LATERAL esiste, con la firma che la
    #        LATERAL chiama: dal 2026-10-21 la meta' sulla TESTATA. Se
    #        cambiasse firma, la lista delle righe risponderebbe 500.
    def test_la_check_esiste_con_la_firma_della_lateral(self):
        def _leggi(cur):
            cur.execute(
                """
                SELECT to_regprocedure(
                    'script.fn_check_riga_contabile_eliminabile_su_distinta(pagamenti.vendite_contabili)'
                ) IS NOT NULL
                """
            )
            return cur.fetchone()[0]
        self.assertTrue(
            self._con_operatore(_leggi),
            "script.fn_check_riga_contabile_eliminabile_su_distinta(pagamenti.vendite_contabili) assente",
        )


class ScrittureTests(_DbTestCase):
    # Scopo: 🔴 La riga la scrivono i verbi, e l'applicazione la legge soltanto:
    #        ogni verbo c'e', con la firma che il repository chiama, ed e'
    #        eseguibile; la scrittura diretta no.
    def test_i_verbi_ci_sono_e_la_scrittura_diretta_no(self):
        firme = (
            "fn_crea_riga_contabile(bigint, jsonb)",
            "fn_modifica_riga_contabile(bigint, jsonb)",
            "fn_abbina_riga_contabile(bigint, bigint, bigint, boolean, text)",
            "fn_cambia_stato_riga_contabile(bigint, text, text)",
            "fn_elimina_riga_contabile(bigint)",
        )

        def _leggi(cur):
            esiti = {}
            for firma in firme:
                cur.execute(
                    "SELECT has_function_privilege(to_regprocedure(%s), 'EXECUTE')",
                    [f"pagamenti.{firma}"],
                )
                esiti[firma] = cur.fetchone()[0]
            cur.execute(
                "SELECT has_table_privilege('pagamenti.vendite_contabili_righe', 'INSERT, UPDATE, DELETE')"
            )
            return esiti, cur.fetchone()[0]
        esiti, diretta = self._con_operatore(_leggi)
        self.assertEqual(esiti, dict.fromkeys(firme, True))
        self.assertIs(diretta, False)

    # Scopo: ⭐ I cinque gesti sulla stessa riga, dal SERVICE ai verbi veri: il
    #        binding (nomi, tipi, jsonb) non lo vede nessun mock. Il documento
    #        e' gia' coperto per intero dalla riga della fixture, quindi
    #        l'abbinamento SENZA rata incontra la capienza del documento
    #        (R-G3-4) e si conferma; correggere l'importo fa ricadere la
    #        forzatura (R-G3-5), correggere un altro fatto no.
    def test_i_cinque_gesti_dal_service_ai_verbi(self):
        def _prova(cur):
            fattura_id, _scadenza, _piena = _monta_riga_piena(cur)
            cur.execute("SELECT contabile_id FROM _dist_bst")
            contabile_id = int(cur.fetchone()[0])
            cur.execute("SELECT billing_account_id FROM _cli_bst")
            cliente = cur.fetchone()[0]

            riga = pagamenti_service.crea_riga(contabile_id, {
                "importo": "60.00", "data_pagamento": "2026-09-14",
            })["riga"]
            self.assertEqual(riga["stato_codice"], "DA_ABBINARE")
            self.assertIsNone(riga["billing_account_id"])
            rid = riga["id"]

            for motivo in ("da capire", "il cliente richiama"):
                riga = pagamenti_service.cambia_stato_riga(
                    rid, {"nuovo_stato": "SOSPESA", "motivo_sospeso": motivo}
                )["riga"]
                self.assertEqual(
                    (riga["stato_codice"], riga["motivo_sospeso"]), ("SOSPESA", motivo)
                )

            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.abbina_riga(rid, {"fattura_id": fattura_id})
            self.assertEqual(ctx.exception.code, "E_RIGA_CONTABILE_CAPIENZA_SUPERATA")
            riga = pagamenti_service.abbina_riga(rid, {
                "fattura_id": fattura_id, "forzata": True, "motivo_forzatura": "doppio",
            })["riga"]
            self.assertEqual(
                (riga["stato_codice"], riga["billing_account_id"], riga["scadenza_id"],
                 riga["forzata"], riga["motivo_forzatura"]),
                ("ABBINATA", cliente, None, True, "doppio"),
            )

            riga = pagamenti_service.aggiorna_riga(rid, {"riferimento_ente": "CRO 2"})["riga"]
            self.assertEqual((riga["riferimento_ente"], riga["forzata"]), ("CRO 2", True))
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.aggiorna_riga(rid, {"importo": "70.00"})
            self.assertEqual(ctx.exception.code, "E_RIGA_CONTABILE_CAPIENZA_SUPERATA")

            pagamenti_service.elimina_riga(rid)
            for gesto in (
                lambda: pagamenti_service.elimina_riga(rid),
                lambda: pagamenti_service.aggiorna_riga(rid, {"importo": "1.00"}),
                lambda: pagamenti_service.abbina_riga(rid, {"fattura_id": fattura_id}),
                lambda: pagamenti_service.cambia_stato_riga(rid, {"nuovo_stato": "SCARTATA"}),
            ):
                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    gesto()
                self.assertEqual(ctx.exception.code, pagamenti_service.E_RIGA_NON_TROVATA)
        self._con_operatore(_prova)


    # Scopo: 🔴 Un importo che il CHECK della tabella rifiuta (zero, o piu' di
    #        due decimali) torna con la sua frase e col campo acceso, alla
    #        nascita e in modifica — non con «violazione di vincolo». Contro i
    #        vincoli veri: un nome sbagliato nella mappa non da' errore, fa
    #        solo tornare la frase generica. ⚠️ La riga e' senza fattura: con la
    #        fattura parla prima il guard della capienza.
    def test_un_importo_non_valido_dice_quale_campo_e_perche(self):
        def _prova(cur):
            _monta_riga_piena(cur)
            cur.execute("SELECT contabile_id FROM _dist_bst")
            contabile_id = int(cur.fetchone()[0])
            fatti = {"data_pagamento": "2026-09-14"}
            rid = pagamenti_service.crea_riga(contabile_id, {**fatti, "importo": "60.00"})["riga"]["id"]
            for importo, frase in (("0", "zero"), ("10.005", "due decimali")):
                for nome, gesto in (
                    ("crea", lambda v: pagamenti_service.crea_riga(contabile_id, {**fatti, "importo": v})),
                    ("modifica", lambda v: pagamenti_service.aggiorna_riga(rid, {"importo": v})),
                ):
                    with self.subTest(importo=importo, gesto=nome):
                        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                            gesto(importo)
                        self.assertEqual(ctx.exception.code, pagamenti_service.E_VALIDAZIONE)
                        self.assertIn(frase, ctx.exception.message)
                        self.assertEqual(ctx.exception.context.get("field"), "importo")
        self._con_operatore(_prova)


class LettureTests(_DbTestCase):
    # Scopo: Le tre letture di riga ESEGUONO con la LATERAL sulla check: una
    #        query che non parte e' un 500 sul drawer.
    def test_get_riga_e_list_righe_eseguono_con_la_lateral(self):
        def _leggi(cur):
            repo = PagamentiRepository()
            repo.get_riga(-1)
            repo.list_righe(-1)
            return True
        self.assertTrue(self._con_operatore(_leggi))

    # Scopo: OGNI ordinamento dichiarato della coda, nei due versi, con la
    #        LATERAL a bordo — il difetto del 24/08 (500 su `distinta`) si
    #        ripresenterebbe qui, non in un mock.
    def test_ogni_ordinamento_della_coda_esegue_con_la_lateral(self):
        def _leggi(cur):
            repo = PagamentiRepository()
            for colonna in RIGHE_SORT_COLUMNS:
                for verso in ("asc", "desc"):
                    with self.subTest(colonna=colonna, verso=verso):
                        rows, total = repo.list_righe_coda(
                            stati=pagamenti_service.CODE_RIGHE["TUTTE"],
                            order_by=colonna, order_dir=verso, limit=1, offset=0,
                        )
                        self.assertIsInstance(total, int)
            return True
        self.assertTrue(self._con_operatore(_leggi))

    # Scopo: OGNI ordinamento dichiarato della lista `pagamenti.distinta_righe`
    #        (2026-09-18), nei due versi E senza — cioe' il ramo di default
    #        (`id DESC`) — con la LATERAL a bordo. La whitelist mappa
    #        `fattura_numero_documento` sulla COPPIA `(fattura_numero,
    #        fattura_serie)`: un alias che la proiezione non porta e' un 500 al
    #        primo click sull'intestazione, e un mock non lo vede.
    def test_ogni_ordinamento_delle_righe_della_distinta_esegue_con_la_lateral(self):
        def _leggi(cur):
            repo = PagamentiRepository()
            versi = (None, "asc", "desc")
            for colonna in (None, *DISTINTA_RIGHE_SORT_COLUMNS):
                for verso in versi:
                    with self.subTest(colonna=colonna, verso=verso):
                        rows, total = repo.list_righe_distinta(
                            -1, order_by=colonna, order_dir=verso, limit=1, offset=0,
                        )
                        self.assertEqual((rows, total), ([], 0))
            return True
        self.assertTrue(self._con_operatore(_leggi))

    # Scopo: ⭐ La meta' sulla testata e la firma per id (quella del guard)
    #        danno lo STESSO primo motivo nel percorso reale del frammento
    #        (`_sql_con_azioni`, lo stesso delle quattro letture), su OGNI ramo
    #        del predicato: una riga per ramo, sotto una distinta costruita in
    #        quello stato (`_monta_righe_per_ramo`). Il cestino spento e il 409
    #        non devono divergere: e' la promessa della check, e cambiare la
    #        firma chiamata non deve romperla in silenzio.
    # ⭐ Si asserisce anche il motivo ATTESO: due risposte uguali e sbagliate
    #    (per esempio entrambe NULL) non sono una prova.
    # ⛔ Fino al 2026-10-22 confrontava le righe attive che il DB conteneva, e
    #    su un database ricostruito da zero si saltava: provava solo i rami che
    #    i dati di quel giorno, per caso, avevano.
    def test_la_lista_dice_lo_stesso_motivo_della_firma_per_id(self):
        def _leggi(cur):
            righe = _monta_righe_per_ramo(cur)
            lista = repo_mod._sql_con_azioni(f"{repo_mod._RIGA_SELECT} WHERE r.id = ANY(%s)")
            cur.execute(
                f"""
                SELECT l.id, l.elimina_blocco_reason,
                       script.fn_check_riga_contabile_eliminabile(l.id) -> 0 ->> 'reason'
                  FROM ({lista}) l
                """,
                [list(righe.values())],
            )
            letti = {riga_id: (in_lista, per_id) for riga_id, in_lista, per_id in cur.fetchall()}
            return righe, letti

        righe, letti = self._con_operatore(_leggi)
        self.assertEqual(set(letti), set(righe.values()), "la lista non restituisce le righe del mondo")
        for (ramo, atteso), riga_id in righe.items():
            in_lista, per_id = letti[riga_id]
            with self.subTest(ramo=ramo):
                self.assertEqual(in_lista, per_id)
                self.assertEqual(in_lista, atteso)

    # Scopo: ⭐ La check gira sulle righe MOSTRATE: nel piano della coda la
    #        sua chiamata non sta sotto la `WindowAgg` della `COUNT(*) OVER ()`
    #        (cioe' non per riga filtrata). Si legge il piano, non i tempi:
    #        e' la forma che si presidia, e vale anche a DB quasi vuoto.
    def test_la_check_della_coda_sta_sopra_la_window(self):
        catturata: dict = {}

        def _cattura(data_sql, params, **_kw):
            catturata["sql"], catturata["params"] = data_sql, params
            return [], 0

        # ⚠️ Si intercetta dove la query PASSA, non dove la si importava: dal
        #    2026-11-25 (E-2 di brief-be-fe-BB-audit) la coda passa da
        #    `lista_paginata`, che chiama `fetch_paged_with_total` del suo
        #    modulo (`apps.core.db._helpers`). Il nome importato nel repository
        #    non lo attraversa piu' nessuno, e il patch li' non catturava niente.
        def _piano(cur):
            with patch.object(_helpers_mod, "fetch_paged_with_total", _cattura):
                PagamentiRepository().list_righe_coda(
                    stati=pagamenti_service.CODE_RIGHE["TUTTE"],
                    order_by="data_pagamento", order_dir="desc", limit=25, offset=0,
                )
            cur.execute("EXPLAIN (FORMAT JSON, VERBOSE) " + catturata["sql"], catturata["params"])
            return cur.fetchone()[0]

        piano = self._con_operatore(_piano)

        def _sotto_window(nodo, dentro=False):
            dentro = dentro or nodo.get("Node Type") == "WindowAgg"
            trovati = []
            if dentro and "fn_check_riga_contabile_eliminabile" in str(
                {k: v for k, v in nodo.items() if k != "Plans"}
            ):
                trovati.append(nodo.get("Node Type"))
            for figlio in nodo.get("Plans", []):
                trovati += _sotto_window(figlio, dentro)
            return trovati

        radice = piano[0]["Plan"]
        self.assertIn("fn_check_riga_contabile_eliminabile_su_distinta", str(radice))
        self.assertEqual(_sotto_window(radice), [], "la check gira sotto la WindowAgg")


class MatriciTests(_DbTestCase):
    def _matrici(self):
        return self._con_operatore(lambda cur: PagamentiRepository().list_transizioni())

    # Scopo: BE-5 — le due matrici arrivano come coppie di codici, entrambe
    #        popolate (il seed 20260821-31 le pretende gia' con un guard suo).
    def test_le_due_matrici_si_leggono_e_hanno_la_forma_attesa(self):
        distinta, riga = self._matrici()
        self.assertTrue(distinta and riga)
        for coppia in (*distinta, *riga):
            self.assertEqual(len(coppia), 2)
            self.assertNotEqual(coppia[0], coppia[1])

    # Scopo: ⭐ Ogni stato che il backend dichiara richiedibile compare come
    #        ARRIVO in matrice: un richiedibile irraggiungibile e' un pulsante
    #        che il database rifiuta — il difetto del collaudo, all'inverso.
    def test_ogni_richiedibile_e_raggiungibile_in_matrice(self):
        distinta, riga = self._matrici()
        arrivi_distinta = {a for _, a in distinta}
        arrivi_riga = {a for _, a in riga}
        for stato in pagamenti_service.STATI_DISTINTA_RICHIEDIBILI:
            self.assertIn(stato, arrivi_distinta, f"{stato}: richiedibile ma senza una transizione che ci porti")
        for stato in pagamenti_service.USCITE_RIGA:
            self.assertIn(stato, arrivi_riga, f"{stato}: richiedibile ma senza una transizione che ci porti")

    # Scopo: Il caso del collaudo, contro la matrice VERA: da `ABBINATA` non si
    #        propone `SCARTATA` (D14-a: si scarta cio' che non e' nostro, e una
    #        riga abbinata ha gia' un nome).
    # ⭐ Dal 2026-09-19 (D20-e, strada b, P-6 applicato) da ABBINATA esce SOLO
    #    la sospensione: lo «sgancia» (`ABBINATA → DA_ABBINARE`) e' spento in
    #    matrice — su una riga abbinata si RI-ABBINA, il dialogo si apre gia'
    #    sulla destinazione. Fino a quel giorno questo test pretendeva
    #    `DA_ABBINARE` fra le uscite: era la matrice di allora.
    def test_il_difetto_del_collaudo_non_e_piu_offerto(self):
        _, riga = self._matrici()
        ammesse = pagamenti_service._transizioni_richiedibili(
            riga, pagamenti_service.USCITE_RIGA
        )
        self.assertNotIn("SCARTATA", ammesse.get("ABBINATA", []))
        self.assertNotIn("DA_ABBINARE", ammesse.get("ABBINATA", []))
        self.assertIn("SOSPESA", ammesse.get("ABBINATA", []))


# La fixture del secondo tempo, COSTRUITA (regola zero: non si pesca): la
# propria azienda col suo operatore, un cliente fatturabile, una fattura con
# UNA rata da 400, una distinta MANUALE in BOZZA e una riga ABBINATA a quella
# rata per 400 — cioe' la rata e' gia' piena. Stesse primitive dei pgTAP.
# ⚠️ Passi SEPARATI, non una CTE sola: il contesto operatore va aperto PRIMA
#    che nasca il cliente (il guard del billing account lo pretende), e in una
#    CTE l'ordine di valutazione dei rami non e' garantito.
# Il MONDO di ogni fixture: un'azienda col suo operatore, e il contesto aperto
# su di lui. E' il primo passo di tutte le fixture di questo file, e sta in una
# sede sola (regola del 2): la seconda fixture lo ricopiava con un altro nome
# di TEMP TABLE. ⚠️ Il contesto lo apre la funzione pgTAP, non
# `apri_contesto_operatore`: l'operatore deve essere QUELLO dell'azienda
# costruita, o la RLS non gli farebbe vedere cio' che nasce dopo.
_FIXTURE_MONDO: tuple[str | ContestoSu, ...] = (
    """
    CREATE TEMP TABLE _mondo AS
    SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
    """,
    ContestoSu("_mondo"),
    # I verbi della testata (`fn_apri_distinta`, `fn_cambia_stato_distinta`)
    # chiedono il livello TUTTO sull'area pagamenti (R-G2a-4): il test lo da'
    # al suo operatore, che di suo non ha aree.
    """
    SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _mondo), 'pagamenti', 'TUTTO')
    """,
)

_FIXTURE_PASSI: tuple[str | ContestoSu, ...] = _FIXTURE_MONDO + (
    """
    CREATE TEMP TABLE _cli_bst AS
    SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('secondo tempo') c
    """,
    """
    CREATE TEMP TABLE _fat_bst AS
    WITH ins AS (
        INSERT INTO vendite.fatture
            (registro_id, emittente_soggetto_ruolo_id, billing_account_id, meta)
        SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id), m.soggetto_ruolo_id,
               c.billing_account_id, '{"test_scope": "be_secondo_tempo"}'::jsonb
          FROM _mondo m, _cli_bst c
        RETURNING id
    )
    SELECT id AS fattura_id FROM ins
    """,
    """
    CREATE TEMP TABLE _rata_bst AS
    WITH ins AS (
        INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo)
        SELECT fattura_id, 1, script.fn_data_operativa() + 30, 400.00 FROM _fat_bst
        RETURNING id
    )
    SELECT id AS scadenza_id FROM ins
    """,
    # ⭐ La distinta MANUALE in bozza dal verbo dell'operatore (R-G2a-6): la
    #    testata non si scrive da fuori.
    """
    CREATE TEMP TABLE _dist_bst AS
    SELECT pagamenti.fn_apri_distinta(
        p_centro_riscossione_id => (SELECT c.id FROM pagamenti.centri_riscossione c
                                     WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
                                     ORDER BY c.id LIMIT 1),
        p_data_contabile        => script.fn_data_operativa(),
        p_data_registrazione    => script.fn_data_operativa()
    ) AS contabile_id
    """,
    """
    SELECT pagamenti.fn_crea_riga_contabile(
               d.contabile_id,
               jsonb_build_object(
                   'riferimento_ente', 'BE_SECONDO_TEMPO',
                   'data_pagamento',   script.fn_data_operativa(),
                   'importo',          400.00,
                   'fattura_id',       f.fattura_id,
                   'scadenza_id',      r.scadenza_id)) AS id
      FROM _dist_bst d, _fat_bst f, _rata_bst r
    """,
)


# Scopo: monta la fixture (il mondo di `_FIXTURE_MONDO` piu' cliente, fattura,
#        rata da 400, distinta in BOZZA e UNA riga ABBINATA da 400) e consegna
#        i tre id `(fattura_id, scadenza_id, riga_id)`. Le TEMP TABLE muoiono
#        col rollback. ⭐ Una sede per le due classi che la usano: la seconda
#        l'aveva ricopiata per leggere gli altri due id.
def _monta_riga_piena(cur) -> tuple[int, int, int]:
    esegui_fixture(cur, _FIXTURE_PASSI)
    row = cur.fetchone()
    assert row is not None
    riga_id = int(row[0])
    cur.execute("SELECT fattura_id FROM _fat_bst")
    row = cur.fetchone()
    assert row is not None
    fattura_id = int(row[0])
    cur.execute("SELECT scadenza_id FROM _rata_bst")
    row = cur.fetchone()
    assert row is not None
    scadenza_id = int(row[0])
    return fattura_id, scadenza_id, riga_id


# I rami del predicato «elimina» (`script.fn_check_riga_contabile_eliminabile_su_distinta`):
# (nome, origine della distinta, stati per cui passa dopo la BOZZA, primo motivo atteso).
# ⭐ I motivi stanno tutti sulla TESTATA, quindi un ramo e' una distinta.
# ⚠️ La riga nasce SCARTATA: una riga gia' lavorata, perche' una distinta con
#    righe da guardare non si valida (e senza VALIDATA non si arriva a CHIUSA).
_RAMI_ELIMINA: tuple[tuple[str, str, tuple[str, ...], str | None], ...] = (
    ("manuale_in_bozza", "MANUALE", (), None),
    ("manuale_validata", "MANUALE", ("VALIDATA",), "DISTINTA_VALIDATA"),
    ("generata", "GENERATA", (), "DISTINTA_NON_MANUALE"),
    ("chiusa", "MANUALE", ("VALIDATA", "CHIUSA"), "DISTINTA_FINALE"),
    ("annullata", "MANUALE", ("ANNULLATA",), "DISTINTA_ANNULLATA"),
)

# ⭐ Dalla fixture di lato (R-G2a-6): la GENERATA l'operatore non la apre.
# ⚠️ Una DATA per ramo: la fixture apre O RIUSA la bozza del giorno, e due
#    rami sulla stessa data finirebbero sulla stessa distinta.
_DISTINTA_IN_BOZZA = """
    SELECT dbops.fn_pgtap_apri_distinta(
        p_centro_riscossione_id => (SELECT c.id FROM pagamenti.centri_riscossione c
                                     WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
                                     ORDER BY c.id LIMIT 1),
        p_data_contabile        => script.fn_data_operativa() - %s,
        p_meta                  => '{"test_scope": "be_rami_elimina"}'::jsonb,
        p_origine               => %s
    )
"""

_RIGA_SCARTATA = """
    SELECT (dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
               'contabile_id',     %s::bigint,
               'riferimento_ente', 'BE_RAMI_ELIMINA',
               'data_pagamento',   script.fn_data_operativa(),
               'importo',          10.00,
               'stato_id',         (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
                                     WHERE s.codice_interno = 'SCARTATA'))) ->> 'id')::bigint
"""

# ⭐ Gli stati si raggiungono dai VERBI, come in esercizio (R-G2a-6,
#    R-G2b-9): la persona chiede VALIDATA e ANNULLATA, la CHIUSA e' la
#    registrazione (dalla fixture di lato, senza dichiarazione).
_DISTINTA_IN_STATO = """
    SELECT pagamenti.fn_cambia_stato_distinta(%s, %s)
"""
_DISTINTA_REGISTRATA = """
    SELECT esito FROM dbops.fn_pgtap_registra_distinta(%s)
"""


# Scopo: monta il mondo (`_FIXTURE_MONDO`) e, per ogni ramo di `_RAMI_ELIMINA`,
#        una distinta con UNA riga, portata nel suo stato passando dai guard
#        veri (transizioni, «ogni riga guardata»). Consegna
#        `{(ramo, motivo atteso): riga_id}`. Tutto muore col rollback.
def _monta_righe_per_ramo(cur) -> dict[tuple[str, str | None], int]:
    esegui_fixture(cur, _FIXTURE_MONDO)
    # La registrazione chiede l'azione `registra_distinta`.
    cur.execute(
        "SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondo), 'registra_distinta')"
    )
    righe: dict[tuple[str, str | None], int] = {}
    for giorno, (ramo, origine, percorso, atteso) in enumerate(_RAMI_ELIMINA):
        cur.execute(_DISTINTA_IN_BOZZA, [giorno, origine])
        contabile_id = int(cur.fetchone()[0])
        cur.execute(_RIGA_SCARTATA, [contabile_id])
        righe[(ramo, atteso)] = int(cur.fetchone()[0])
        for stato in percorso:
            if stato == "CHIUSA":
                cur.execute(_DISTINTA_REGISTRATA, [contabile_id])
            else:
                cur.execute(_DISTINTA_IN_STATO, [contabile_id, stato])
    return righe


class ModificaSecondoTempoTests(_DbTestCase):
    # Scopo: l'id della riga piena, dalla fixture condivisa.
    def _riga_piena(self, cur) -> int:
        return _monta_riga_piena(cur)[2]

    # Scopo: 🔴 Il PATCH di un importo che non rientra e' rifiutato dal guard
    #        vero — col codice della capienza, che risale con
    #        `confirm_and_retry` — e la riga NON cambia. E' il primo tempo,
    #        provato contro il database e non contro un mock.
    def test_il_patch_oltre_la_capienza_e_rifiutato_confermabile(self):
        def _prova(cur):
            riga_id = self._riga_piena(cur)
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.aggiorna_riga(riga_id, {"importo": "900.00"})
            self.assertEqual(ctx.exception.code, "E_RIGA_CONTABILE_CAPIENZA_SUPERATA")
            self.assertEqual(
                ErrorPolicyRegistry.resolve(ctx.exception.code).ui_action,
                "confirm_and_retry",
            )
            cur.execute(
                "SELECT importo, forzata FROM pagamenti.vendite_contabili_righe WHERE id = %s",
                [riga_id],
            )
            return cur.fetchone()
        importo, forzata = self._con_operatore(_prova)
        self.assertEqual(importo, Decimal("400.00"))
        self.assertIs(forzata, False)

    # Scopo: ⭐ Q-H — col secondo tempo lo stesso PATCH passa, e la forzatura
    #        col suo motivo RESTA SCRITTA sulla riga: e' cio' che l'elenco delle
    #        rate fuori capienza legge per esistere.
    def test_col_secondo_tempo_il_patch_passa_e_resta_scritto(self):
        def _prova(cur):
            riga_id = self._riga_piena(cur)
            esito = pagamenti_service.aggiorna_riga(
                riga_id,
                {"importo": "900.00", "forzata": True, "motivo_forzatura": "pagato doppio"},
            )
            riga = esito["riga"]
            return riga["importo"], riga["forzata"], riga["motivo_forzatura"]
        importo, forzata, motivo = self._con_operatore(_prova)
        self.assertEqual(importo, Decimal("900.00"))
        self.assertIs(forzata, True)
        self.assertEqual(motivo, "pagato doppio")


class NumerazioneSulRegistroTests(_DbTestCase):
    """⭐ La distinta prende il numero dal registro e sa di chi e' (brief
    distinta-numerata-sul-registro, BE-5), provato PER INTERO: service → madre
    → sede unica dell'emittente → trigger numeratore → `DistintaRow`.
    ⚠️ I pgTAP provano il database con un INSERT; qui si prova che il BACKEND
    ci arrivi — la chiamata nominata, il parametro nuovo, le colonne nuove —
    che e' il pezzo in mezzo che nessuno dei due lati vede da solo.
    """

    # Scopo: monta l'azienda con l'operatore, apre il contesto SUO e consegna
    #        (sigla, PK) dell'emittente. Qui la distinta la apre il SERVICE,
    #        com'e' in esercizio: il mondo basta, senza cliente ne' fattura.
    #        Le TEMP TABLE muoiono col rollback.
    def _mondo(self, cur) -> tuple[str, int]:
        esegui_fixture(cur, _FIXTURE_MONDO)
        cur.execute("SELECT emittente_codice, emittente_fiscale_id FROM _mondo")
        row = cur.fetchone()
        assert row is not None
        return str(row[0]), int(row[1])

    # Scopo: il centro CASSA (senza canale): e' il caso in cui l'emittente
    #        non si deriva dal conto e la sessione deve rispondere.
    @staticmethod
    def _centro_cassa(cur) -> int:
        cur.execute(
            """
            SELECT c.id FROM pagamenti.centri_riscossione c
             WHERE c.attivo IS TRUE AND c.codice_interno = 'CASSA'
             ORDER BY c.id LIMIT 1
            """
        )
        row = cur.fetchone()
        assert row is not None, "centro CASSA a catalogo"
        return int(row[0])

    # Scopo: ⭐ Senza canale e SENZA emittente nel payload la distinta nasce
    #        lo stesso — dell'operatore in sessione (livello 3) — col codice
    #        `DIS-<sigla>-<anno>-<7 cifre>` sul SUO registro, e la testata lo
    #        racconta nelle tre forme. E' il percorso dell'operatore normale.
    def test_senza_emittente_la_distinta_e_della_sessione_e_numerata(self):
        # ⚠️ Una data sola per tutto il test: `oggi_aziendale()` chiamata due volte
        #    a cavallo della mezzanotte darebbe due anni.
        oggi = oggi_aziendale()

        def _prova(cur):
            sigla, ef_id = self._mondo(cur)
            esito = pagamenti_service.crea_distinta({
                "centro_riscossione_id": self._centro_cassa(cur),
                "data_contabile": oggi.isoformat(),
            })
            return sigla, ef_id, esito["distinta"]
        sigla, ef_id, d = self._con_operatore(_prova)
        self.assertRegex(d["codice"], rf"^DIS-{re.escape(sigla)}-{oggi.year}-\d{{7}}$")
        self.assertEqual(d["emittente_fiscale_id"], ef_id)
        self.assertEqual(d["emittente_fiscale_codice"], sigla)
        self.assertTrue(d["emittente_ragione_sociale"])
        self.assertIsNotNone(d["registro_id"])
        self.assertEqual(d["anno"], oggi.year)

    # Scopo: Con l'emittente ESPLICITO nel payload (la PK, com'e' nel form)
    #        arriva com'e' — e con lo stesso operatore e' lo stesso documento:
    #        la chiave di riuso comprende l'emittente, quindi «ridà quella di
    #        prima» e non ne apre una seconda.
    def test_con_emittente_esplicito_arriva_com_e_e_riusa(self):
        def _prova(cur):
            sigla, ef_id = self._mondo(cur)
            base = {
                "centro_riscossione_id": self._centro_cassa(cur),
                "data_contabile": oggi_aziendale().isoformat(),
            }
            prima = pagamenti_service.crea_distinta({**base, "emittente_fiscale_id": ef_id})
            seconda = pagamenti_service.crea_distinta(dict(base))
            return ef_id, prima["distinta"], seconda["distinta"]
        ef_id, prima, seconda = self._con_operatore(_prova)
        self.assertEqual(prima["emittente_fiscale_id"], ef_id)
        self.assertEqual(prima["id"], seconda["id"])
        self.assertEqual(prima["codice"], seconda["codice"])

    # Scopo: D-CH-1 (brief-db-revisione-pagamenti §23): su `Fondi Fattura` e
    #        `Compensazione` una distinta aperta a mano non nasce. Il rifiuto
    #        del database arriva all'API col suo codice, con lo status 400 e
    #        sul campo che la finestra accende; e il lookup marca `interno`
    #        proprio quei centri, cioe' quelli che la tendina toglie (R-CH-2).
    # Note: i centri interni sono seed di catalogo (`80_data`), non dati di
    #       questa macchina: l'`assertTrue` impedisce il verde a vuoto.
    def test_sul_centro_interno_la_distinta_a_mano_non_nasce(self):
        def _prova(cur):
            _sigla, ef_id = self._mondo(cur)
            centri, _ = DbopsRepository().list_lookup_codici(rel="pagamenti.centri_riscossione")
            cur.execute(
                """
                SELECT c.id FROM pagamenti.centri_riscossione c
                 WHERE c.attivo IS TRUE AND (c.is_fondo_fattura OR c.is_compensazione)
                """
            )
            interni_db = {int(r[0]) for r in cur.fetchall()}
            esiti = []
            for centro_id in sorted(interni_db):
                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    pagamenti_service.crea_distinta({
                        "centro_riscossione_id": centro_id,
                        "data_contabile": oggi_aziendale().isoformat(),
                        "emittente_fiscale_id": ef_id,
                    })
                esiti.append(ctx.exception)
            return centri, interni_db, esiti

        centri, interni_db, esiti = self._con_operatore(_prova)
        self.assertTrue(interni_db, "nessun centro interno a catalogo")
        # Uguaglianza, non inclusione: un centro esterno marcato `interno`
        # sparirebbe dalla tendina di «Apri distinta» senza nessun errore.
        self.assertEqual({c["id"] for c in centri if c["interno"]}, interni_db)
        for exc in esiti:
            self.assertEqual(exc.code, "E_CONTABILE_CENTRO_INTERNO")
            self.assertEqual(ErrorPolicyRegistry.resolve(exc.code).http_status, 400)
            self.assertIn("centro_riscossione_id", exc.fields or ())


class SaldoPrimaDiSeTests(_DbTestCase):
    """⭐ P-6 (2026-09-18): il «prima di se'» sul DOCUMENTO, provato contro la
    funzione vera e non contro un mock — i mock non vedono il binding
    `fn_get_saldo_fattura(%s, %s)`: una firma sbagliata e' un 500 sul pannello
    «Destinazione» di ogni riga in modifica, non un test rosso."""

    # Scopo: 🔴 La riga in BOZZA e' «in lavorazione» per 400 sui DUE livelli;
    #        con `escludi_riga_id` sparisce dai due allo stesso modo. E' il
    #        contratto che il pannello legge: stesso nome, stessa domanda,
    #        stessa risposta su rata e documento — prima del 18/09 il documento
    #        non aveva il parametro e il pannello DICHIARAVA di non saperla
    #        escludere.
    def test_il_documento_esclude_la_riga_come_la_rata(self):
        def _prova(cur):
            fattura_id, scadenza_id, riga_id = _monta_riga_piena(cur)
            doc = saldi_service.saldo_documento(fattura_id)
            doc_prima = saldi_service.saldo_documento(fattura_id, escludi_riga_id=riga_id)
            rata = saldi_service.saldo_rata(scadenza_id)
            rata_prima = saldi_service.saldo_rata(scadenza_id, escludi_riga_id=riga_id)
            return doc, doc_prima, rata, rata_prima
        doc, doc_prima, rata, rata_prima = self._con_operatore(_prova)
        self.assertEqual(doc["in_lavorazione"], Decimal("400.00"))
        self.assertEqual(doc_prima["in_lavorazione"], Decimal("0"))
        self.assertEqual(rata["in_lavorazione"], Decimal("400.00"))
        self.assertEqual(rata_prima["in_lavorazione"], Decimal("0"))
        # ⭐ La forma non cambia con l'opzione: gli stessi campi, lo stesso livello.
        self.assertEqual(set(doc), set(doc_prima))
        self.assertEqual(doc_prima["livello"], "DOCUMENTO")

    # Scopo: ⛔ Un id di esclusione non positivo non esce da nessuna
    #        interfaccia: il database lo rifiuta come guasto del chiamante
    #        (`E_PAGAMENTI_CHIAMATA_NON_VALIDA`, TECNICO) e il backend lo passa
    #        cosi' com'e' — NON lo normalizza a «nessuna esclusione», che
    #        farebbe leggere un saldo con la riga dentro a chi ha chiesto di
    #        toglierla. ⚠️ La base dei saldi non traduce: il `DatabaseError`
    #        arriva nudo al middleware, che legge il codice dal campo
    #        strutturato — e' la strada di `E_FATTURA_NON_TROVATA`, la stessa.
    def test_un_id_di_esclusione_non_positivo_e_un_guasto_dichiarato(self):
        def _prova(cur):
            fattura_id, _scadenza_id, _riga_id = _monta_riga_piena(cur)
            with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                saldi_service.saldo_documento(fattura_id, escludi_riga_id=0)
            return structured_db_error_code(ctx.exception)
        self.assertEqual(self._con_operatore(_prova), "E_PAGAMENTI_CHIAMATA_NON_VALIDA")
