# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La CORREZIONE di una fattura numerata DAL SERVICE sul DATABASE
#        PROVVISTO (brief-db-be-correzione-fattura-numerata §7.9): apri,
#        correggi la sorgente, chiudi. Qui si prova cio' che il pgTAP
#        `vendite/test-correzione-fattura-v1` dichiara di non provare: la
#        rigenerazione vera, col servizio delle righe, i fondi, le rate e il
#        plafond.
# Note: Il mondo e' quello del pgTAP: una commessa con un'attivita' fatturata in
#       un lotto, portata a DEFINITIVA e numerata dal motore, e una compagna di
#       lotto che non si deve muovere. Il gesto si chiama coi vincoli
#       DIFFERITI, che scattano subito dopo, come al COMMIT.
#       Transazione SEMPRE annullata. Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) test_apri_svuota_e_tiene_il_numero — e il dettaglio dice che e' aperta
2) test_chiudi_senza_cambiare_rifa_la_stessa_fattura — righe, totali, rate, numero, data
3) test_la_sorgente_corretta_cambia_la_fattura — la quantita' nuova arriva sui totali
4) test_lotto_inviato_apre_un_tentativo_sdi
5) test_si_stampa_solo_la_fattura_corretta — una riga di coda, non tutto il lotto
6) test_plafond_insufficiente_non_ferma — V-4: si chiude, e l'esito lo dice
7) test_senza_righe_resta_aperta — E_FATTURA_SENZA_RIGHE, e niente di scritto
8) test_in_correzione_non_si_stampa — E_CORREZIONE_GIA_APERTA dal builder del PDF
9) test_i_rifiuti_del_verbo_arrivano — motivo, permesso, correzione non aperta
10) test_le_liste_portano_il_segno — `in_correzione` nella lista e nel lotto
Un kit venduto con una bolla, fatturato e in parte reso (CorrezioneKitENotaDbTests):
11) test_il_kit_si_rifa_uguale — padre, quantita' di kit, unita', nome, esposizione, periodo
12) test_un_pezzo_corretto_cambia_solo_la_sua_riga — il prezzo di un componente
13) test_il_plafond_spezza_il_kit_intero — la stessa frazione su ogni pezzo
14) test_la_nota_di_credito_si_rifa_uguale — segno, righe rettificate, legame documentale
15) test_la_fattura_rettificata_non_si_corregge — la nota di credito la ferma
16) test_senza_step_emessa_non_si_chiude — i fondi non si saltano in silenzio
17) test_la_fattura_corretta_si_ristampa — la versione del documento arriva sull'INSERT
18) test_stampa_cominciata_prima_non_si_salva — aperta, o aperta e chiusa, mentre si disegna
19) test_la_coda_lascia_la_riga_ritirata — la riga sparita non ferma il giro
"""
from __future__ import annotations

import unittest
from contextlib import contextmanager
from decimal import Decimal
from typing import Any, Callable, Iterator
from unittest.mock import MagicMock, patch

from django.contrib.auth import get_user_model
from django.db import Error as DbError
from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)
from apps.documenti.services.document_generation_service import (
    DocumentGenerationService,
)
from apps.documenti.tests.db._stampa import giudica_la_stampa_al_commit
from apps.vendite.db.correzioni_fatture_repository import CorrezioniFattureRepository
from apps.vendite.db.fatture_repository import FattureRepository
from apps.vendite.db.vendite_repository import VenditeRepository
from apps.vendite.services.correzione_fattura_service import (
    AZIONE_CORREGGI_FATTURA,
    CorrezioneFatturaService,
)
from apps.vendite.db.pipeline_repository import VenditePipelineRepository
from apps.vendite.services.fatture_righe_service import FattureRigheService
from apps.vendite.services.fattura_document_context_builder import (
    FatturaDocumentContextBuilder,
)
from apps.vendite.services.stampa_coda_drainer_service import draina_coda_stampa

_RENDER = "apps.documenti.services.document_generation_service.render_pdf"


# Scopo: il codice di dominio di un rifiuto, dal service o dal database.
def _codice(exc: BaseException | None) -> str | None:
    if isinstance(exc, ServiceError):
        return exc.code
    while exc is not None:
        diag = getattr(exc, "diag", None)
        if diag is not None and diag.constraint_name:
            return str(diag.constraint_name)
        exc = exc.__cause__
    return None


# Il cliente col suo operatore, e gli attrezzi dei due mondi qui sotto. Ogni
# mondo mette in `lotto` e `fattura` cio' che si corregge.
class _BaseCorrezione(unittest.TestCase):
    lotto: int
    fattura: int

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("vendite.fn_chiudi_correzione_fattura(bigint)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.service = CorrezioneFatturaService()
        self.utente, self.ba, self.soggetto, self.emittente = self._una(
            "SELECT auth_user_id, billing_account_id, cliente_soggetto_id::text,"
            "       emittente_fiscale_id"
            "  FROM dbops.fn_pgtap_crea_mondo_cliente('BE correzione')"
        )
        self._contesto()

    # ── attrezzi ──

    def _una(self, sql: str, params: list[Any] | None = None) -> tuple[Any, ...]:
        with connection.cursor() as cur:
            cur.execute(sql, params or [])
            riga = cur.fetchone()
        assert riga is not None, sql
        return riga

    def _esegui(self, sql: str, params: list[Any] | None = None) -> None:
        with connection.cursor() as cur:
            cur.execute(sql, params or [])

    def _contesto(self) -> None:
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.utente)

    @contextmanager
    def _unita_di_lavoro(self) -> Iterator[None]:
        self._esegui("SET CONSTRAINTS ALL DEFERRED")
        yield
        self._esegui("SET CONSTRAINTS ALL IMMEDIATE")

    def _porta_lotto(self, codice: str) -> None:
        with self._unita_di_lavoro():
            self._esegui(
                "SELECT vendite.fn_lotto_proietta_stato_step(%s, s.id),"
                "       vendite.fn_sync_lotto_fatture_stato(%s, s.id)"
                "  FROM config.stati_doc_fiscale s WHERE s.codice_interno = %s",
                [self.lotto, self.lotto, codice],
            )

    def _apri(self) -> int:
        with self._unita_di_lavoro():
            return self.service.apri(self.fattura, {"motivo": "quantità sbagliata"})["correzione_id"]

    def _chiudi(self) -> dict[str, Any]:
        with self._unita_di_lavoro():
            return self.service.chiudi(self.fattura)

    # Scopo: la fattura in cio' che la correzione deve tenere e rifare.
    def _foto(self, fattura: int | None = None) -> dict[str, Any]:
        r = self._una(
            "SELECT s.codice_interno, f.numero, f.data, f.registro_id, f.totale_a_pagare,"
            "  (SELECT count(*) FROM vendite.fatture_righe r WHERE r.fattura_id = f.id),"
            "  (SELECT sum(r.imponibile_riga) FROM vendite.fatture_righe r WHERE r.fattura_id = f.id),"
            "  (SELECT sum(x.imponibile) FROM vendite.fatture_riepiloghi_iva x WHERE x.fattura_id = f.id),"
            "  (SELECT sum(x.importo) FROM vendite.fatture_scadenze x WHERE x.fattura_id = f.id),"
            "  (SELECT count(*) FROM vendite.fatture_indirizzi x WHERE x.fattura_id = f.id)"
            "  FROM vendite.fatture f JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id"
            " WHERE f.id = %s", [fattura or self.fattura],
        )
        return dict(zip(
            ("stato", "numero", "data", "registro", "totale", "righe", "imponibile",
             "riepilogo", "rate", "indirizzi"), r, strict=True,
        ))

    def _rifiutato(self, gesto: Any, codice: str) -> None:
        with self.assertRaises((DbError, ServiceError)) as cm, transaction.atomic():
            gesto()
        self.assertEqual(_codice(cm.exception), codice, str(cm.exception)[:400])

    # Scopo: un titolo IVA del cliente, valido il giorno della fattura.
    def _titolo(self, plafond: Decimal) -> None:
        self._esegui(
            "INSERT INTO anagrafiche.soggetti_titoli_iva"
            "  (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id, ambito,"
            "   valido_dal, valido_al, protocollo, plafond)"
            " SELECT %s::uuid, %s, (SELECT id FROM config.tipi_titolo_iva WHERE codice_interno = 'INTENTO'),"
            "   (SELECT i.id FROM config.iva i WHERE i.attivo"
            "       AND config.fn_get_aliquota_iva(i.id, NULL) = 0 ORDER BY i.id LIMIT 1),"
            "   'TUTTO', f.data, f.data, 'BE-CORR', %s FROM vendite.fatture f WHERE f.id = %s",
            [self.soggetto, self.emittente, plafond, self.fattura],
        )

    def _iva_ordinaria(self) -> int:
        return self._una(
            "SELECT i.id FROM config.iva i WHERE i.attivo"
            "   AND config.fn_get_aliquota_iva(i.id, NULL) = 22 ORDER BY i.id LIMIT 1")[0]

    # La configurazione che il ricalcolo dei totali pretende.
    def _configura_importi(self, emittente_sr: int, utility: int) -> None:
        self._esegui(
            "INSERT INTO anagrafiche.emittenti_fiscali_utilities"
            "  (emittente_soggetto_ruolo_id, utility_id, arrotondamento_importi_dec,"
            "   metodo_arrotondamento_importi) VALUES (%s, %s, 2, 'HALF_UP')"
            " ON CONFLICT (emittente_soggetto_ruolo_id, utility_id) DO UPDATE"
            "   SET arrotondamento_importi_dec = 2, metodo_arrotondamento_importi = 'HALF_UP'",
            [emittente_sr, utility],
        )

    def _concedi_azione(self) -> None:
        self._esegui(
            "SELECT dbops.fn_pgtap_concedi_azione(%s, %s)",
            [self.utente, AZIONE_CORREGGI_FATTURA],
        )
        self._contesto()


class CorrezioneFatturaDbTests(_BaseCorrezione):
    def setUp(self) -> None:
        super().setUp()
        self.attivita, self.commessa, emittente_sr, utility = self._una(
            "SELECT attivita_id, commessa_id, emittente_soggetto_ruolo_id, utility_id"
            "  FROM dbops.fn_pgtap_crea_commessa('BE correzione', 'PRONTA_FATTURAZIONE',"
            "       %s, p_con_sorgente_root => true)",
            [self.ba],
        )
        self._configura_importi(emittente_sr, utility)
        self.lotto = self._una(
            "SELECT l.lotto_id FROM vendite.commesse_attivita ca,"
            "  dbops.fn_pgtap_crea_lotto('BE correzione', 'DRAFT', %s,"
            "        ca.tipo_doc_fiscale_id, p_del_cliente => true) l WHERE ca.id = %s",
            [self.ba, self.attivita],
        )[0]
        self.fattura = self._una(
            "SELECT fattura_id FROM dbops.fn_pgtap_fattura_attivita("
            " 'BE correzione', ARRAY[%s]::bigint[], %s)",
            [self.attivita, self.lotto],
        )[0]
        # L'articolo della fixture nasce senza IVA: la rigenerazione la risolve
        # da li', e la riga di partenza dev'essere quella che verrebbe.
        iva = self._iva_ordinaria()
        self._esegui(
            "UPDATE catalogo.articoli a SET iva_id = %s FROM vendite.fatture_righe r"
            " WHERE r.articolo_id = a.id AND r.fattura_id = %s", [iva, self.fattura])
        self._esegui(
            "UPDATE vendite.fatture_righe SET iva_id = %s WHERE fattura_id = %s",
            [iva, self.fattura])
        self.compagna = self._una(
            "SELECT fattura_id FROM dbops.fn_pgtap_crea_fattura('BE compagna', 'DRAFT', %s)",
            [self.ba],
        )[0]
        self._esegui(
            "INSERT INTO vendite.fatturazione_lotti_fatture"
            " (lotto_id, fattura_id, stato_doc_fiscale_id)"
            " SELECT %s, f.id, f.stato_doc_fiscale_id FROM vendite.fatture f WHERE f.id = %s",
            [self.lotto, self.compagna],
        )
        for f in (self.fattura, self.compagna):
            self._esegui(
                "SELECT vendite.fn_snapshot_indirizzi_fattura(%s),"
                "       vendite.fn_snapshot_intestazione_fattura(%s)", [f, f],
            )
        self._porta_lotto("EMESSA")
        self._esegui("SELECT vendite.fn_ricalcola_fattura(%s)", [self.fattura])
        self._esegui("SELECT vendite.fn_genera_scadenze_fattura(%s)", [self.fattura])
        self._esegui("SELECT vendite.fn_numera_fattura_opz_emessa(%s, false)", [self.fattura])
        self._esegui(
            "UPDATE vendite.fatture f SET anno = EXTRACT(YEAR FROM f.data)::smallint,"
            "  numero = vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA')"
            " WHERE f.id = %s", [self.compagna],
        )
        self._porta_lotto("DEFINITIVA")
        self._concedi_azione()

    # ── i casi ──

    def test_apri_svuota_e_tiene_il_numero(self) -> None:
        prima = self._foto()
        situazione = CorrezioniFattureRepository().situazione(self.fattura)
        self.assertEqual(situazione, {"aperta": None, "motivi": []})
        correzione = self._apri()
        dopo = self._foto()
        self.assertEqual((dopo["stato"], dopo["righe"], dopo["totale"]), ("DRAFT", 0, None))
        self.assertEqual(
            [dopo[k] for k in ("numero", "data", "registro")],
            [prima[k] for k in ("numero", "data", "registro")],
        )
        situazione = CorrezioniFattureRepository().situazione(self.fattura)
        self.assertEqual(situazione["aperta"]["id"], correzione)
        self.assertEqual(situazione["aperta"]["motivo"], "quantità sbagliata")
        self.assertTrue(situazione["aperta"]["aperta_da"])
        self.assertEqual(
            [m["reason"] for m in situazione["motivi"]], ["CORREZIONE_GIA_APERTA"])

    def test_chiudi_senza_cambiare_rifa_la_stessa_fattura(self) -> None:
        prima, compagna = self._foto(), self._foto(self.compagna)
        self._apri()
        esito = self._chiudi()
        self.assertEqual(self._foto(), prima)
        self.assertEqual(self._foto(self.compagna), compagna)
        self.assertEqual((esito["attivita"], esito["righe_scoperte"]), (1, 0))
        self.assertIsNone(esito["fattura_sdi_id"])
        self.assertIsNone(CorrezioniFattureRepository().aperta(self.fattura))

    def test_la_sorgente_corretta_cambia_la_fattura(self) -> None:
        prima = self._foto()
        self._apri()
        self._esegui(
            "UPDATE vendite.commesse_attivita SET quantita = quantita * 2 WHERE id = %s",
            [self.attivita],
        )
        self._chiudi()
        dopo = self._foto()
        self.assertEqual(dopo["imponibile"], prima["imponibile"] * 2)
        self.assertEqual(dopo["riepilogo"], dopo["imponibile"])
        self.assertEqual(dopo["rate"], dopo["totale"])
        self.assertEqual((dopo["stato"], dopo["numero"]), ("DEFINITIVA", prima["numero"]))

    def test_lotto_inviato_apre_un_tentativo_sdi(self) -> None:
        self._porta_lotto("INVIATA")
        self._apri()
        esito = self._chiudi()
        self.assertEqual(self._foto()["stato"], "INVIATA")
        fattura, stato = self._una(
            "SELECT t.fattura_id, s.codice_interno FROM vendite.fatture_sdi t"
            "  JOIN config.stati_sdi s ON s.id = t.stato_sdi_id WHERE t.id = %s",
            [esito["fattura_sdi_id"]],
        )
        self.assertEqual((fattura, stato), (self.fattura, "DA_INVIARE"))

    def test_si_stampa_solo_la_fattura_corretta(self) -> None:
        self._apri()
        self.assertIs(self._chiudi()["stampa_accodata"], True)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT sorgente_id, stato FROM vendite.fatture_stampa_coda WHERE lotto_id = %s",
                [self.lotto],
            )
            self.assertEqual(cur.fetchall(), [(self.fattura, "PENDING")])

    # Il plafond nasce DOPO l'apertura, piu' piccolo dell'imponibile: alla
    # chiusura la fattura prende il titolo e lo esaurisce.
    def test_plafond_insufficiente_non_ferma(self) -> None:
        imponibile = self._foto()["imponibile"]
        self.assertGreater(imponibile, Decimal(0))
        self._apri()
        self._titolo(imponibile / 2)
        esito = self._chiudi()
        self.assertEqual(esito["righe_scoperte"], 1)
        dopo = self._foto()
        self.assertEqual((dopo["stato"], dopo["righe"]), ("DEFINITIVA", 2))
        self.assertEqual(dopo["imponibile"], imponibile)
        self.assertEqual(dopo["rate"], dopo["totale"])

    def test_senza_righe_resta_aperta(self) -> None:
        self._apri()
        self._esegui(
            "UPDATE vendite.commesse_attivita SET stato_approvazione = 'RIFIUTATA' WHERE id = %s",
            [self.attivita],
        )
        self._rifiutato(lambda: self.service.chiudi(self.fattura), "E_FATTURA_SENZA_RIGHE")
        self.assertEqual(self._foto()["stato"], "DRAFT")
        self.assertIsNotNone(CorrezioniFattureRepository().aperta(self.fattura))

    def test_senza_step_emessa_non_si_chiude(self) -> None:
        self._apri()
        with patch.object(self.service.pipeline, "get_step_processes", return_value=[]):
            self._rifiutato(lambda: self.service.chiudi(self.fattura), "E_PIPELINE_NOT_FOUND")
        self.assertIsNotNone(CorrezioniFattureRepository().aperta(self.fattura))

    def test_in_correzione_non_si_stampa(self) -> None:
        builder = FatturaDocumentContextBuilder()
        builder.build_context(self.fattura, auth_user_id=self.utente)
        self._apri()
        self._rifiutato(
            lambda: builder.build_context(self.fattura, auth_user_id=self.utente),
            "E_CORREZIONE_GIA_APERTA",
        )

    # Scopo: la stampa vera della fattura, col solo disegno del PDF finto;
    #        `mentre` e' cio' che succede fra le letture e il salvataggio.
    def _stampa(self, mentre: Callable[[], Any] | None = None) -> dict[str, Any]:
        def _disegna(**_kwargs: Any) -> bytes:
            if mentre is not None:
                mentre()
            return b"%PDF"

        with connection.cursor() as cur:
            giudica_la_stampa_al_commit(cur)
        with patch(_RENDER, side_effect=_disegna):
            return self._doc_service().genera_documento(
                get_user_model().objects.get(pk=self.utente),
                emittente_fiscale_id=self.emittente,
                sorgente_tipo_id=self._sorgente_fattura(),
                sorgente_id=self.fattura,
            )

    def _doc_service(self) -> DocumentGenerationService:
        storage = MagicMock()
        storage.write.return_value = "fake://fattura.pdf"
        return DocumentGenerationService(storage=storage)

    def _sorgente_fattura(self) -> int:
        return self._una("SELECT id FROM config.sorgenti WHERE codice_interno = 'FATTURA'")[0]

    def _apri_e_chiudi(self) -> None:
        self._apri()
        self._chiudi()

    def test_la_fattura_corretta_si_ristampa(self) -> None:
        prima = self._stampa()
        self._apri_e_chiudi()
        dopo = self._stampa()
        versioni = [
            self._una(
                "SELECT versione_sorgente FROM documenti.documenti_generati WHERE id = %s",
                [stampa["id"]],
            )[0] for stampa in (prima, dopo)
        ]
        self.assertEqual(versioni, [0, 2])

    def test_stampa_cominciata_prima_non_si_salva(self) -> None:
        self._rifiutato(lambda: self._stampa(self._apri), "E_CORREZIONE_GIA_APERTA")
        self._rifiutato(lambda: self._stampa(self._apri_e_chiudi), "E_DOCUMENTI_SORGENTE_CAMBIATA")

    # La chiusura accoda la stampa; la riapertura, mentre si disegna, toglie la
    # riga presa: il rifiuto non ha dove scriversi, e il giro finisce lo stesso.
    def test_la_coda_lascia_la_riga_ritirata(self) -> None:
        self._apri_e_chiudi()
        repo = VenditePipelineRepository()
        with patch(_RENDER, side_effect=lambda **_k: self._apri() and b"%PDF"):
            esito = draina_coda_stampa(
                emittente_fiscale_id=self.emittente,
                utente_tecnico=get_user_model().objects.get(pk=self.utente),
                repo=repo, doc_service=self._doc_service(), stale_minuti=0,
            )
        self.assertEqual(
            {k: esito[k] for k in ("claimate", "fatto", "errore", "riprovabili", "ritirate")},
            {"claimate": 1, "fatto": 0, "errore": 0, "riprovabili": 0, "ritirate": 1},
        )

    def test_i_rifiuti_del_verbo_arrivano(self) -> None:
        self._rifiutato(lambda: self.service.apri(self.fattura, {"motivo": "  "}),
                        "E_CORREZIONE_MOTIVO_OBBLIGATORIO")
        self._rifiutato(lambda: self.service.apri(self.fattura, {"motivo": 3}),
                        "E_VENDITE_VALIDATION")
        self._rifiutato(lambda: self.service.chiudi(self.fattura), "E_CORREZIONE_NON_APERTA")

    def test_le_liste_portano_il_segno(self) -> None:
        def segni() -> tuple[set[int], set[int]]:
            lista, _ = FattureRepository().list_fatture(
                billing_account_id=self.ba, auth_user_id=self.utente, limit=50, offset=0)
            lotto, _ = VenditeRepository().list_lotto_fatture(
                lotto_id=self.lotto, stato_esecuzione=None, auth_user_id=self.utente,
                limit=50, offset=0)
            return ({r["id"] for r in lista if r["in_correzione"]},
                    {r["fattura_id"] for r in lotto if r["in_correzione"]})
        self.assertEqual(segni(), (set(), set()))
        self._apri()
        self.assertEqual(segni(), ({self.fattura}, {self.fattura}))


# Il mondo del pgTAP `vendite/test-accredito-kit-meta-v1`: una bolla di 10 kit,
# due pezzi a coefficiente 2 e 3, fatturati. Qui pero' le righe le scrive il
# SERVIZIO, come nel giro vero: la foto di partenza e' cio' che la chiusura
# deve rifare, colonne del kit comprese.
class CorrezioneKitENotaDbTests(_BaseCorrezione):
    def setUp(self) -> None:
        super().setUp()
        self.righe_service = FattureRigheService(VenditePipelineRepository())
        iva = self._iva_ordinaria()
        self.padre, c1, c2 = (
            self._una("SELECT dbops.fn_pgtap_crea_articolo(%s, false)::text", [f"BE-CORR-{k}"])[0]
            for k in ("PADRE", "C1", "C2")
        )
        self._esegui(
            "UPDATE catalogo.articoli SET iva_id = %s WHERE id = ANY(%s::uuid[])",
            [iva, [self.padre, c1, c2]],
        )
        self.commessa, emittente_sr, utility = self._una(
            "SELECT commessa_id, emittente_soggetto_ruolo_id, utility_id"
            "  FROM dbops.fn_pgtap_crea_commessa('BE kit', NULL, %s, p_con_sorgente_root => true)",
            [self.ba],
        )
        self._configura_importi(emittente_sr, utility)
        self.ddt, ddt_uid, self.ddt_riga = self._una(
            "SELECT ddt_id, ddt_uid::text, ddt_riga_id FROM dbops.fn_pgtap_crea_ddt_da_ordine("
            " 'BE kit', p_billing_account_id => %s, p_quantita => 10, p_prezzo => 12.50,"
            " p_articolo_id => %s::uuid, p_fatturazione_trigger => 'CONSEGNATO')",
            [self.ba, self.padre],
        )
        self.pezzi = [
            self._pezzo(articolo, qta, coeff, ddt_uid)
            for articolo, qta, coeff in ((c1, 20, 2), (c2, 30, 3))
        ]
        self.lotto, self.fattura = self._fattura_dal_giro()
        self._concedi_azione()

    # Scopo: l'attivita' di un pezzo del kit, col meta che scrive il push.
    def _pezzo(self, articolo: str, qta: int, coeff: int, ddt_uid: str) -> int:
        return self._una(
            "SELECT u.attivita_id FROM anagrafiche.billing_account ba,"
            "  catalogo.articoli a, vendite.fn_upsert_commessa_attivita("
            "    p_commessa_id => %(commessa)s,"
            "    p_segment_key => (script.fn_segment_key('DDT_VENDITA', %(uid)s, %(riga)s)"
            "                      || '#CMP:' || %(articolo)s)::varchar,"
            "    p_articolo_id => a.id, p_istanza_utility_id => ba.istanza_utility_id,"
            "    p_data_attivita => script.fn_data_operativa(), p_uom_id => a.uom_id,"
            "    p_quantita => %(qta)s,"
            "    p_competenza_mese => script.fn_mese_di(script.fn_data_operativa()),"
            "    p_competenza_dal => script.fn_mese_di(script.fn_data_operativa()),"
            "    p_competenza_al => script.fn_fine_mese_di(script.fn_data_operativa()),"
            "    p_prezzo_snapshot => 2.50, p_prezzo_base_snapshot => NULL,"
            "    p_origine_prezzo => NULL, p_tipo_variazione_applicata => NULL,"
            "    p_valore_variazione_applicata => NULL, p_promo_id => NULL,"
            "    p_contratto_id => NULL, p_categoria_cliente_id_snapshot => NULL,"
            "    p_classe_utenza_id_snapshot => NULL,"
            "    p_sorgente_tipo_id => (SELECT s.id FROM config.sorgenti s"
            "                            WHERE s.codice_interno = 'DDT_VENDITA'),"
            "    p_sorgente_chiave => %(uid)s, p_stato_approvazione => 'APPROVATA',"
            "    p_meta => jsonb_build_object('coeff_qta', %(coeff)s::int,"
            "       'componente_di', %(padre)s::text, 'esposizione', 'DESCRITTIVO',"
            "       'qta_padre', 10, 'uom_padre_id', a.uom_id)) u"
            " WHERE ba.id = %(ba)s AND a.id = %(articolo)s::uuid",
            {"commessa": self.commessa, "uid": ddt_uid, "riga": self.ddt_riga,
             "articolo": articolo, "qta": qta, "coeff": coeff, "padre": self.padre,
             "ba": self.ba},
        )[0]

    # Scopo: emette cio' che la commessa ha da emettere e lo porta a una
    #        fattura DEFINITIVA e numerata, coi passi della pipeline.
    def _fattura_dal_giro(self) -> tuple[int, int]:
        self.lotto, batch = self._una(
            "SELECT l.lotto_id, l.lock_batch_id::text FROM dbops.fn_pgtap_crea_lotto('BE kit',"
            "  'DRAFT', %s, (SELECT tipo_doc_fiscale_id FROM vendite.commesse_attivita"
            "                 WHERE id = %s), p_del_cliente => true) l",
            [self.ba, self.pezzi[0]],
        )
        self._esegui(
            "SELECT vendite.fn_emit_attivita_fatturabili_da_commessa(%s, true, false, NULL, %s::uuid)",
            [self.commessa, batch],
        )
        self._esegui(
            "UPDATE vendite.attivita_fatturabili SET lock_in_fatturazione = true,"
            "       lock_batch_id = emit_batch_id, stato_esecuzione = 'PENDING'"
            " WHERE emit_batch_id = %s::uuid AND fattura_riga_id IS NULL", [batch],
        )
        with self._unita_di_lavoro():
            self.righe_service.generate_fatture_righe(self.lotto)
        fattura = self._una(
            "SELECT fattura_id FROM vendite.fatturazione_lotti_fatture WHERE lotto_id = %s",
            [self.lotto],
        )[0]
        self._esegui(
            "SELECT vendite.fn_snapshot_indirizzi_fattura(%s),"
            "       vendite.fn_snapshot_intestazione_fattura(%s)", [fattura, fattura],
        )
        self._porta_lotto("EMESSA")
        self._esegui("SELECT vendite.fn_ricalcola_fattura(%s)", [fattura])
        self._esegui("SELECT vendite.fn_genera_scadenze_fattura(%s)", [fattura])
        self._esegui("SELECT vendite.fn_numera_fattura_opz_emessa(%s, false)", [fattura])
        self._esegui("SELECT vendite.fn_popola_fatture_rettifiche(%s)", [fattura])
        self._porta_lotto("DEFINITIVA")
        return self.lotto, fattura

    # Scopo: il reso di 3 kit, accreditato e fatturato: la nota di credito
    #        diventa cio' che si corregge.
    def _nota_di_credito(self) -> int:
        rettificata = self.fattura
        riga = self._una(
            "SELECT resi_riga_id FROM dbops.fn_pgtap_crea_reso('BE kit', %s, 3,"
            " p_ddt_riga_id => %s)", [self.ddt, self.ddt_riga],
        )[0]
        self._esegui("SELECT * FROM vendite.fn_accredita_riga_reso(%s)", [riga])
        self.lotto, self.fattura = self._fattura_dal_giro()
        return rettificata

    # Scopo: le righe in cio' che un kit e una rettifica portano di loro.
    # ⛔ Senza gli id: la rigenerazione ne scrive di nuovi.
    def _righe(self) -> list[tuple[Any, ...]]:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT riga_nr, articolo_id::text, descrizione, qta, prezzo_unitario, iva_id,"
                "       imponibile_riga, competenza_dal, competenza_al, kit_key,"
                "       kit_articolo_padre_id::text, kit_esposizione, kit_descrizione_padre,"
                "       kit_qta, kit_uom_id, riga_rettificata_id"
                "  FROM vendite.fatture_righe WHERE fattura_id = %s ORDER BY riga_nr",
                [self.fattura],
            )
            return cur.fetchall()

    def test_il_kit_si_rifa_uguale(self) -> None:
        prima, righe = self._foto(), self._righe()
        self.assertEqual([(r[3], r[13]) for r in righe], [(20, 10), (30, 10)])
        self.assertTrue(all(r[9] and r[10] == self.padre and r[12] for r in righe))
        self._apri()
        self.assertEqual(self._righe(), [])
        self.assertEqual(self._chiudi()["attivita"], 2)
        self.assertEqual(self._righe(), righe)
        self.assertEqual(self._foto(), prima)

    def test_un_pezzo_corretto_cambia_solo_la_sua_riga(self) -> None:
        prima, righe = self._foto(), self._righe()
        self._apri()
        self._esegui(
            "UPDATE vendite.commesse_attivita SET prezzo_snapshot = 4 WHERE id = %s",
            [self.pezzi[0]],
        )
        self._chiudi()
        dopo, nuove = self._foto(), self._righe()
        self.assertEqual(nuove[1], righe[1])
        self.assertEqual((nuove[0][4], nuove[0][13]), (4, 10))
        # 20 pezzi, 1,50 in piu' ciascuno.
        self.assertEqual(dopo["imponibile"], prima["imponibile"] + 30)
        self.assertEqual((dopo["riepilogo"], dopo["rate"]), (dopo["imponibile"], dopo["totale"]))

    # D-5: un kit si spezza come un'unita' sola.
    def test_il_plafond_spezza_il_kit_intero(self) -> None:
        prima = self._foto()
        self._apri()
        self._titolo(prima["imponibile"] / 2)
        self.assertEqual(self._chiudi()["righe_scoperte"], 2)
        dopo, righe = self._foto(), self._righe()
        self.assertEqual(sorted(r[13] for r in righe), [5, 5, 5, 5])
        self.assertEqual({r[9] for r in righe}, {righe[0][9]})
        self.assertEqual(
            (dopo["stato"], dopo["imponibile"], dopo["riepilogo"], dopo["rate"]),
            ("DEFINITIVA", prima["imponibile"], prima["imponibile"], dopo["totale"]),
        )

    def test_la_nota_di_credito_si_rifa_uguale(self) -> None:
        rettificata = self._nota_di_credito()
        prima, righe = self._foto(), self._righe()
        self.assertLess(prima["totale"], 0)
        self.assertEqual([(r[3], r[13]) for r in righe], [(-6, -3), (-9, -3)])
        self.assertTrue(all(r[15] for r in righe))
        legame = "SELECT array_agg(rettificata_id) FROM vendite.fatture_rettifiche WHERE fattura_id = %s"
        self.assertEqual(self._una(legame, [self.fattura])[0], [rettificata])
        self._apri()
        self.assertIsNone(self._una(legame, [self.fattura])[0])
        self._chiudi()
        self.assertEqual(self._righe(), righe)
        self.assertEqual(self._foto(), prima)
        self.assertEqual(self._una(legame, [self.fattura])[0], [rettificata])

    def test_la_fattura_rettificata_non_si_corregge(self) -> None:
        self.fattura = self._nota_di_credito()
        motivi = CorrezioniFattureRepository().situazione(self.fattura)["motivi"]
        # La nota numerata e' anche una successiva dello stesso cliente.
        self.assertEqual([m["codice"] for m in motivi],
                         ["E_CORREZIONE_ESISTE_SUCCESSIVA", "E_FATTURE_LEGAMI_FERMANO"])
        self._rifiutato(lambda: self.service.apri(self.fattura, {"motivo": "x"}),
                        "E_CORREZIONE_ESISTE_SUCCESSIVA")
