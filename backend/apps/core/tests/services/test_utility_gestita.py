# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unit del BB `utility_gestita` (D-BE-1 di
#        brief-db-utility-gestite-dall-emittente): la voce delle mappe dei
#        figli, il riconoscimento delle sette FK per nome, il context manager
#        che lascia passare ogni altro IntegrityError. Nessun DB: l'errore e'
#        il finto fedele di `db_error_fakes`. Il trasporto vero (QUANDO arriva
#        il rifiuto della FK differita) lo prova `test_utility_non_gestita_db`.
# ------------------------------------------------------------
"""
Indice test:
1) la voce: codice, messaggio a catalogo, campo `utility_id`.
2) `voci_utility_non_gestita` rifiuta un nome che non e' fra i sette, e l'elenco vuoto.
3) ognuna delle sette FK -> E_UTILITY_NON_GESTITA col campo.
4) word boundary: `fk_listini_utility` (la FK verso config.utilities) non e' riconosciuta.
5) un errore che non e' un IntegrityError -> None.
6) il context manager traduce le sette FK e rilancia intatto ogni altro IntegrityError.
7) i sette nomi sono quelli della mappa del lato padre (una sede sola).
"""
from __future__ import annotations

from unittest import TestCase

from django.db import DatabaseError, IntegrityError

from apps.core.services.error_messages_fallback import USER_MESSAGE_FALLBACK
from apps.core.services.service_errors import ServiceError
from apps.core.services.utility_gestita import (
    E_UTILITY_NON_GESTITA,
    FK_UTILITY_NON_GESTITA,
    VINCOLI_UTILITY_GESTITA,
    errore_utility_non_gestita,
    utility_gestita_tradotta,
    voci_utility_non_gestita,
)
from apps.core.tests.db_error_fakes import make_integrity_error


class UtilityGestitaTests(TestCase):

    def test_voce(self) -> None:
        self.assertEqual(
            (E_UTILITY_NON_GESTITA, USER_MESSAGE_FALLBACK[E_UTILITY_NON_GESTITA], "utility_id"),
            FK_UTILITY_NON_GESTITA,
        )
        self.assertNotIn("%s", FK_UTILITY_NON_GESTITA[1])

    def test_voci_solo_dei_sette(self) -> None:
        self.assertEqual(
            {"fk_listini_utility_gestita": FK_UTILITY_NON_GESTITA},
            voci_utility_non_gestita("fk_listini_utility_gestita"),
        )
        with self.assertRaisesRegex(ValueError, "vincoli_utility_gestita_ignoti"):
            voci_utility_non_gestita("fk_listini_utility")
        with self.assertRaisesRegex(ValueError, "vincoli_utility_gestita_ignoti"):
            voci_utility_non_gestita()

    def test_ognuna_delle_sette(self) -> None:
        for vincolo in VINCOLI_UTILITY_GESTITA:
            with self.subTest(vincolo=vincolo):
                errore = errore_utility_non_gestita(
                    make_integrity_error("23503", vincolo=vincolo), context={"x": 1},
                )
                self.assertIsNotNone(errore)
                self.assertEqual(E_UTILITY_NON_GESTITA, errore.code)
                self.assertEqual("utility_id", errore.context["field"])
                self.assertEqual(1, errore.context["x"])

    def test_word_boundary(self) -> None:
        self.assertIsNone(
            errore_utility_non_gestita(make_integrity_error("23503", vincolo="fk_listini_utility")),
        )

    def test_non_integrity_error(self) -> None:
        self.assertIsNone(
            errore_utility_non_gestita(DatabaseError("fk_listini_utility_gestita")),
        )

    def test_context_manager(self) -> None:
        with self.assertRaises(ServiceError) as ctx:
            with utility_gestita_tradotta():
                raise make_integrity_error("23503", vincolo="fk_emittenti_fiscali_ba_utility_gestita")
        self.assertEqual(E_UTILITY_NON_GESTITA, ctx.exception.code)

        altro = make_integrity_error("23505", vincolo="uq_clienti_billing_account")
        with self.assertRaises(IntegrityError) as ctx_altro:
            with utility_gestita_tradotta():
                raise altro
        self.assertIs(altro, ctx_altro.exception)

    def test_lato_padre_dalla_stessa_sede(self) -> None:
        from apps.anagrafiche.services.emittenti_fiscali_service import _UTILITY_FK_CONSTRAINTS

        self.assertEqual(set(VINCOLI_UTILITY_GESTITA), set(_UTILITY_FK_CONSTRAINTS))
        self.assertEqual(7, len(VINCOLI_UTILITY_GESTITA))
