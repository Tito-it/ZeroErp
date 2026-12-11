# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La scelta di un indirizzo dell'anagrafica su un documento di vendita
#        chiede LETTURA su `anagrafiche.indirizzo` (D-SO-16,
#        brief-db-be-fe-permessi-sotto-oggetti §5.8), su tutti i documenti
#        della factory `build_indirizzi_documento_views` e dal percorso reale
#        (URL -> catena dei permessi -> view).
# Note: I livelli si mettono nella cache dei permessi della richiesta, al posto
#       del database: la catena e il BB sono quelli veri. Si mocka il service.
# ------------------------------------------------------------

"""
Indice test (1..2):
 1. test_la_scelta_segue_la_lettura_sull_indirizzo
 2. test_l_una_tantum_non_chiede_l_indirizzo
"""

import json
from unittest.mock import patch

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.core.tests._helpers.operatore_di_prova import operatore_di_prova

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_PERMESSI = "apps.core.api.permissions"

# (rotta, oggetto del documento, service)
_DOCUMENTI = (
    ("preventivi", "preventivo", "preventivi_service"),
    ("offerte", "offerta_commerciale", "offerte_service"),
    ("ordini", "ordine", "ordini_service"),
    ("ddt", "ddt", "ddt_service"),
    ("contratti", "contratto", "contratti_service"),
)
_SCELTA = {"tipo_indirizzo_id": 1, "origine_indirizzo_id": 5}
_UNA_TANTUM = {"tipo_indirizzo_id": 1, "snapshot": {"via": "Via Roma 1"}}


class IndirizziDocumentoPermessiApiTests(JwtMockedApiTest):

    # Scopo: la POST di un operatore con TUTTO sul documento e `livello` su
    #        `anagrafiche.indirizzo`; torna la risposta e il mock del service.
    def _post(self, rotta: str, oggetto: str, service: str, corpo: dict, livello: str):
        cache = {
            "is_super_admin": False,
            "ruolo_applicativo": "OPERATORE",
            f"oggetto:vendite.{oggetto}": "TUTTO",
            "oggetto:anagrafiche.indirizzo": livello,
        }
        with (
            patch(_AUTH, return_value=(operatore_di_prova(user_id=7), None)),
            patch(f"{_PERMESSI}.ZeroERPPermission._get_cache", return_value=cache),
            patch(f"{_PERMESSI}.PermissionResolver.get_area_schema_db", return_value="vendite"),
            patch(f"apps.vendite.services.{service}.upsert_indirizzo", return_value={"id": 9}) as upsert,
        ):
            resp = self.client.post(
                f"/api/v1/vendite/{rotta}/3/indirizzi/",
                data=json.dumps(corpo), content_type="application/json",
            )
        return resp, upsert

    # 1.
    def test_la_scelta_segue_la_lettura_sull_indirizzo(self):
        for documento in _DOCUMENTI:
            for livello in ("TUTTO", "LETTURA"):
                with self.subTest(documento=documento[0], livello=livello):
                    resp, upsert = self._post(*documento, _SCELTA, livello)
                    self.assertEqual(resp.status_code, 200, resp.content)
                    upsert.assert_called_once()
            with self.subTest(documento=documento[0], livello="BLOCCATO"):
                resp, upsert = self._post(*documento, _SCELTA, "BLOCCATO")
                self.assertEqual(resp.status_code, 403, resp.content)
                self.assertEqual(resp.json()["error"]["code"], "E_PERMESSO_NEGATO")
                upsert.assert_not_called()

    # 2. I dati li porta chi chiama: dall'anagrafica non esce niente.
    def test_l_una_tantum_non_chiede_l_indirizzo(self):
        for documento in _DOCUMENTI:
            for corpo in (_UNA_TANTUM, {**_UNA_TANTUM, "origine_indirizzo_id": None}):
                with self.subTest(documento=documento[0], corpo=corpo):
                    resp, upsert = self._post(*documento, corpo, "BLOCCATO")
                    self.assertEqual(resp.status_code, 200, resp.content)
                    upsert.assert_called_once()
