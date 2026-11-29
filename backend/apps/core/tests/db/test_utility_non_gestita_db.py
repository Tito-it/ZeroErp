# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: «Un'azienda tratta solo le utility che gestisce», dal service VERO
#        sul DB vero, una strada per test (D-BE-1 e §13 di
#        brief-db-utility-gestite-dall-emittente): creazione del cliente,
#        matrice categoria/listino, listino, registro e lotto di fatturazione
#        su un'utility che l'azienda non gestisce escono come
#        `E_UTILITY_NON_GESTITA` col campo `utility_id`.
# Note: ⭐ PERCHE' SUL DB. Il BB riconosce il vincolo dal NOME, e le sette FK
#       sono DIFFERITE: un mock non vede ne' il nome che arriva ne' QUANDO.
#       In autocommit il rifiuto arriva a fine istruzione; qui la transazione
#       del test e' annullata e non committa mai, quindi si rende IMMEDIATA la
#       sola FK della strada (`SET CONSTRAINTS <fk> IMMEDIATE`): le altre
#       differite del mondo costruito (l'istanza che vuole il suo BA al COMMIT,
#       la chiave unica del cliente) restano dove il modello le mette.
#       Il mondo si COSTRUISCE: l'azienda da
#       `dbops.fn_pgtap_crea_emittente_operatore` gestisce ogni utility ammessa
#       per EF; il test gliene TOGLIE una (dal service, come il super admin), e
#       su quella scrive col contesto del suo operatore. Opt-in
#       `ZEROERP_TEST_DB_E2E=1`.
#       ⭐ IL RIFIUTO AL COMMIT DI UN `atomic` (test 6 e 7, 2026-11-29). Dove il
#       service scrive dentro un `transaction.atomic()` (registri,
#       `_resolve_lotto`), in esercizio la FK risponde all'USCITA del blocco,
#       non all'istruzione. Nel test l'`atomic` del service e' un savepoint, e
#       un savepoint non giudica le differite: si finge il solo `atomic` del
#       modulo sotto esame (`_CommitSimulato`), che all'uscita del blocco fa
#       quello che farebbe il COMMIT su quella FK. La FK resta DIFFERITA per
#       tutto il blocco: se la traduzione avvolgesse la sola istruzione, il
#       rifiuto le uscirebbe da sotto e il test sarebbe rosso.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) UtilityNonGestitaDbTests.test_crea_cliente — `fk_emittenti_fiscali_ba_utility_gestita`
   (il legame scritto da z90 nella madre `fn_crea_cliente`)
2) UtilityNonGestitaDbTests.test_matrice_categoria_listino — `fk_categorie_clienti_listini_utility_gestita`
3) UtilityNonGestitaDbTests.test_listino — `fk_listini_utility_gestita`
4) UtilityNonGestitaDbTests.test_registro — `fk_registri_fatturazione_utility_gestita`
   (dentro l'`atomic` del service)
5) UtilityNonGestitaDbTests.test_lotto_di_fatturazione — `fk_fatturazione_lotti_utility_gestita`
   letto dal ramo di dominio della pipeline
6) UtilityNonGestitaDbTests.test_registro_al_commit — lo stesso rifiuto all'USCITA dell'`atomic`
   del service, tradotto dal `try` che lo avvolge
7) UtilityNonGestitaDbTests.test_lotto_al_commit — `run_pipeline` vero: il rifiuto all'uscita
   dell'`atomic` di `_resolve_lotto` esce `E_UTILITY_NON_GESTITA`, non `E_PIPELINE`
8) UtilityNonGestitaDbTests.test_dry_run_di_uno_step — la prova non committa, ma prima di
   annullare giudica le differite: esce lo stesso errore del giro vero
9) UtilityNonGestitaDbTests.test_dry_run_completo — `run_lotto_until_done` in prova: esito
   `ERRORE` col codice del giro vero, non «COMPLETATO»
"""
from __future__ import annotations

import unittest
import uuid
from collections.abc import Iterator
from contextlib import contextmanager
from unittest.mock import patch

from django.db import IntegrityError, connection, transaction

from apps.anagrafiche.services.emittenti_fiscali_service import (
    EmittentiFiscaliUtilitiesService,
)
from apps.core.services.fuso_aziendale import oggi_aziendale
from apps.core.services.service_errors import ServiceError
from apps.core.services.utility_gestita import E_UTILITY_NON_GESTITA
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


# Scopo: il modulo `transaction` di UN service, con l'`atomic` che all'uscita
#        del blocco giudica la FK come il COMMIT. Il resto (`set_rollback`, ...)
#        e' quello vero.
# ⚠️ Si sostituisce il nome `transaction` del solo modulo sotto esame, non
#    `django.db.transaction`: gli `atomic` del test e degli altri moduli
#    restano quelli veri.
class _CommitSimulato:
    def __init__(self, vincolo: str) -> None:
        self._vincolo = vincolo

    def __getattr__(self, nome: str):
        return getattr(transaction, nome)

    @contextmanager
    def atomic(self, *args, **kwargs) -> Iterator[None]:
        with transaction.atomic(*args, **kwargs):
            yield
            with connection.cursor() as cur:
                cur.execute(f"SET CONSTRAINTS {self._vincolo} IMMEDIATE")


class UtilityNonGestitaDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_utilities_emittente(bigint, varchar)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT emittente_fiscale_id, soggetto_ruolo_id, auth_user_id"
                "  FROM dbops.fn_pgtap_crea_emittente_operatore('UNG')"
            )
            emittente_id, sr_id, operatore = cur.fetchone()
            self.emittente_id, self.sr_id = int(emittente_id), int(sr_id)
            self.operatore = int(operatore)
            # Un'utility che l'azienda gestisce, con una tipologia di listino
            # attiva (i due test dei listini) e senza PDP (la creazione
            # manuale di un cliente su un'utility col PDP e' rifiutata prima).
            cur.execute(
                """
                SELECT efu.id, efu.utility_id, min(ltu.tipologia_id)
                  FROM anagrafiche.emittenti_fiscali_utilities efu
                  JOIN config.utilities u ON u.id = efu.utility_id AND NOT u.richiede_pdp
                  JOIN config.listini_tipologie_utilities ltu
                    ON ltu.utility_id = efu.utility_id AND ltu.attivo
                 WHERE efu.emittente_soggetto_ruolo_id = %s
                 GROUP BY efu.id, efu.utility_id
                 ORDER BY efu.utility_id
                 LIMIT 1
                """,
                [self.sr_id],
            )
            riga = cur.fetchone()
            if riga is None:
                self.skipTest(
                    "nessuna utility ammessa per EF, senza PDP e con una tipologia di listino attiva",
                )
            record_id, utility_id, tipologia_id = riga
            self.record_id = int(record_id)
            self.utility_id, self.tipologia_id = int(utility_id), int(tipologia_id)
        self._togli_utility()

    # Scopo: il super admin toglie l'utility all'azienda, poi il contesto
    #        torna all'operatore dell'azienda, che scrive.
    def _togli_utility(self) -> None:
        with connection.cursor() as cur:
            apri_super_admin_costruito(cur, etichetta="utility non gestita admin")
            # Anche il builder del super admin chiude i vincoli: si riapre la
            # finestra, perche' nel test della matrice la riga e' gia' usata
            # dal listino (la sua FK resta in sospeso e non si giudica mai).
            cur.execute("SET CONSTRAINTS ALL DEFERRED")
        EmittentiFiscaliUtilitiesService().elimina_record(self.emittente_id, self.record_id)
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.operatore)

    # Scopo: rende immediata la SOLA FK della strada: il rifiuto arriva a fine
    #        istruzione, come in autocommit, dentro la traduzione del service.
    # ⚠️ Prima tutto DIFFERITO: i builder chiudono i vincoli con
    #    `SET CONSTRAINTS ALL IMMEDIATE`, che vale fino alla fine della
    #    transazione, e farebbe rispondere prima vincoli che in autocommit
    #    rispondono solo al COMMIT (es. gli indirizzi richiesti del ruolo).
    @staticmethod
    def _immediata(vincolo: str) -> None:
        with connection.cursor() as cur:
            cur.execute("SET CONSTRAINTS ALL DEFERRED")
            cur.execute(f"SET CONSTRAINTS {vincolo} IMMEDIATE")

    # Scopo: tutte le differite restano differite: il rifiuto puo' arrivare
    #        solo dove il test lo fa arrivare (l'uscita dell'`atomic`).
    @staticmethod
    def _differite() -> None:
        with connection.cursor() as cur:
            cur.execute("SET CONSTRAINTS ALL DEFERRED")

    def _assert_non_gestita(self, errore: ServiceError) -> None:
        self.assertEqual(E_UTILITY_NON_GESTITA, errore.code)
        self.assertEqual("utility_id", errore.context.get("field"))

    def test_crea_cliente(self) -> None:
        from apps.anagrafiche.services.clienti_service import ClientiService

        with connection.cursor() as cur:
            cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('UNG cliente')")
            soggetto_id = cur.fetchone()[0]
            cur.execute("SELECT min(id) FROM anagrafiche.categorie_clienti WHERE attivo")
            categoria_id = cur.fetchone()[0]
        self._immediata("anagrafiche.fk_emittenti_fiscali_ba_utility_gestita")
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            ClientiService().crea_cliente({
                "soggetto_id": str(soggetto_id),
                "utility_id": self.utility_id,
                "ba_categoria_cliente_id": categoria_id,
            }, auth_user_id=self.operatore)
        self._assert_non_gestita(ctx.exception)

    def test_matrice_categoria_listino(self) -> None:
        from apps.anagrafiche.services.categorie_clienti_listini_service import (
            CategorieClientiListiniService,
        )

        # Il listino della riga si costruisce mentre l'azienda gestisce ancora
        # l'utility (il builder chiude i vincoli da se'): l'utility si
        # riattiva, il listino nasce, l'utility si toglie di nuovo. La FK del
        # listino resta differita e non si giudica mai (transazione annullata).
        with connection.cursor() as cur:
            apri_super_admin_costruito(cur, etichetta="utility non gestita riattiva")
        self.record_id = int(
            EmittentiFiscaliUtilitiesService().crea_record(
                self.emittente_id, {"utility_id": self.utility_id},
            )["id"]
        )
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.operatore)
            cur.execute(
                "SELECT listino_id FROM dbops.fn_pgtap_crea_listino(%s, 'UNG matrice')",
                [self.utility_id],
            )
            listino_id = cur.fetchone()[0]
            cur.execute("SELECT min(id) FROM anagrafiche.categorie_clienti WHERE attivo")
            categoria_id = cur.fetchone()[0]
        self._togli_utility()
        self._immediata("anagrafiche.fk_categorie_clienti_listini_utility_gestita")
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            CategorieClientiListiniService().create_matrice({
                "categoria_cliente_id": categoria_id,
                "utility_id": self.utility_id,
                "emittente_soggetto_ruolo_id": self.sr_id,
                "listino_id": listino_id,
                "valido_dal": oggi_aziendale().isoformat(),
            })
        self._assert_non_gestita(ctx.exception)

    def test_listino(self) -> None:
        from apps.vendite.services.listini_service import fn_create_listino

        self._immediata("vendite.fk_listini_utility_gestita")
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            fn_create_listino({
                "codice": f"UNG-{uuid.uuid4().hex[:8]}",
                "descrizione": "Listino su utility non gestita",
                "utility_id": self.utility_id,
                "tipologia_id": self.tipologia_id,
                "emittente_soggetto_ruolo_id": self.sr_id,
            })
        self._assert_non_gestita(ctx.exception)

    def test_registro(self) -> None:
        from apps.config.sorgenti import SORGENTE_DDT_VENDITA
        from apps.vendite.services.registri_service import RegistriService

        self._immediata("vendite.fk_registri_fatturazione_utility_gestita")
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            RegistriService().create_registro(self.sr_id, {
                "codice": f"UNG{uuid.uuid4().hex[:6]}",
                "descrizione": "Registro su utility non gestita",
                "famiglia_documento": SORGENTE_DDT_VENDITA,
                "utility_id": self.utility_id,
            })
        self._assert_non_gestita(ctx.exception)

    def test_lotto_di_fatturazione(self) -> None:
        from apps.vendite.db.pipeline_repository import VenditePipelineRepository
        from apps.vendite.services.pipeline_runner import LottoPipelineRunner

        with connection.cursor() as cur:
            cur.execute("SELECT min(id) FROM config.tipi_doc_fiscale")
            tipo_doc_fiscale_id = cur.fetchone()[0]
        self._immediata("vendite.fk_fatturazione_lotti_utility_gestita")
        with self.assertRaises(IntegrityError) as ctx, transaction.atomic():
            VenditePipelineRepository().get_or_create_lotto(
                lotto_id=None,
                competenza_mese=oggi_aziendale().replace(day=1),
                tipo_doc_fiscale_id=tipo_doc_fiscale_id,
                utility_id=self.utility_id,
                billing_account_id=None,
                emittente_soggetto_ruolo_id=self.sr_id,
                lock_batch_id=str(uuid.uuid4()),
                meta=None,
                tipo_lotto="MASSIVO",
            )
        # Il ramo di dominio della pipeline: prima era `E_PIPELINE`.
        errore = LottoPipelineRunner._errore_di_dominio_dal_database(
            ctx.exception, lotto_id=None, tipo_lotto="MASSIVO",
        )
        self.assertIsNotNone(errore)
        self._assert_non_gestita(errore)

    def test_registro_al_commit(self) -> None:
        from apps.config.sorgenti import SORGENTE_DDT_VENDITA
        from apps.vendite.services.registri_service import RegistriService

        self._differite()
        commit = _CommitSimulato("vendite.fk_registri_fatturazione_utility_gestita")
        with self.assertRaises(ServiceError) as ctx, transaction.atomic(), \
                patch("apps.vendite.services.registri_service.transaction", commit):
            RegistriService().create_registro(self.sr_id, {
                "codice": f"UNC{uuid.uuid4().hex[:6]}",
                "descrizione": "Registro su utility non gestita, al commit",
                "famiglia_documento": SORGENTE_DDT_VENDITA,
                "utility_id": self.utility_id,
            })
        self._assert_non_gestita(ctx.exception)

    # Scopo: i parametri di un giro sull'utility tolta all'azienda.
    def _params_lotto(self, *, dry_run: bool = False):
        from apps.vendite.services.pipeline_runner import LottoPipelineParams

        with connection.cursor() as cur:
            cur.execute("SELECT min(id) FROM config.tipi_doc_fiscale")
            tipo_doc_fiscale_id = cur.fetchone()[0]
        return LottoPipelineParams(
            competenza_mese=oggi_aziendale().replace(day=1),
            tipo_doc_fiscale_id=tipo_doc_fiscale_id,
            utility_id=self.utility_id,
            emittente_soggetto_ruolo_id=self.sr_id,
            lock_batch_id=str(uuid.uuid4()),
            tipo_lotto="MASSIVO",
            dry_run=dry_run,
        )

    def test_lotto_al_commit(self) -> None:
        from apps.vendite.services.pipeline_runner import LottoPipelineRunner

        params = self._params_lotto()
        self._differite()
        commit = _CommitSimulato("vendite.fk_fatturazione_lotti_utility_gestita")
        with self.assertRaises(ServiceError) as ctx, transaction.atomic(), \
                patch("apps.vendite.services.pipeline_runner.transaction", commit):
            LottoPipelineRunner().run_pipeline(params)
        self._assert_non_gestita(ctx.exception)

    # ⭐ I due dry-run (verifica del 2026-11-29, §13.6 del brief). Qui nessun
    #    `atomic` si finge: la prova e' una transazione che non committa, come
    #    quella del test, e il lotto sull'utility tolta resta in sospeso fino
    #    al giudizio che la prova fa prima di annullare. Senza quel giudizio la
    #    prova passava e il giro vero si fermava.
    def test_dry_run_di_uno_step(self) -> None:
        from apps.vendite.services.pipeline_runner import LottoPipelineRunner

        self._differite()
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            LottoPipelineRunner().run_pipeline(self._params_lotto(dry_run=True))
        self._assert_non_gestita(ctx.exception)

    def test_dry_run_completo(self) -> None:
        from apps.vendite.services.pipeline_runner import LottoPipelineRunner

        self._differite()
        with transaction.atomic():
            esito = LottoPipelineRunner().run_lotto_until_done(self._params_lotto(dry_run=True))
        self.assertEqual("ERRORE", esito["motivo_stop"])
        self.assertEqual(E_UTILITY_NON_GESTITA, esito["errore"]["code"])
        self.assertEqual(["utility_id"], esito["errore"]["fields"])
