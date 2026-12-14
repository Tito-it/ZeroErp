# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Lo spegnimento del soggetto e il contatto obbligatorio sul DATABASE
#        VERO, dalle strade del backend (§5.3 di
#        brief-db-spegnimento-del-soggetto): i tre codici del giro arrivano
#        all'envelope col loro codice, la loro classe e il loro campo, non come
#        `E_DATABASE`. I pgTAP del giro provano le regole; qui si prova il
#        trasporto (memoria «il BB legge, non trasporta»).
# Note: ⚠️ Il mondo si COSTRUISCE (operatore e soggetti pgTAP), in transazione
#       ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
#       ⚠️ Il guard del contatto obbligatorio e' DIFFERITO: in produzione la
#       DELETE gira in autocommit (`ATOMIC_REQUESTS` spento) e il rifiuto esce
#       dalla `execute` stessa; qui, dentro la transazione annullata, lo si
#       chiama con `SET CONSTRAINTS <quel guard> IMMEDIATE`, che e' lo stesso
#       momento. Il solo guard, non `ALL`: il mondo costruito a meta' (il
#       fornitore senza indirizzi, il ruolo nato nella stessa transazione)
#       farebbe parlare prima gli altri guard differiti.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) SpegnimentoSoggettoDbTests.test_ultimo_contatto_non_si_cancella
   l'unico contatto del soggetto cancellato da `SoggettiService.delete_contatto`:
   E_SOGGETTO_NO_CONTATTI, DATO_ERRATO (400), la frase «almeno un contatto»,
   nessun campo, e il bersaglio SOGGETTO (dal 2026-12-13, D-RS-3 di
   brief-db-accessi-area-clienti-residui).
2) SpegnimentoSoggettoDbTests.test_ultimo_del_contesto_con_altri_altrove_passa
   il soggetto ha un contatto suo e uno del ruolo di fornitore: il suo si
   cancella (la regola conta tutti i contesti).
3) SpegnimentoSoggettoDbTests.test_soggetto_con_ruolo_acceso_non_si_spegne
   un vettore acceso ferma lo spegnimento: E_SOGGETTO_RUOLI_ACCESI,
   CONFLITTO_STATO (409), campo `attivo`.
4) SpegnimentoSoggettoDbTests.test_ruolo_non_si_accende_su_soggetto_spento
   vettore spento, soggetto spento (con contatti e ruolo spento, si spegne);
   la PATCH `attivo = true` di `SpecializzazioniService`:
   E_RUOLO_SOGGETTO_SPENTO, CONFLITTO_STATO (409), campo `attivo`.
5) SpegnimentoSoggettoDbTests.test_ultimo_contatto_dalla_rotta_del_ruolo
   la lista del ruolo (`SoggettiService.get_contatti_ruolo`) separa il contatto
   del ruolo da quello del soggetto; cancellato quello del soggetto, l'ultimo
   rimasto, del ruolo, cancellato da `SoggettiService.delete_contatto_ruolo`:
   E_SOGGETTO_NO_CONTATTI, 400 (la seconda strada del §7.2), col bersaglio
   SOGGETTO anche da qui.
"""
from __future__ import annotations

import unittest

from django.db import DatabaseError, connection, transaction

from apps.core.services.error_translator import ErrorTranslator
from apps.core.tests.db_e2e import Annulla, apri_operatore_costruito, richiedi_db_provvisto

# Il guard differito del contatto obbligatorio, chiamato subito (vedi testata).
_GUARD_CONTATTI_IMMEDIATO = (
    "SET CONSTRAINTS anagrafiche.trg_contatti_def_guard_soggetto_senza_contatti_upd_dlt IMMEDIATE"
)


class SpegnimentoSoggettoDbTests(unittest.TestCase):
    def setUp(self):
        richiedi_db_provvisto("anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti()")

    # Scopo: una societa' nuova (col contatto principale predefinito), il suo id.
    @staticmethod
    def _societa(cur, nome: str) -> str:
        cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg(%s)", [nome])
        return str(cur.fetchone()[0])

    @staticmethod
    def _contatti_del_soggetto(cur, soggetto_id: str) -> list[int]:
        cur.execute(
            "SELECT id FROM anagrafiche.contatti"
            " WHERE soggetto_id = %s::uuid AND soggetto_ruolo_id IS NULL ORDER BY id",
            [soggetto_id],
        )
        return [r[0] for r in cur.fetchall()]

    # Scopo: l'errore come lo vede il client: codice, status, campi.
    def _envelope(self, exc: Exception) -> tuple[str, int, tuple[str, ...] | None]:
        api = ErrorTranslator.to_api_error(exc)
        return api.code, ErrorTranslator.get_http_status(api), api.fields

    # Scopo: i bersagli come li vede il client (envelope `error.targets`).
    @staticmethod
    def _bersagli(exc: Exception) -> list[dict[str, str]] | None:
        return ErrorTranslator.to_api_error(exc).to_dict().get("targets")

    # 1. L'ultimo contatto del soggetto.
    def test_ultimo_contatto_non_si_cancella(self):
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                soggetto_id = self._societa(cur, "Soggetto ultimo contatto")
                [unico] = self._contatti_del_soggetto(cur, soggetto_id)

                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    cur.execute(_GUARD_CONTATTI_IMMEDIATO)
                    SoggettiService().delete_contatto(soggetto_id, unico)
                code, status, fields = self._envelope(ctx.exception)
                self.assertEqual((code, status, fields), ("E_SOGGETTO_NO_CONTATTI", 400, None))
                self.assertIn("almeno un contatto", ErrorTranslator.to_api_error(ctx.exception).message)
                self.assertEqual(self._bersagli(ctx.exception), [{"type": "SOGGETTO", "id": soggetto_id}])
                raise Annulla
        except Annulla:
            pass

    # 2. L'ultimo del contesto del soggetto, con un contatto del ruolo.
    def test_ultimo_del_contesto_con_altri_altrove_passa(self):
        from apps.anagrafiche.services.fornitori_service import FornitoriService
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        svc = SoggettiService()
        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                soggetto_id = self._societa(cur, "Fornitore contatto altrove")
                [del_soggetto] = self._contatti_del_soggetto(cur, soggetto_id)
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                sr_id = FornitoriService().crea_fornitore({"soggetto_id": soggetto_id})["soggetto_ruolo_id"]
                cur.execute("SELECT id FROM config.tipi_contatti WHERE codice = 'REFERENTE'")
                svc.create_contatto_ruolo(sr_id, {"nominativo": "Referente", "tipo_contatto_id": cur.fetchone()[0]})

                cur.execute(_GUARD_CONTATTI_IMMEDIATO)
                self.assertEqual(svc.delete_contatto(soggetto_id, del_soggetto), {"deleted": True})
                self.assertEqual(self._contatti_del_soggetto(cur, soggetto_id), [])
                raise Annulla
        except Annulla:
            pass

    # 3. Un ruolo acceso ferma lo spegnimento.
    def test_soggetto_con_ruolo_acceso_non_si_spegne(self):
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_VETTORE,
            SpecializzazioniService,
        )

        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                soggetto_id = self._societa(cur, "Vettore acceso spegnimento")
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                SpecializzazioniService(SPEC_VETTORE).crea({"soggetto_id": soggetto_id, "descrizione": "Corriere"})

                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    cur.execute(
                        "UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %s::uuid", [soggetto_id],
                    )
                self.assertEqual(
                    self._envelope(ctx.exception), ("E_SOGGETTO_RUOLI_ACCESI", 409, ("attivo",)),
                )
                raise Annulla
        except Annulla:
            pass

    # 4. Un ruolo non si accende su un soggetto spento.
    def test_ruolo_non_si_accende_su_soggetto_spento(self):
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_VETTORE,
            SpecializzazioniService,
        )

        svc = SpecializzazioniService(SPEC_VETTORE)
        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                soggetto_id = self._societa(cur, "Vettore soggetto spento")
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                vettore_id = svc.crea({"soggetto_id": soggetto_id, "descrizione": "Corriere"})["id"]
                svc.aggiorna(vettore_id, {"attivo": False})

                # Contatti, indirizzi e un ruolo spento non fermano lo spegnimento.
                cur.execute("UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %s::uuid", [soggetto_id])

                # Il guard dell'accensione e' BEFORE: parla subito, senza COMMIT.
                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    svc.aggiorna(vettore_id, {"attivo": True})
                self.assertEqual(
                    self._envelope(ctx.exception), ("E_RUOLO_SOGGETTO_SPENTO", 409, ("attivo",)),
                )
                raise Annulla
        except Annulla:
            pass

    # 5. L'ultimo contatto del soggetto, dalla rotta del ruolo.
    def test_ultimo_contatto_dalla_rotta_del_ruolo(self):
        from apps.anagrafiche.services.fornitori_service import FornitoriService
        from apps.anagrafiche.services.soggetti_service import SoggettiService

        svc = SoggettiService()
        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_operatore_costruito(cur)
                soggetto_id = self._societa(cur, "Fornitore ultimo contatto del ruolo")
                [del_soggetto] = self._contatti_del_soggetto(cur, soggetto_id)
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                sr_id = FornitoriService().crea_fornitore({"soggetto_id": soggetto_id})["soggetto_ruolo_id"]
                cur.execute("SELECT id FROM config.tipi_contatti WHERE codice = 'REFERENTE'")
                referente = svc.create_contatto_ruolo(
                    sr_id, {"nominativo": "Referente", "tipo_contatto_id": cur.fetchone()[0]},
                )["id"]

                lista = svc.get_contatti_ruolo(sr_id, None)
                self.assertEqual([c["id"] for c in lista["contatti_ruolo"]], [referente])
                self.assertEqual([c["fonte"] for c in lista["contatti_ruolo"]], ["ruolo"])
                self.assertEqual([c["id"] for c in lista["contatti_soggetto"]], [del_soggetto])

                cur.execute(_GUARD_CONTATTI_IMMEDIATO)
                svc.delete_contatto(soggetto_id, del_soggetto)
                with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                    cur.execute(_GUARD_CONTATTI_IMMEDIATO)
                    svc.delete_contatto_ruolo(sr_id, referente)
                self.assertEqual(self._envelope(ctx.exception), ("E_SOGGETTO_NO_CONTATTI", 400, None))
                # Dalla rotta del ruolo il bersaglio e' comunque il SOGGETTO.
                self.assertEqual(self._bersagli(ctx.exception), [{"type": "SOGGETTO", "id": soggetto_id}])
                raise Annulla
        except Annulla:
            pass
