# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il LINK documento → pratica (`pratiche.pratiche_sorgenti`) sul DB
#        vero: chi lo scrive (`PraticheRepository.upsert_pratica_sorgente`) e
#        chi lo legge (il reverse per sorgente, i lettori del preventivo ROOT e
#        dell'ordine COLLEGATO, il documento per flusso del percorso e della coda).
# Note: ⭐ Giro P.1 di brief-db-sorgente-documento-e-riga (2026-11-08): la
#        chiave del documento sta in `sorgente_id` (ordine, commessa) oppure in
#        `sorgente_uid uuid` (preventivo), mai tutte e due; la sceglie il BB DB
#        `script.fn_sorgente_provenienza`. I due rami si COSTRUISCONO qui: un
#        preventivo (uid) e un ordine (id), ciascuno citato sia con l'id sia
#        con l'uid.
#        ⛔ I test coi mock vedono il nome del parametro, non se la colonna
#        esiste, se il cast regge o se l'ON CONFLICT trova il suo vincolo: lo
#        sa solo PostgreSQL (BE-P.1-a … -c del §8.16).
# ------------------------------------------------------------
"""Indice test (su DB provvisto, `ZEROERP_TEST_DB_E2E=1`).

1. test_preventivo_root_a_chiave_uid
     il ROOT del preventivo sta in `sorgente_uid`; riscritto dall'id è lo
     stesso link (ON CONFLICT); i lettori del preventivo lo trovano.
2. test_ordine_collegato_a_chiave_id
     il COLLEGATO dell'ordine sta in `sorgente_id`; il reverse lo trova
     dall'id e dall'uid; `get_ordine_id_by_pratica` dà l'ordine.
3. test_codice_che_non_e_un_tipo
     un codice fuori catalogo è `E_SORG_CONF` dal BB, non un link muto.
4. test_percorso_e_coda_proiettano_il_documento_del_flusso
     su un flusso vero, percorso e coda proiettano il documento ancorato a
     quel flusso (vista DB), e i passi senza flusso restano senza. Lo stesso
     flusso dice chi l'ha in carico, nel percorso e nella lista pratiche.
5. test_un_ramo_chiuso_chiude_anche_i_passi_che_ne_dipendono
     smistato in soli servizi: conferma ordine E invio commessa sono
     RAMO_CHIUSO; con la merce sono percorribile e futuro.
6. test_la_priorita_si_aggiorna
"""

from __future__ import annotations

from typing import Any
from unittest import TestCase

from django.db import DatabaseError, connection, transaction

from apps.config.sorgenti import SORGENTE_ORDINE_VENDITA, SORGENTE_PREVENTIVO
from apps.core.tests._helpers.perimetro_admin_globale_di_prova import perimetro_admin_globale_di_prova
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto
from apps.pratiche.db.pratiche_repository import PraticheRepository
from apps.pratiche.types import RUOLO_LINK_COLLEGATO, RUOLO_LINK_ROOT
from apps.vendite.db.ordini_repository import OrdiniRepository
from apps.vendite.db.preventivi_repository import PreventiviRepository


_TIPO_PRESTAZIONE = "PREVENTIVI"


class LinkPraticaSorgenteDbTests(TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto("script.fn_sorgente_provenienza(character varying,text)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.repo = PraticheRepository()
        with connection.cursor() as cur:
            cur.execute(
                "SELECT preventivo_id, preventivo_uid::text"
                "  FROM dbops.fn_pgtap_crea_preventivo('link pratica preventivo')"
            )
            self.preventivo_id, self.preventivo_uid = cur.fetchone()
            # Il tipo PER CODICE, quello del percorso pratica dei preventivi
            # (seed `pratiche/tipi_prestazione.csv`), mai «il primo per id».
            cur.execute(
                "SELECT id FROM pratiche.tipi_prestazione"
                " WHERE codice = %s AND attivo",
                [_TIPO_PRESTAZIONE],
            )
            tipo_prestazione = cur.fetchone()
        self.assertIsNotNone(tipo_prestazione, f"tipo di prestazione {_TIPO_PRESTAZIONE} assente")
        # La pratica nasce dal verbo DB, che scrive il ROOT del preventivo.
        self.pratica_id = PreventiviRepository().genera_pratica_da_preventivo(
            preventivo_id=self.preventivo_id,
            tipo_prestazione_id=int(tipo_prestazione[0]),
        )

    # Scopo: i link della pratica per tipo, con le due chiavi come stanno.
    def _link(self, codice: str) -> list[tuple[int | None, str | None, str]]:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT ps.sorgente_id, ps.sorgente_uid::text, ps.ruolo_link"
                "  FROM pratiche.pratiche_sorgenti ps"
                "  JOIN config.sorgenti s ON s.id = ps.sorgente_tipo_id"
                " WHERE ps.pratica_id = %s AND s.codice_interno = %s"
                " ORDER BY ps.id",
                [self.pratica_id, codice],
            )
            return [tuple(r) for r in cur.fetchall()]

    # 1. Il preventivo: chiave uid.
    def test_preventivo_root_a_chiave_uid(self) -> None:
        atteso = [(None, self.preventivo_uid, RUOLO_LINK_ROOT)]
        self.assertEqual(self._link(SORGENTE_PREVENTIVO), atteso)
        # Riscritto dall'uid e dall'id: la stessa coppia, lo stesso link.
        for chiave in (self.preventivo_uid, str(self.preventivo_id)):
            self.repo.upsert_pratica_sorgente(
                pratica_id=self.pratica_id, sorgente_codice=SORGENTE_PREVENTIVO,
                sorgente_chiave=chiave, ruolo_link=RUOLO_LINK_ROOT,
            )
        self.assertEqual(self._link(SORGENTE_PREVENTIVO), atteso)

        prev_repo = PreventiviRepository()
        self.assertEqual(
            prev_repo.get_pratica_id_by_preventivo_root(self.preventivo_id), self.pratica_id,
        )
        self.assertEqual(
            prev_repo.get_preventivo_id_by_pratica_root(self.pratica_id), self.preventivo_id,
        )
        # Senza flusso il reverse per-flusso non trova niente, ma esegue.
        self.assertIsNone(prev_repo.get_flusso_id_by_preventivo_root(self.preventivo_id))
        self.assertEqual(
            self.repo.get_pratica_id_by_sorgente(
                sorgente_codice=SORGENTE_PREVENTIVO, sorgente_chiave=str(self.preventivo_id),
            ),
            self.pratica_id,
        )

    # 2. L'ordine: chiave id.
    def test_ordine_collegato_a_chiave_id(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT ordine_id, ordine_uid::text"
                "  FROM dbops.fn_pgtap_crea_ordine('link pratica ordine')"
            )
            ordine_id, ordine_uid = cur.fetchone()
        self.repo.upsert_pratica_sorgente(
            pratica_id=self.pratica_id, sorgente_codice=SORGENTE_ORDINE_VENDITA,
            sorgente_chiave=str(ordine_id), ruolo_link=RUOLO_LINK_COLLEGATO,
        )
        self.assertEqual(
            self._link(SORGENTE_ORDINE_VENDITA), [(int(ordine_id), None, RUOLO_LINK_COLLEGATO)],
        )
        for chiave in (str(ordine_id), ordine_uid):
            self.assertEqual(
                self.repo.get_pratica_id_by_sorgente(
                    sorgente_codice=SORGENTE_ORDINE_VENDITA, sorgente_chiave=chiave,
                    ruolo_link=RUOLO_LINK_COLLEGATO,
                ),
                self.pratica_id,
            )
        # Il ruolo filtra: l'ordine non è ROOT.
        self.assertIsNone(
            self.repo.get_pratica_id_by_sorgente(
                sorgente_codice=SORGENTE_ORDINE_VENDITA, sorgente_chiave=str(ordine_id),
                ruolo_link=RUOLO_LINK_ROOT,
            ),
        )
        self.assertEqual(
            OrdiniRepository().get_ordine_id_by_pratica(self.pratica_id), int(ordine_id),
        )

    # 3. Un codice che non è un tipo: lo ferma il BB, con il suo codice.
    def test_codice_che_non_e_un_tipo(self) -> None:
        # Savepoint: l'errore del DB non deve abortire la transazione del test.
        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
            self.repo.upsert_pratica_sorgente(
                pratica_id=self.pratica_id, sorgente_codice="NON_UN_TIPO",
                sorgente_chiave=self.preventivo_uid,
            )
        self.assertIn("E_SORG_CONF", str(ctx.exception))
        # Nessun link muto: la pratica ha ancora il solo ROOT del preventivo.
        self.assertEqual(self._link(SORGENTE_PREVENTIVO), [(None, self.preventivo_uid, RUOLO_LINK_ROOT)])

    # 4. Il percorso e la coda: il documento per flusso dalla vista DB
    #    `script.vw_flusso_doc_sorgente` (giro Z.1, BE-Z.1-a), eseguiti
    #    davvero SU UN FLUSSO: la pratica appena generata non ne ha (nascono
    #    in lavorazione), e senza flusso la LATERAL non legge niente. Il
    #    mondo: un operatore di fixture, il primo passo del percorso come
    #    flusso DA_ESEGUIRE assegnato a lui (livello ASSEGNATO della coda), il
    #    ROOT del preventivo ancorato a quel flusso. La regola d'ancora la
    #    prova il pgTAP della vista; qui il cablaggio: entrambe le query
    #    proiettano il documento del flusso, e solo su quel flusso.
    def test_percorso_e_coda_proiettano_il_documento_del_flusso(self) -> None:
        primo_passo = self.repo.get_percorso_pratica(self.pratica_id)[0]
        with connection.cursor() as cur:
            cur.execute(
                "SELECT risorsa_umana_id"
                "  FROM dbops.fn_pgtap_crea_operatore_umano('link pratica coda')"
            )
            risorsa_umana_id = int(cur.fetchone()[0])
            cur.execute(
                "SELECT emittente_fiscale_id FROM pratiche.pratiche WHERE id = %s",
                [self.pratica_id],
            )
            emittente_fiscale_id = int(cur.fetchone()[0])
        flusso_id = self.repo.create_flusso({
            "pratica_id": self.pratica_id,
            "template_flusso_id": primo_passo["template_flusso_id"],
            "stato_id": self.repo.resolve_stato_flusso("DA_ESEGUIRE"),
            "risorsa_umana_id": risorsa_umana_id,
            "sequenza": primo_passo["sequenza"],
        })
        self.repo.upsert_pratica_sorgente(
            pratica_id=self.pratica_id, sorgente_codice=SORGENTE_PREVENTIVO,
            sorgente_chiave=self.preventivo_uid, ruolo_link=RUOLO_LINK_ROOT,
            flusso_id=flusso_id,
        )

        percorso = self.repo.get_percorso_pratica(self.pratica_id)
        col_flusso = [p for p in percorso if p["flusso_id"] == flusso_id]
        self.assertEqual(len(col_flusso), 1, "il passo del flusso, una volta sola")
        self.assertIs(col_flusso[0]["doc_risolto"], True)
        self.assertIsNotNone(col_flusso[0]["doc_sorgente_descrizione"])
        # Chi ha in carico il passo: lo stesso nome del dettaglio flusso.
        with connection.cursor() as cur:
            cur.execute(
                "SELECT s.ragione_sociale_completa"
                "  FROM anagrafiche.risorse_umane ru"
                "  JOIN anagrafiche.soggetti s ON s.id = ru.soggetto_id"
                " WHERE ru.id = %s",
                [risorsa_umana_id],
            )
            operatore = cur.fetchone()[0]
        self.assertTrue(operatore)
        self.assertEqual(col_flusso[0]["risorsa_umana_display"], operatore)
        self.assertIsNone(col_flusso[0]["unita_organizzativa_descrizione"])
        # La lista: in carico a chi ha lo step aperto. La pratica in se' non ha
        # un responsabile, e non lo prende dallo step.
        # Qui si provano le colonne, non lo scope.
        @perimetro_admin_globale_di_prova()
        def in_lista() -> dict[str, Any]:
            righe, _ = self.repo.list_pratiche(
                emittente_fiscale_id=emittente_fiscale_id, auth_user_id=1,
                limit=200, offset=0, order_by="in_carico_display", order_dir="asc",
                search=codice,
            )
            return next(r for r in righe if r["id"] == self.pratica_id)

        with connection.cursor() as cur:
            cur.execute("SELECT codice FROM pratiche.pratiche WHERE id = %s", [self.pratica_id])
            codice = cur.fetchone()[0]
        riga = in_lista()
        self.assertEqual(riga["in_carico_display"], operatore)
        self.assertEqual(riga["passi_da_assegnare"], 0)
        self.assertIsNone(riga["risorsa_umana_display"])
        self.repo.update_flusso(flusso_id, {"risorsa_umana_id": None})
        riga = in_lista()
        self.assertIsNone(riga["in_carico_display"])
        self.assertEqual(riga["passi_da_assegnare"], 1)
        self.repo.update_flusso(flusso_id, {"risorsa_umana_id": risorsa_umana_id})
        # I passi senza flusso non ereditano il documento della pratica.
        for passo in percorso:
            if passo["flusso_id"] is None:
                self.assertIsNone(passo["risorsa_umana_display"], passo["template_flusso_id"])
                self.assertIsNone(passo["doc_risolto"], passo["template_flusso_id"])

        coda = [
            c for c in self.repo.list_coda_lavoro(risorsa_umana_id, emittente_fiscale_id)
            if c["flusso_id"] == flusso_id
        ]
        self.assertEqual(len(coda), 1, "il flusso assegnato e' in coda, una volta sola")
        self.assertIs(coda[0]["doc_risolto"], True)
        self.assertEqual(
            coda[0]["doc_sorgente_descrizione"], col_flusso[0]["doc_sorgente_descrizione"],
        )

    # Scopo: porta a COMPLETATO, con l'esito dato, un passo del percorso.
    def _completa(self, codice: str, esito: str) -> int:
        passo = self._ramo_e_id(codice)
        flusso_id = self.repo.create_flusso({
            "pratica_id": self.pratica_id,
            "template_flusso_id": passo["template_flusso_id"],
            "stato_id": self.repo.resolve_stato_flusso("DA_ESEGUIRE"),
            "sequenza": passo["sequenza"],
        })
        with connection.cursor() as cur:
            for stato, valore in (("IN_CORSO", None), ("COMPLETATO", esito)):
                cur.execute(
                    "UPDATE pratiche.flussi SET stato_id = %s, esito = %s WHERE id = %s",
                    [self.repo.resolve_stato_flusso(stato), valore, flusso_id],
                )
        return flusso_id

    def _ramo_e_id(self, codice: str) -> dict[str, Any]:
        return next(
            p for p in self.repo.get_percorso_pratica(self.pratica_id)
            if p["template_flusso_codice"] == codice
        )

    # 5. Il ramo chiuso si propaga. Fino al 2026-12-30 si guardava il solo
    #    prerequisito diretto: dopo «Solo servizi» l'invio della commessa
    #    restava FUTURO, cioe' annunciato e mai raggiungibile.
    def test_un_ramo_chiuso_chiude_anche_i_passi_che_ne_dipendono(self) -> None:
        for codice in ("RICHIESTA_CLIENTE", "PREVENTIVAZIONE", "APPROVAZIONE_CLIENTE"):
            self._completa(codice, "POSITIVO")
        self.assertEqual(self._ramo_e_id("CONFERMA_ORDINE")["ramo"], "FUTURO")
        for esito, conferma, invio in (
            ("MERCE_PRESENTE", "PERCORRIBILE", "FUTURO"),
            ("SOLO_SERVIZI", "RAMO_CHIUSO", "RAMO_CHIUSO"),
        ):
            with self.subTest(esito=esito):
                punto = transaction.savepoint_create()
                self._completa("SMISTAMENTO", esito)
                self.assertEqual(self._ramo_e_id("CONFERMA_ORDINE")["ramo"], conferma)
                self.assertEqual(self._ramo_e_id("INVIO_COMMESSA")["ramo"], invio)
                transaction.savepoint_rollback(punto)

    # 6. La priorita' si scrive davvero (fino al 2026-12-30 non era fra i
    #    campi aggiornabili, e la scheda la perdeva dicendo «salvata»).
    def test_la_priorita_si_aggiorna(self) -> None:
        nuova = self.repo.resolve_priorita_pratica("ALTA")
        self.repo.update_pratica(self.pratica_id, {"priorita_id": nuova})
        with connection.cursor() as cur:
            cur.execute("SELECT priorita_id FROM pratiche.pratiche WHERE id = %s", [self.pratica_id])
            self.assertEqual(cur.fetchone()[0], nuova)
