# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test del seguito del primo collaudo in-app (brief D16/D17/D18,
#        2026-09-14): la riga manuale nasce con la destinazione, si elimina in
#        bozza, e le transizioni offerte vengono dalla matrice.
# Note: ⚠️ Dal giro 3 della revisione pagamenti (2026-12-15) le righe le
#       scrivono i verbi del database: stato di nascita, cliente e coerenze fra
#       i campi li decidono loro, e li prova il pgTAP
#       `test-righe-contabili-verbi-v1`. Qui si prova cio' che il backend manda
#       — e cio' che NON deve mandare ne' decidere.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  NascitaTests.test_la_destinazione_viaggia_coi_fatti_in_una_chiamata
2)  NascitaTests.test_stato_e_cliente_non_si_mandano
3)  NascitaTests.test_cliente_e_meta_fuori_dal_contratto
4)  NascitaTests.test_le_coerenze_le_giudica_il_verbo
5)  NascitaTests.test_la_riga_della_risposta_si_rilegge
6)  NascitaTests.test_il_rifiuto_del_verbo_passa_intatto
7)  NascitaTests.test_primo_tentativo_non_e_forzato
8)  NascitaTests.test_il_backend_non_decide_la_capienza_nemmeno_alla_nascita
9)  EliminazioneTests.test_elimina_chiama_il_verbo_e_risponde
10) EliminazioneTests.test_riga_non_trovata_la_dice_il_verbo
11) EliminazioneTests.test_nessun_predicato_in_python
12) ContenutoModificabileTests.test_vero_solo_su_manuale_in_bozza
13) TransizioniTests.test_ristrette_ai_richiedibili_sull_arrivo
14) TransizioniTests.test_lo_stato_di_partenza_non_deve_essere_richiedibile
15) TransizioniTests.test_ordine_del_vocabolario_e_senza_doppioni
16) TransizioniTests.test_il_dettaglio_porta_le_due_mappe_e_non_il_vocabolario
17) TransizioniTests.test_abbinata_e_un_uscita_ma_non_si_chiede
18) TransizioniTests.test_stato_info_key_passa_intatta
19) ModificaTests.test_forzatura_e_motivo_passano_intatti_col_fatto
20) ModificaTests.test_senza_forzatura_nel_payload_non_si_manda
21) ModificaTests.test_forzata_null_vale_falso
22) ModificaTests.test_solo_i_fatti
"""

import inspect
from decimal import Decimal
from unittest.mock import MagicMock, create_autospec, patch

from django.test import SimpleTestCase

from apps.core.services.error_manager import ServiceError
from apps.pagamenti.services import pagamenti_service
from apps.pagamenti.db.pagamenti_repository import PagamentiRepository

_FATTI = {"importo": "400.00", "data_pagamento": "2026-09-14", "riferimento_ente": "CRO 1"}
_DESTINAZIONE = {"fattura_id": 2263, "scadenza_id": 900}


def _distinta(**over):
    riga = {
        "id": 7, "codice": "CNT-0001", "stato_codice": "BOZZA", "origine": "MANUALE",
        "stato_info_key": None, "righe_totali": 0, "righe_abbinate": 0,
        "totale_righe": Decimal("0"), "totale_abbinate": Decimal("0"),
        "importo_dichiarato": None, "scarto_dichiarato": None,
    }
    riga.update(over)
    return riga


def _repo() -> MagicMock:
    repo = create_autospec(PagamentiRepository, instance=True)
    repo.get_distinta.return_value = _distinta()
    repo.get_riga.return_value = {"id": 11, "contabile_id": 7, "attivo": True}
    repo.crea_riga.return_value = 11
    repo.list_righe.return_value = []
    repo.list_stati_distinta.return_value = []
    repo.list_stati_riga.return_value = []
    repo.list_transizioni.return_value = ([], [])
    return repo


class _Base(SimpleTestCase):
    # Scopo: Sostituisce il repository con un doppio per ogni test.
    def setUp(self) -> None:
        self.repo = _repo()
        patcher = patch.object(
            pagamenti_service, "PagamentiRepository", autospec=True, return_value=self.repo
        )
        patcher.start()
        self.addCleanup(patcher.stop)


class NascitaTests(_Base):
    # Scopo: I campi che il verbo ha ricevuto nell'ultima nascita.
    def _campi(self) -> dict:
        contabile_id, campi = self.repo.crea_riga.call_args.args
        self.assertEqual(contabile_id, 7)
        return campi

    # Scopo: ⭐ D16 — fattura, rata e forzatura viaggiano coi fatti, in UNA
    #        chiamata: non c'e' nessun `abbina` dopo.
    def test_la_destinazione_viaggia_coi_fatti_in_una_chiamata(self):
        pagamenti_service.crea_riga(7, {**_FATTI, **_DESTINAZIONE})
        campi = self._campi()
        self.assertEqual((campi["fattura_id"], campi["scadenza_id"]), (2263, 900))
        self.assertEqual(campi["importo"], Decimal("400.00"))
        self.assertEqual(campi["riferimento_ente"], "CRO 1")
        self.assertEqual(str(campi["data_pagamento"]), "2026-09-14")
        self.repo.crea_riga.assert_called_once()
        self.repo.abbina_riga.assert_not_called()
        self.repo.modifica_riga.assert_not_called()

    # Scopo: ⛔ R-G3-1 — lo stato di nascita e il cliente li decide il verbo:
    #        mandarli sarebbe `E_CAMPO_NON_AMMESSO`. Con e senza fattura.
    def test_stato_e_cliente_non_si_mandano(self):
        for payload in ({**_FATTI, **_DESTINAZIONE}, dict(_FATTI)):
            with self.subTest(payload=payload):
                pagamenti_service.crea_riga(7, payload)
                self.assertEqual(
                    set(self._campi()),
                    {"importo", "riferimento_ente", "data_pagamento", "data_valuta",
                     "data_operazione", "motivo_sospeso", "fattura_id", "scadenza_id",
                     "forzata", "motivo_forzatura"},
                )

    def test_cliente_e_meta_fuori_dal_contratto(self):
        for campo, valore in (("billing_account_id", 41), ("meta", {})):
            with self.subTest(campo=campo), self.assertRaises(ServiceError) as ctx:
                pagamenti_service.crea_riga(7, {**_FATTI, campo: valore})
            self.assertEqual(ctx.exception.code, pagamenti_service.E_VALIDAZIONE)
        self.repo.crea_riga.assert_not_called()

    # Scopo: ⛔ «La rata e la forzatura vogliono la fattura, il motivo vuole la
    #        forzatura» la dice il verbo: il service trasporta e basta, o la
    #        regola avrebbe due sedi.
    def test_le_coerenze_le_giudica_il_verbo(self):
        for extra in (
            {"scadenza_id": 900}, {"forzata": True},
            {**_DESTINAZIONE, "motivo_forzatura": "perche' si'"},
        ):
            with self.subTest(extra=extra):
                pagamenti_service.crea_riga(7, {**_FATTI, **extra})
                campi = self._campi()
                for campo, valore in extra.items():
                    self.assertEqual(campi[campo], valore)

    # Scopo: Il verbo rende solo l'id (R-G3-8): la riga si rilegge.
    def test_la_riga_della_risposta_si_rilegge(self):
        esito = pagamenti_service.crea_riga(7, dict(_FATTI))
        self.repo.get_riga.assert_called_once_with(11)
        self.assertEqual(esito["riga"]["id"], 11)

    # Scopo: Un rifiuto del verbo (qui la fattura che non c'e') arriva a chi
    #        chiede col suo codice, e non si rilegge nessuna riga.
    def test_il_rifiuto_del_verbo_passa_intatto(self):
        self.repo.crea_riga.side_effect = ServiceError(
            code="E_FATTURA_NON_TROVATA", message="Fattura non trovata."
        )
        with self.assertRaises(ServiceError) as ctx:
            pagamenti_service.crea_riga(7, {**_FATTI, "fattura_id": 999999})
        self.assertEqual(ctx.exception.code, "E_FATTURA_NON_TROVATA")
        self.repo.get_riga.assert_not_called()

    # Scopo: Il PRIMO tentativo non e' forzato, anche alla nascita: e' il
    #        rifiuto che ne segue a far nascere la domanda all'operatore.
    def test_primo_tentativo_non_e_forzato(self):
        pagamenti_service.crea_riga(7, {**_FATTI, **_DESTINAZIONE})
        self.assertIs(self._campi()["forzata"], False)

    # Scopo: 🔴 Il backend NON sa che cosa sia forzabile: la capienza la giudica
    #        il guard del database sull'INSERT come sull'UPDATE. Una seconda
    #        sede della regola divergerebbe dalla prima al primo cambiamento.
    def test_il_backend_non_decide_la_capienza_nemmeno_alla_nascita(self):
        for funzione in (
            pagamenti_service.crea_riga,
            pagamenti_service.aggiorna_riga,
            pagamenti_service._destinazione_da_payload,
        ):
            sorgente = inspect.getsource(funzione)
            for parola in ("capienza", "saldo", "residuo", "importo <"):
                self.assertNotIn(
                    parola, sorgente,
                    f"{funzione.__name__} sta valutando la capienza ({parola}): la decide il DB",
                )


class EliminazioneTests(_Base):
    def test_elimina_chiama_il_verbo_e_risponde(self):
        esito = pagamenti_service.elimina_riga(11)
        self.repo.elimina_riga.assert_called_once_with(11)
        self.assertEqual(esito, {"riga_id": 11, "eliminata": True})

    # Scopo: Inesistente, gia' eliminata o fuori perimetro: la risposta e' una,
    #        e la da' il verbo. Nessuna rilettura prima.
    def test_riga_non_trovata_la_dice_il_verbo(self):
        self.repo.elimina_riga.side_effect = ServiceError(
            code=pagamenti_service.E_RIGA_NON_TROVATA, message="Riga contabile non trovata."
        )
        with self.assertRaises(ServiceError) as ctx:
            pagamenti_service.elimina_riga(11)
        self.assertEqual(ctx.exception.code, pagamenti_service.E_RIGA_NON_TROVATA)
        self.repo.get_riga.assert_not_called()

    # Scopo: ⛔ Chi puo' eliminare lo dice `script.fn_check_riga_contabile_eliminabile`
    #        attraverso il guard: il service non guarda ne' l'origine ne' lo
    #        stato della distinta. Se lo facesse, cestino e rifiuto avrebbero
    #        due sedi.
    def test_nessun_predicato_in_python(self):
        sorgente = inspect.getsource(pagamenti_service.elimina_riga)
        for parola in ("MANUALE", "BOZZA", "VALIDATA", "origine", "is_final"):
            self.assertNotIn(parola, sorgente, f"predicato copiato in Python: {parola}")


class ContenutoModificabileTests(_Base):
    # Scopo: D17/D18 — il contenuto si lavora solo su una MANUALE in BOZZA. Le
    #        quattro combinazioni, non una: e' una copia dichiarata del motivo 3
    #        della check, e va provata per intero.
    def test_vero_solo_su_manuale_in_bozza(self):
        casi = {
            ("BOZZA", "MANUALE"): True,
            ("VALIDATA", "MANUALE"): False,
            ("BOZZA", "GENERATA"): False,
            ("VALIDATA", "GENERATA"): False,
            ("CHIUSA", "MANUALE"): False,
        }
        for (stato, origine), atteso in casi.items():
            with self.subTest(stato=stato, origine=origine):
                self.repo.get_distinta.return_value = _distinta(
                    stato_codice=stato, origine=origine
                )
                dettaglio = pagamenti_service.get_distinta(7)
                self.assertIs(dettaglio["distinta"]["contenuto_modificabile"], atteso)


class TransizioniTests(_Base):
    _GRAFO_RIGA = [
        ("DA_ABBINARE", "ABBINATA"), ("DA_ABBINARE", "SOSPESA"), ("DA_ABBINARE", "SCARTATA"),
        ("ABBINATA", "POSTATA"), ("ABBINATA", "DA_ABBINARE"), ("ABBINATA", "SOSPESA"),
        ("SOSPESA", "ABBINATA"), ("SOSPESA", "DA_ABBINARE"), ("SOSPESA", "SCARTATA"),
        ("SCARTATA", "SOSPESA"),
        ("IMPORTATA", "DA_ABBINARE"),
    ]

    # Scopo: ⭐ BE-5 — cio' che si offre viene dalla MATRICE, ristretta sullo
    #        stato di ARRIVO a cio' che una persona puo' chiedere: `POSTATA` la
    #        scrive la registrazione e non compare mai fra le uscite.
    def test_ristrette_ai_richiedibili_sull_arrivo(self):
        ammesse = pagamenti_service._transizioni_richiedibili(
            self._GRAFO_RIGA, pagamenti_service.USCITE_RIGA
        )
        self.assertEqual(ammesse["ABBINATA"], ["DA_ABBINARE", "SOSPESA"])
        self.assertNotIn("POSTATA", ammesse["ABBINATA"])
        # Il difetto del collaudo: SCARTATA non si propone su ABBINATA.
        self.assertNotIn("SCARTATA", ammesse["ABBINATA"])
        self.assertEqual(ammesse["SCARTATA"], ["SOSPESA"])

    # Scopo: Lo stato di PARTENZA non e' filtrato: da `IMPORTATA` — che nessuno
    #        chiede — si esce eccome, e la mappa deve saperlo dire.
    def test_lo_stato_di_partenza_non_deve_essere_richiedibile(self):
        ammesse = pagamenti_service._transizioni_richiedibili(
            self._GRAFO_RIGA, pagamenti_service.USCITE_RIGA
        )
        self.assertEqual(ammesse["IMPORTATA"], ["DA_ABBINARE"])

    # Scopo: L'ordine e' quello del vocabolario (stabile fra una lettura e
    #        l'altra), e una coppia ripetuta non produce un doppione.
    def test_ordine_del_vocabolario_e_senza_doppioni(self):
        grafo = [("SOSPESA", "SCARTATA"), ("SOSPESA", "ABBINATA"), ("SOSPESA", "ABBINATA")]
        ammesse = pagamenti_service._transizioni_richiedibili(
            grafo, pagamenti_service.USCITE_RIGA
        )
        self.assertEqual(ammesse["SOSPESA"], ["ABBINATA", "SCARTATA"])

    # Scopo: Il dettaglio porta le DUE mappe — testata e riga — e NON porta piu'
    #        il vocabolario nudo: due liste per la stessa cosa divergono.
    def test_il_dettaglio_porta_le_due_mappe_e_non_il_vocabolario(self):
        self.repo.list_transizioni.return_value = (
            [("BOZZA", "VALIDATA"), ("BOZZA", "ANNULLATA"), ("VALIDATA", "CHIUSA"),
             ("VALIDATA", "BOZZA"), ("VALIDATA", "ANNULLATA")],
            self._GRAFO_RIGA,
        )
        dettaglio = pagamenti_service.get_distinta(7)
        self.assertEqual(dettaglio["transizioni"]["distinta"]["BOZZA"], ["VALIDATA", "ANNULLATA"])
        self.assertEqual(dettaglio["transizioni"]["distinta"]["VALIDATA"], ["BOZZA", "ANNULLATA"])
        self.assertNotIn("CHIUSA", dettaglio["transizioni"]["distinta"]["VALIDATA"])
        self.assertEqual(dettaglio["transizioni"]["riga"]["ABBINATA"], ["DA_ABBINARE", "SOSPESA"])
        self.assertNotIn("stati_richiedibili", dettaglio)

    # Scopo: 🔴 R-G3-2 — `ABBINATA` non si chiede a `stato/`, ma resta fra le
    #        uscite che il frontend legge: e' da li' che accende «Abbina». Un
    #        elenco solo per le due domande spegnerebbe il pulsante in silenzio.
    def test_abbinata_e_un_uscita_ma_non_si_chiede(self):
        self.assertNotIn("ABBINATA", pagamenti_service.STATI_RIGA_RICHIEDIBILI)
        self.assertEqual(
            set(pagamenti_service.USCITE_RIGA),
            {*pagamenti_service.STATI_RIGA_RICHIEDIBILI, "ABBINATA"},
        )
        self.repo.list_transizioni.return_value = ([], self._GRAFO_RIGA)
        dettaglio = pagamenti_service.get_distinta(7)
        self.assertIn("ABBINATA", dettaglio["transizioni"]["riga"]["DA_ABBINARE"])
        with self.assertRaises(ServiceError) as ctx:
            pagamenti_service.cambia_stato_riga(11, {"nuovo_stato": "ABBINATA"})
        self.assertEqual(ctx.exception.context.get("field"), "nuovo_stato")
        self.repo.cambia_stato_riga.assert_not_called()

    # Scopo: La chiave della riga di stato (FE-9) viaggia INTATTA dal `meta`
    #        dello stato al dettaglio: il backend trasporta, non traduce.
    #        ⚠️ Non si asserisce che sia NULL: sarebbe il test che tiene fuori
    #        il dato il giorno in cui il seed arriva.
    def test_stato_info_key_passa_intatta(self):
        self.repo.get_distinta.return_value = _distinta(
            stato_info_key="pagamenti.distinte.stato_info.bozza"
        )
        dettaglio = pagamenti_service.get_distinta(7)
        self.assertEqual(
            dettaglio["distinta"]["stato_info_key"], "pagamenti.distinte.stato_info.bozza"
        )


class ModificaTests(_Base):
    def _campi(self) -> dict:
        return self.repo.modifica_riga.call_args.args[1]

    # Scopo: ⭐ Q-H (decisione di Tid, 2026-09-15) — il SECONDO TEMPO vale anche
    #        in modifica: `forzata` e il motivo arrivano al verbo INTATTI, nella
    #        stessa chiamata del fatto che li ha resi necessari.
    def test_forzatura_e_motivo_passano_intatti_col_fatto(self):
        pagamenti_service.aggiorna_riga(
            11, {"importo": "900.00", "forzata": True, "motivo_forzatura": "pagato doppio"}
        )
        self.assertEqual(
            self._campi(),
            {"importo": Decimal("900.00"), "forzata": True, "motivo_forzatura": "pagato doppio"},
        )

    # Scopo: 🔴 R-G3-5 — se il payload non nomina la forzatura, il delta non la
    #        nomina: e' cosi' che il verbo sa di doverla far cadere quando
    #        l'importo cambia, e di tenerla quando non cambia.
    def test_senza_forzatura_nel_payload_non_si_manda(self):
        pagamenti_service.aggiorna_riga(11, {"importo": "900.00"})
        self.assertEqual(self._campi(), {"importo": Decimal("900.00")})

    def test_forzata_null_vale_falso(self):
        pagamenti_service.aggiorna_riga(11, {"forzata": None})
        self.assertIs(self._campi()["forzata"], False)

    # Scopo: ⛔ R-6 e R-G3-10: la DESTINAZIONE non passa dal PATCH, e nemmeno il
    #        motivo di una sospesa o scartata, che si cambia da `stato/`.
    def test_solo_i_fatti(self):
        for campo in ("fattura_id", "billing_account_id", "scadenza_id",
                      "motivo_sospeso", "meta"):
            with self.subTest(campo=campo), self.assertRaises(ServiceError) as ctx:
                pagamenti_service.aggiorna_riga(11, {campo: 1})
            self.assertEqual(ctx.exception.code, pagamenti_service.E_VALIDAZIONE)
        self.repo.modifica_riga.assert_not_called()
