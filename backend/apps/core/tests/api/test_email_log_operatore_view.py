# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La lista del log email dell'operatore (`GET /core/email/log/`) passa
#        al repository cio' che la lista configurabile manda: ordinamento
#        compreso.
# Note: Repository mockato, nessun DB. Il perimetro (chi vede quale riga) lo
#       prova `core/tests/db/test_email_bozza_invio_db` n. 4.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) test_l_ordinamento_della_colonna_arriva_al_repository
   ⛔ Fino al 2026-09-26 `order_by`/`order_dir` erano ignorati in silenzio.
2) test_senza_verso_il_registro_si_apre_dal_piu_recente
   Default `data_insert DESC`, come la gemella admin.
3) test_il_documento_si_indica_col_codice_del_tipo
   `sorgente_codice` lo traduce il BB delle sorgenti; la chiave passa com'e'.
4) test_un_tipo_di_documento_sconosciuto_e_un_400_sul_campo
   Mai una lista vuota che sembrerebbe «nessuna mail».
5) test_tipo_e_chiave_del_documento_vanno_insieme
6) test_solo_le_mie_filtra_sull_autore_che_chiede
"""

import json
from unittest.mock import MagicMock, patch

from django.test import SimpleTestCase
from rest_framework.test import APIRequestFactory

from apps.core.api.email_views import EmailLogOperatoreListView
from apps.core.services.error_manager import ServiceError

_REPO = "apps.core.api.email_views.EmailRepository"
_SORGENTI = "apps.core.api.email_views.SorgentiRepository"


class EmailLogOperatoreViewTests(SimpleTestCase):

    # Scopo: chiama la view con la query data; torna gli argomenti di list_logs.
    def _chiama(self, query: str, *, sorgente: dict | None = None) -> dict:
        with patch(_REPO, autospec=True) as repo, patch(_SORGENTI, autospec=True) as sorgenti:
            repo.return_value.list_logs.return_value = ([], 0)
            sorgenti.return_value.get_sorgente_attiva.return_value = sorgente
            richiesta = APIRequestFactory().get(f"/api/v1/core/email/log/{query}")
            view = EmailLogOperatoreListView()
            view.request = view.initialize_request(richiesta)
            view.request.user = MagicMock(id=5)
            risposta = view.get(view.request)
        self.assertEqual(json.loads(risposta.content)["data"]["count"], 0)
        return repo.return_value.list_logs.call_args.kwargs

    # 1. La colonna cliccata ordina davvero.
    def test_l_ordinamento_della_colonna_arriva_al_repository(self):
        kwargs = self._chiama("?order_by=destinatario&order_dir=asc&limit=10&offset=20")
        self.assertEqual(kwargs["order_by"], "destinatario")
        self.assertEqual(kwargs["order_dir"], "asc")
        self.assertEqual((kwargs["limit"], kwargs["offset"]), (10, 20))

    # 2. Un registro si legge dal piu' recente. ⭐ Senza verso la view passa
    #    `None` (dal 2026-09-26 `parse_list_params` non inventa piu' "asc"):
    #    il DESC lo applica `EmailRepository.list_logs`, in una sede sola —
    #    prima lo forzava anche la view, con un `or "desc"` gemello.
    def test_senza_verso_il_registro_si_apre_dal_piu_recente(self):
        kwargs = self._chiama("")
        self.assertEqual(kwargs["order_by"], "data_insert")
        self.assertIsNone(kwargs["order_dir"])

    # 3. Il FE dice il documento col codice del tipo e la sua chiave: l'id del
    #    tipo lo da' il BB delle sorgenti, la chiave arriva al repository com'e'.
    def test_il_documento_si_indica_col_codice_del_tipo(self):
        kwargs = self._chiama(
            "?sorgente_codice=PREVENTIVO&sorgente_id=42",
            sorgente={"id": 7, "codice": "Preventivo", "key_selector": "uid", "target_table": None},
        )
        self.assertEqual((kwargs["sorgente_tipo_id"], kwargs["sorgente_chiave"]), (7, "42"))

    # 4. Codice sconosciuto (o sorgente spenta): 400 sul campo, e il registro
    #    non si legge.
    def test_un_tipo_di_documento_sconosciuto_e_un_400_sul_campo(self):
        with self.assertRaises(ServiceError) as ctx:
            self._chiama("?sorgente_codice=NON_ESISTE&sorgente_id=42", sorgente=None)
        self.assertEqual(ctx.exception.code, "E_EMAIL_OP")
        self.assertEqual(ctx.exception.context["field"], "sorgente_codice")

    # 5. Un tipo senza chiave sarebbe «le mail di tutti gli ordini»; una chiave
    #    senza tipo non si legge. Il campo segnato e' quello che manca.
    def test_tipo_e_chiave_del_documento_vanno_insieme(self):
        for query, manca in (
            ("?sorgente_codice=PREVENTIVO", "sorgente_id"),
            ("?sorgente_id=42", "sorgente_codice"),
        ):
            with self.subTest(manca=manca), self.assertRaises(ServiceError) as ctx:
                self._chiama(query)
            self.assertEqual(ctx.exception.context["field"], manca)

    # 6. «Solo le mie» e' un filtro sull'autore, ed e' chi fa la richiesta.
    def test_solo_le_mie_filtra_sull_autore_che_chiede(self):
        self.assertEqual(self._chiama("?solo_mie=true")["creato_da_user_id"], 5)
        self.assertIsNone(self._chiama("")["creato_da_user_id"])
