# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le sette liste figlie di un'edizione di workflow (liste 120-126, R-C1
#        di piano-migrazione-primevue-5, 2026-12-14) sul DB vero: la ricerca
#        trova ogni riga da ogni colonna accesa, ogni chiave della whitelist
#        ordina in SQL valido nei due versi, e lo step di un'altra edizione
#        e' un 404 e non una pagina vuota.
# Note: ⭐ Il mondo si COSTRUISCE sull'edizione preset di un tipo prestazione
#        che c'e' (come i flussi in `test_ricerca_full_db`): due step con codici
#        nuovi, un figlio per tipo sullo step A, e gli archi A→B. La regola di
#        generazione ha anche la gemella (da B) con destinazione NULL (colonna
#        nullable: e' un caso del modello, e il LEFT JOIN la deve tenere).
#        ⛔ I test coi mock non vedono le colonne, gli alias della pagina ne' i
#        JOIN: lo sa solo PostgreSQL.
# ------------------------------------------------------------
"""Indice test (su DB provvisto, `ZEROERP_TEST_DB_E2E=1`).

1. test_la_ricerca_trova_ogni_colonna_accesa
     per ognuna delle sette liste, cercare il valore di ogni colonna accesa
     a catalogo trova la riga costruita.
2. test_ogni_chiave_della_whitelist_ordina
     ogni chiave ordinabile, ascendente e discendente, e' SQL valido e la
     pagina porta tutte le righe del padre.
3. test_la_regola_senza_destinazione_resta_in_lista
     `template_flusso_dest_id` NULL: la riga c'e', col codice vuoto.
4. test_lo_step_di_un_altra_edizione_e_un_404
     lo step esiste ma non e' della definizione chiesta: E_DEFINIZIONE_NOT_FOUND.
"""

from __future__ import annotations

from unittest import TestCase

from django.db import connection

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_contesto_operatore,
    apri_transazione_annullata,
    richiedi_db_provvisto,
    valori_check,
    verifica_ricerca_colonna_per_colonna,
)
from apps.pratiche.db.definizioni_repository import LISTE_FIGLIE, DefinizioniRepository
from apps.pratiche.services import definizioni_service


class DefinizioniListeFiglieDbTests(TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.repo = DefinizioniRepository()
        with connection.cursor() as cur:
            apri_contesto_operatore(cur)
            self._costruisci_mondo(cur)

    # Scopo: due step sull'edizione preset di un tipo che c'e', un figlio per
    #        tipo sullo step A, gli archi A→B (e la regola senza destinazione).
    def _costruisci_mondo(self, cur) -> None:
        cur.execute(
            "SELECT wd.id, wd.tipo_prestazione_id, tp.descrizione"
            "  FROM pratiche.workflow_definizioni wd"
            "  JOIN pratiche.tipi_prestazione tp ON tp.id = wd.tipo_prestazione_id"
            " WHERE wd.emittente_fiscale_id IS NULL AND wd.stato = 'PUBBLICATA'"
            " ORDER BY wd.id LIMIT 1"
        )
        riga = cur.fetchone()
        self.assertIsNotNone(riga, "nessuna edizione preset su questo DB")
        self.definizione_id, tipo_id, self.tipo_descrizione = riga

        def step(codice: str, descrizione: str, sequenza: int) -> int:
            return self.repo.create_step(self.definizione_id, tipo_id, {
                "codice": codice, "descrizione": descrizione, "sequenza": sequenza,
            })

        self.step_a = step("RICLSTA", "Ricdescsta", 99001)
        self.step_b = step("RICLSTB", "Ricdescstb", 99002)

        cur.execute(
            "SELECT id, codice, descrizione FROM config.canali_pratiche"
            " WHERE attivo ORDER BY id LIMIT 1"
        )
        self.canale_id, self.canale_codice, self.canale_descrizione = cur.fetchone()
        cur.execute(
            "SELECT id, handler_key FROM pratiche.handler_flussi"
            " WHERE attivo ORDER BY id LIMIT 1"
        )
        handler_id, self.handler_key = cur.fetchone()
        cur.execute(
            "SELECT id, descrizione FROM config.unita_organizzative"
            " WHERE attivo ORDER BY id LIMIT 1"
        )
        uo_id, self.uo_descrizione = cur.fetchone()
        # ⚠️ Due istruzioni: il soggetto che la funzione inserisce non e' visibile
        #    a una JOIN nella stessa istruzione (snapshot dell'istruzione).
        cur.execute(
            "SELECT risorsa_umana_id, soggetto_id"
            "  FROM dbops.fn_pgtap_crea_operatore_umano('liste figlie workflow')"
        )
        risorsa_id, soggetto_id = cur.fetchone()
        cur.execute(
            "SELECT ragione_sociale_completa FROM anagrafiche.soggetti WHERE id = %s",
            [soggetto_id],
        )
        self.risorsa_display = cur.fetchone()[0]
        evento = sorted(valori_check(
            "pratiche.template_flussi_handler_eventi", "chk_tfhe_evento",
        ))[0]

        self.canale = self.repo.create_child("canali", self.step_a, {"canale_id": self.canale_id})
        self.handler = self.repo.create_child("handler_eventi", self.step_a, {
            "evento": evento, "handler_id": handler_id, "sequenza": 1,
        })
        self.competenza = self.repo.create_child("competenze", self.step_a, {
            "unita_organizzativa_id": uo_id, "risorsa_umana_id": risorsa_id,
        })
        self.prerequisito = self.repo.create_edge("prerequisiti", {
            "template_flusso_id": self.step_b, "prerequisito_id": self.step_a,
        })
        self.formula = self.repo.create_edge("formule_tempo", {
            "template_flusso_da_id": self.step_a, "template_flusso_a_id": self.step_b,
            "giorni_esecuzione": 5, "giorni_warning": 3, "giorni_critico": 1,
            "tipo_prestazione_id": tipo_id,
        })
        self.regola = self.repo.create_edge("regole_generazione", {
            "template_flusso_origine_id": self.step_a, "template_flusso_dest_id": self.step_b,
            "tipo_prestazione_dest_id": tipo_id,
        })
        # Origine B: una regola per (origine, tipo destinazione, esito).
        self.regola_senza_dest = self.repo.create_edge("regole_generazione", {
            "template_flusso_origine_id": self.step_b, "tipo_prestazione_dest_id": tipo_id,
        })

    # Scopo: la pagina di una lista figlia come la chiede il service, col padre
    #        giusto per la lista.
    def _pagina(self, tipo: str, **opzioni) -> tuple[list[dict], int]:
        opzioni.setdefault("limit", 200)
        opzioni.setdefault("offset", 0)
        if LISTE_FIGLIE[tipo].per_step:
            padre = self.step_b if tipo == "prerequisiti" else self.step_a
            return definizioni_service.pagina_figli_step(tipo, self.definizione_id, padre, **opzioni)
        return definizioni_service.pagina_figli_definizione(tipo, self.definizione_id, **opzioni)

    def test_la_ricerca_trova_ogni_colonna_accesa(self) -> None:
        casi = (
            ("steps", "pratiche.definizione_step", self.step_a,
             {"codice": "RICLSTA", "descrizione": "Ricdescsta"}),
            ("canali", "pratiche.step_canali", self.canale,
             {"canale_codice": self.canale_codice, "canale_descrizione": self.canale_descrizione}),
            ("handler_eventi", "pratiche.step_handler_eventi", self.handler,
             {"handler_key": self.handler_key}),
            ("competenze", "pratiche.step_competenze", self.competenza,
             {"unita_organizzativa_descrizione": self.uo_descrizione,
              "risorsa_umana_display": self.risorsa_display}),
            ("prerequisiti", "pratiche.step_prerequisiti", self.prerequisito,
             {"prerequisito_codice": "RICLSTA"}),
            ("formule_tempo", "pratiche.definizione_formule_tempo", self.formula,
             {"template_flusso_da_codice": "RICLSTA", "template_flusso_a_codice": "RICLSTB"}),
            ("regole_generazione", "pratiche.definizione_regole_generazione", self.regola,
             {"template_flusso_origine_codice": "RICLSTA",
              "tipo_prestazione_dest_descrizione": self.tipo_descrizione,
              "template_flusso_dest_codice": "RICLSTB"}),
        )
        with connection.cursor() as cur:
            for tipo, lista, riga_id, valori in casi:
                verifica_ricerca_colonna_per_colonna(
                    self, cur, lista, riga_id, valori,
                    lambda t, tipo=tipo: self._pagina(tipo, search=t)[0],
                )

    def test_ogni_chiave_della_whitelist_ordina(self) -> None:
        for tipo, spec in LISTE_FIGLIE.items():
            totale_atteso = self._pagina(tipo)[1]
            self.assertGreater(totale_atteso, 0, tipo)
            for chiave in spec.ordine:
                for verso in ("asc", "desc"):
                    with self.subTest(lista=tipo, chiave=chiave, verso=verso):
                        righe, totale = self._pagina(tipo, order_by=chiave, order_dir=verso)
                        self.assertEqual(totale, totale_atteso)
                        self.assertEqual(len(righe), totale_atteso)

    def test_la_regola_senza_destinazione_resta_in_lista(self) -> None:
        righe = {r["id"]: r for r in self._pagina("regole_generazione")[0]}
        self.assertIn(self.regola_senza_dest, righe)
        self.assertIsNone(righe[self.regola_senza_dest]["template_flusso_dest_codice"])
        self.assertEqual(righe[self.regola]["template_flusso_dest_codice"], "RICLSTB")

    def test_lo_step_di_un_altra_edizione_e_un_404(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT id FROM pratiche.template_flussi WHERE definizione_id <> %s"
                " ORDER BY id LIMIT 1",
                [self.definizione_id],
            )
            riga = cur.fetchone()
        self.assertIsNotNone(riga, "nessuno step di un'altra edizione su questo DB")
        with self.assertRaises(ServiceError) as ctx:
            definizioni_service.pagina_figli_step(
                "canali", self.definizione_id, riga[0], limit=50, offset=0,
            )
        self.assertEqual(ctx.exception.code, "E_DEFINIZIONE_NOT_FOUND")
