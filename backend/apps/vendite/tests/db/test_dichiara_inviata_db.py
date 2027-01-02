# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: «Dichiara inviata» DAL SERVICE sul DATABASE PROVVISTO
#        (brief-area-clienti-fatture-e-saldi §8 punto 11): la giuntura fra il
#        verbo `vendite.fn_dichiara_fatture_inviate`, il suo check e il
#        service, sulla fattura e sul lotto.
# Note: ⭐ CASI COSTRUITI, in transazione annullata, col mondo dei pgTAP. Le
#       regole del verbo (ogni rifiuto, la traccia, il permesso) le prova il
#       pgTAP `vendite/test-dichiara-fatture-inviate-v1`: qui si prova cio' che
#       lui non vede, cioe' firme, tipi e la strada del lotto.
#       Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) test_la_fattura_dichiarata — il tentativo scritto; il dettaglio dice prima «si puo'» e
   dopo «gia' inviata»; la seconda dichiarazione e' rifiutata col suo codice
2) test_il_lotto_tutte_o_nessuna — una fattura senza numero ferma il lotto e niente e'
   scritto; il lotto di sole numerate le dichiara tutte
3) test_il_lotto_che_non_c_e_e_quello_vuoto — 404 e 400, senza arrivare al verbo
"""
from __future__ import annotations

import unittest
from typing import Any

from django.db import Error as DbError
from django.db import connection, transaction

from apps.core.db._helpers import row_to_dict
from apps.core.services.db_error_fields import db_error_code
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)
from apps.vendite.db.dichiara_inviata_repository import DichiaraInviataRepository
from apps.vendite.services.dichiara_inviata_service import (
    AZIONE_DICHIARA_INVIATE,
    DichiaraInviataService,
)

_CHIAVE = "vendite.fatture.dichiara_inviata_reason."


class DichiaraInviataDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.mondo = self._uno("SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('dichiara be')")
        self.operatore = self.mondo["operatore_auth_user_id"]
        self._uno("SELECT dbops.fn_pgtap_concedi_azione(%s, %s)", self.operatore, AZIONE_DICHIARA_INVIATE)
        self.service = DichiaraInviataService()
        self.repo = DichiaraInviataRepository()

    # Scopo: una lettura a una riga, da operatore del mondo.
    def _uno(self, sql: str, *params: Any) -> dict[str, Any]:
        with connection.cursor() as cur:
            if hasattr(self, "operatore"):
                apri_contesto_su(cur, self.operatore)
            cur.execute(sql, list(params))
            riga = row_to_dict(cur)
        assert riga is not None
        return riga

    # Scopo: una fattura emessa del mondo; `numerata` le da' il numero dal
    #        contatore del suo registro, come la numerazione.
    def _fattura(self, etichetta: str, *, numerata: bool) -> int:
        fattura_id = self._uno(
            "SELECT f.fattura_id FROM dbops.fn_pgtap_crea_fattura(%s, 'EMESSA', %s) f",
            etichetta, self.mondo["billing_account_id"],
        )["fattura_id"]
        if numerata:
            self._uno(
                "UPDATE vendite.fatture f "
                "   SET anno = EXTRACT(YEAR FROM f.data)::smallint, "
                "       numero = vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA') "
                " WHERE f.id = %s RETURNING f.numero",
                fattura_id,
            )
        return fattura_id

    # Scopo: un lotto del mondo con quelle fatture dentro.
    def _lotto(self, etichetta: str, fattura_ids: list[int]) -> int:
        lotto_id = self._uno(
            "SELECT l.lotto_id FROM dbops.fn_pgtap_crea_lotto(%s, 'EMESSA', %s) l",
            etichetta, self.mondo["billing_account_id"],
        )["lotto_id"]
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.operatore)
            cur.execute(
                "INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id, stato_doc_fiscale_id) "
                "SELECT %s, f.id, f.stato_doc_fiscale_id FROM vendite.fatture f WHERE f.id = ANY(%s)",
                [lotto_id, fattura_ids],
            )
        return lotto_id

    # Scopo: il codice con cui una chiamata e' rifiutata. In un savepoint suo:
    #        l'errore del DB interrompe la transazione che lo contiene.
    def _rifiuto(self, chiama) -> str | None:
        try:
            with transaction.atomic():
                chiama()
        except ServiceError as exc:
            return exc.code
        except DbError as exc:
            return db_error_code(exc)
        self.fail("la chiamata doveva essere rifiutata")

    def _motivi(self, fattura_id: int) -> list[tuple[str, str]]:
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.operatore)
        return [(m["codice"], m["reason_key"]) for m in self.repo.situazione(fattura_id)["motivi"]]

    def _agisce(self) -> None:
        with connection.cursor() as cur:
            apri_contesto_su(cur, self.operatore)

    def test_la_fattura_dichiarata(self) -> None:
        fattura_id = self._fattura("be numerata", numerata=True)
        self.assertEqual(self._motivi(fattura_id), [])

        self._agisce()
        esito = self.service.dichiara_fattura(fattura_id)
        self.assertEqual(set(esito), {"fattura_id", "fattura_sdi_id", "tentativo_num"})
        self.assertEqual((esito["fattura_id"], esito["tentativo_num"]), (fattura_id, 1))
        self.assertIsInstance(esito["fattura_sdi_id"], int)

        self.assertEqual(
            self._motivi(fattura_id), [("E_DICHIARA_INVIATA_GIA_INVIATA", f"{_CHIAVE}fattura_gia_inviata")],
        )
        self._agisce()
        self.assertEqual(
            self._rifiuto(lambda: self.service.dichiara_fattura(fattura_id)), "E_DICHIARA_INVIATA_GIA_INVIATA",
        )

    def test_il_lotto_tutte_o_nessuna(self) -> None:
        numerata = self._fattura("be lotto numerata", numerata=True)
        senza = self._fattura("be lotto senza numero", numerata=False)
        self.assertEqual(
            self._motivi(senza), [("E_DICHIARA_INVIATA_SENZA_NUMERO", f"{_CHIAVE}fattura_senza_numero")],
        )
        misto = self._lotto("be lotto misto", [numerata, senza])
        self._agisce()
        self.assertEqual(
            self._rifiuto(lambda: self.service.dichiara_lotto(misto, auth_user_id=self.operatore)),
            "E_DICHIARA_INVIATA_SENZA_NUMERO",
        )
        # Niente e' scritto: la numerata si puo' ancora dichiarare.
        self.assertEqual(self._motivi(numerata), [])

        # Una fattura sta in un lotto solo: il lotto di sole numerate e' un altro.
        prima = self._fattura("be lotto prima", numerata=True)
        seconda = self._fattura("be lotto seconda", numerata=True)
        pieno = self._lotto("be lotto pieno", [prima, seconda])
        self._agisce()
        esito = self.service.dichiara_lotto(pieno, auth_user_id=self.operatore)
        self.assertEqual(esito["lotto_id"], pieno)
        self.assertEqual(sorted(f["fattura_id"] for f in esito["fatture"]), sorted([prima, seconda]))
        for fattura_id in (prima, seconda):
            self.assertEqual(self._motivi(fattura_id)[0][0], "E_DICHIARA_INVIATA_GIA_INVIATA")
        # Il lotto misto non ne e' toccato.
        self.assertEqual(self._motivi(numerata), [])

    def test_il_lotto_che_non_c_e_e_quello_vuoto(self) -> None:
        self._agisce()
        self.assertEqual(
            self._rifiuto(lambda: self.service.dichiara_lotto(999_999_999, auth_user_id=self.operatore)),
            "E_LOTTO_NON_TROVATO",
        )
        vuoto = self._lotto("be lotto vuoto", [])
        self._agisce()
        self.assertEqual(
            self._rifiuto(lambda: self.service.dichiara_lotto(vuoto, auth_user_id=self.operatore)),
            "E_VENDITE_VALIDATION",
        )
