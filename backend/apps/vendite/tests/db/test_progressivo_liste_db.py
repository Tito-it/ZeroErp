# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le liste di `vendite` che mostrano il numero di un documento lo
#        ordinano per anno, serie e progressivo, non per il testo
#        (brief-db-progressivo-numerico-sui-documenti §5, BB
#        `colonna_progressivo`).
# Note: ⭐ Sul DATABASE VERO, con la lettura del repository: una colonna che la
#        vista non espone e' un 500 al primo click sull'intestazione, e nessun
#        test sulla stringa lo vede.
#        ⭐ I documenti se li costruisce il test: nove ordini numerati con una
#        cifra, il decimo dopo l'aumento a due («10» come testo viene prima di
#        «9»), l'undicesimo col numero scritto da fuori, senza progressivo.
#        Le altre liste si provano sulla SOLA esecuzione nei due versi:
#        l'ordine fra le righe lo provano i pgTAP `test-progressivo-liste-v1` e
#        `test-progressivo-liste-miste-v1`, con la stessa espressione.
# ------------------------------------------------------------
"""Indice test (DB provvisto, `ZEROERP_TEST_DB_E2E=1`).

  1. test_gli_ordini_seguono_la_progressione_nei_due_versi
  2. test_il_testo_da_solo_sbaglierebbe
  3. test_la_situazione_aperta_segue_la_progressione_nei_due_versi
  4. test_bolle_resi_e_code_si_ordinano_per_numero
  5. test_i_cruscotti_si_ordinano_per_numero
  6. test_i_gruppi_di_un_lotto_si_ordinano_per_numero
"""

from __future__ import annotations

from typing import Any
from unittest import TestCase

from django.db import connection

from apps.core.tests.db_e2e import (
    apri_operatore_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)
from apps.vendite.db.ddt_repository import DdtRepository
from apps.vendite.db.ordini_repository import OrdiniRepository
from apps.vendite.db.resi_repository import ResiRepository
from apps.vendite.db.vendite_repository import VenditeRepository

_VERSI = ("asc", "desc")

# Il registro degli ordini dell'azienda del test: non ha ancora numerato, quindi
# le cifre si possono scegliere.
_SQL_CIFRE_REGISTRO = """
    UPDATE vendite.registri_fatturazione r SET lunghezza_numero = %s
     WHERE r.famiglia_documento = 'ORDINE_VENDITA'
       AND r.emittente_soggetto_ruolo_id = %s
"""

_SQL_CREA_ORDINE = "SELECT ordine_id FROM dbops.fn_pgtap_crea_ordine(%s, 'DRAFT', %s)"

# Un ordine col numero scritto da chi lo crea: il registro non lo numera, e il
# progressivo resta vuoto (D-PN-6).
_SQL_ORDINE_DA_FUORI = """
    INSERT INTO vendite.ordini
           (soggetto_ruolo_id, billing_account_id, utility_id, valuta_id, emittente_fiscale_id, numero)
    SELECT o.soggetto_ruolo_id, o.billing_account_id, o.utility_id, o.valuta_id,
           o.emittente_fiscale_id, 'A-DA-FUORI'
      FROM vendite.ordini o WHERE o.id = %s
    RETURNING id
"""


class ProgressivoListeDbTests(TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            self.utente = apri_operatore_costruito(cur)
            cur.execute(
                "SELECT billing_account_id, emittente_soggetto_ruolo_id "
                "FROM dbops.fn_pgtap_crea_mondo_cliente('progressivo liste be')"
            )
            self.billing_account_id, emittente_sr_id = cur.fetchone()
            cur.execute("SELECT script.fn_data_operativa()")
            self.oggi = cur.fetchone()[0]

            # Nove ordini con una cifra, il decimo con due.
            self.ordini: list[int] = []
            cur.execute(_SQL_CIFRE_REGISTRO, [1, emittente_sr_id])
            for i in range(1, 10):
                cur.execute(_SQL_CREA_ORDINE, [f"progr liste be {i}", self.billing_account_id])
                self.ordini.append(int(cur.fetchone()[0]))
            cur.execute(_SQL_CIFRE_REGISTRO, [2, emittente_sr_id])
            cur.execute(_SQL_CREA_ORDINE, ["progr liste be 10", self.billing_account_id])
            self.ordini.append(int(cur.fetchone()[0]))
            cur.execute(_SQL_ORDINE_DA_FUORI, [self.ordini[0]])
            self.da_fuori = int(cur.fetchone()[0])

    def _ordini(self, order_by: str, order_dir: str) -> list[int]:
        righe, totale = OrdiniRepository().list_ordini(
            billing_account_id=self.billing_account_id,
            auth_user_id=self.utente,
            limit=50, offset=0,
            order_by=order_by, order_dir=order_dir,
        )
        self.assertEqual(totale, 11, "la lista non vede gli undici ordini del test")
        return [int(r["id"]) for r in righe]

    def test_gli_ordini_seguono_la_progressione_nei_due_versi(self) -> None:
        # In su: 1 … 10, e il numero da fuori in fondo.
        self.assertEqual(self._ordini("numero", "asc"), [*self.ordini, self.da_fuori])
        # In giu': 10 … 1, e il numero da fuori ANCORA in fondo (D-PN-3).
        self.assertEqual(self._ordini("numero", "desc"), [*reversed(self.ordini), self.da_fuori])

    # Il controllo del controllo: gli stessi ordini, messi in fila per il TESTO
    # del numero, non seguono la progressione. Se questo test diventa rosso i
    # dati non provano piu' niente (e il test 1 passerebbe anche col difetto).
    def test_il_testo_da_solo_sbaglierebbe(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT id FROM vendite.ordini WHERE id = ANY(%s) ORDER BY numero",
                [self.ordini],
            )
            per_testo = [int(r[0]) for r in cur.fetchall()]
        self.assertNotEqual(per_testo, self.ordini)

    # Una lista MISTA, coi documenti del test: tipo, poi la progressione, poi
    # il testo. L'operatore del test vede la sola sua azienda, quindi nell'area
    # degli ordini ci sono gli undici del test.
    def test_la_situazione_aperta_segue_la_progressione_nei_due_versi(self) -> None:
        def aperti(verso: str) -> list[int]:
            righe, _totale = VenditeRepository().list_dash_aperto_documenti(
                area="ORDINE_VENDITA", fase=None, ritardo_giorni=None,
                order_by="codice", order_dir=verso, limit=50, offset=0,
            )
            return [int(r["documento_id"]) for r in righe]

        self.assertEqual(aperti("asc"), [*self.ordini, self.da_fuori])
        self.assertEqual(aperti("desc"), [*reversed(self.ordini), self.da_fuori])

    def _esegue(self, lettura: Any, chiavi: tuple[str, ...], **kwargs: Any) -> None:
        for chiave in chiavi:
            for verso in _VERSI:
                with self.subTest(lettura=lettura.__name__, order_by=chiave, order_dir=verso):
                    lettura(order_by=chiave, order_dir=verso, limit=5, offset=0, **kwargs)

    def test_bolle_resi_e_code_si_ordinano_per_numero(self) -> None:
        self._esegue(
            DdtRepository().list_ddt, ("numero", "ordine_origine_numero"),
            auth_user_id=self.utente,
        )
        resi = ResiRepository()
        self._esegue(resi.list_resi, ("numero", "ddt_origine_numero"), auth_user_id=self.utente)
        for coda in (resi.list_da_accreditare, resi.list_da_riconsegnare):
            self._esegue(coda, ("reso_numero", "ddt_numero"), auth_user_id=self.utente)

    def test_i_cruscotti_si_ordinano_per_numero(self) -> None:
        repo = VenditeRepository()
        mese = self.oggi.replace(day=1)
        self._esegue(
            repo.list_dash_aperto_documenti, ("codice",),
            area=None, fase=None, ritardo_giorni=None,
        )
        self._esegue(repo.list_dash_backlog_documenti, ("codice",), classe=None, area=None)
        self._esegue(
            repo.list_dash_competenza_attivita, ("commessa_codice",),
            competenza_mese=mese, stadio=None, solo_ritardo=False,
        )
        self._esegue(
            repo.list_dash_competenza_residui, ("commessa_codice",), competenza_mese=mese,
        )
        self._esegue(
            repo.list_dash_competenza_commesse, ("commessa_codice",),
            competenza_mese=mese, stadio=None, solo_ritardo=False,
        )
        self._esegue(
            repo.list_dash_competenza_gruppi, ("riferimento", "commessa_codice"),
            competenza_mese=mese, stadio=None,
        )
        # Gli ordinamenti di partenza passano dagli stessi spareggi.
        for lettura, filtri in (
            (repo.list_dash_competenza_attivita, {"stadio": None, "solo_ritardo": False}),
            (repo.list_dash_competenza_residui, {}),
            (repo.list_dash_competenza_commesse, {"stadio": None, "solo_ritardo": False}),
        ):
            with self.subTest(lettura=lettura.__name__, order_by=None):
                lettura(competenza_mese=mese, limit=5, offset=0, **filtri)

    def test_i_gruppi_di_un_lotto_si_ordinano_per_numero(self) -> None:
        repo = VenditeRepository()
        with connection.cursor() as cur:
            cur.execute("SELECT max(id) FROM vendite.fatturazione_lotti")
            lotto_id = cur.fetchone()[0] or 0
        for chiave in ("riferimento", "commessa_codice", None):
            for verso in _VERSI:
                with self.subTest(sort_by=chiave, sort_dir=verso):
                    repo.list_lotto_gruppi(
                        lotto_id=lotto_id, auth_user_id=self.utente,
                        sort_by=chiave, sort_dir=verso, limit=5, offset=0,
                    )
