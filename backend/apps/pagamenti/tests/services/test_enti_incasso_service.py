# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test dei canali di incasso — la configurazione da cui dipende il
#        perimetro degli incassi.
# Note: 🔴 Qui il difetto non e' un errore: e' un canale agganciato al conto
#        sbagliato, che sposta il denaro nel perimetro di un altro emittente
#        senza che niente lo dica. I test guardano proprio quello.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  ContiIncassoTests.test_solo_i_conti_di_incasso
2)  ContiIncassoTests.test_elenco_vuoto_lo_dichiara
3)  ContiIncassoTests.test_elenco_pieno_non_lo_dichiara
4)  CreaEnteTests.test_il_conto_e_obbligatorio_su_tutti_i_tipi
5)  CreaEnteTests.test_il_centro_e_obbligatorio
6)  CreaEnteTests.test_filiale_attivo_e_ritiro_non_sono_della_nascita
7)  CreaEnteTests.test_tipo_inventato_rifiutato
8)  CreaEnteTests.test_tipo_normalizzato_maiuscolo
9)  CreaEnteTests.test_codice_e_descrizione_obbligatori
10) PatchTests.test_codice_interno_non_e_aggiornabile
11) PatchTests.test_patch_vuoto_rifiutato
12) PatchTests.test_canale_inesistente_404
13) ListaTests.test_tipo_fuori_vocabolario_rifiutato
14) ListaTests.test_ordinamento_fuori_whitelist_rifiutato
15) ListaTests.test_default_per_codice_crescente
16) PatchTests.test_il_ritiro_viaggia_come_data_e_null_rimette_in_uso
17) PatchTests.test_regole_match_a_null_diventa_vuoto
18) ListaTests.test_il_filtro_dei_ritirati_arriva_al_repository
19) CreaEnteTests.test_il_codice_doppio_nomina_azienda_e_campo
"""

from datetime import date
from unittest import TestCase
from unittest.mock import MagicMock, create_autospec, patch

from django.db import IntegrityError
from psycopg.errors import UniqueViolation

from apps.core.services.error_manager import ServiceError
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.pagamenti.services import enti_incasso_service
from apps.pagamenti.db.pagamenti_repository import PagamentiRepository

_ENTE = {"id": 4, "codice": "BANCA-1", "tipo": "BANCA", "conto_iban": "IT00…"}


def _repo() -> MagicMock:
    repo = create_autospec(PagamentiRepository, instance=True)
    repo.get_ente_incasso.return_value = dict(_ENTE)
    repo.create_ente_incasso.return_value = 4
    repo.update_ente_incasso.return_value = None
    # Le chiavi ammesse le dice il DB; qui il finto risponde quelle che il
    # service sa leggere. L'uguaglianza col DB vero la prova
    # `tests/db/test_enti_incasso_create_db.py`.
    contratto = {
        "crea": enti_incasso_service.CREATE_KEYS_ENTE_INCASSO,
        "modifica": enti_incasso_service.UPDATE_KEYS_ENTE_INCASSO,
    }
    repo.colonne_ammesse_ente_incasso.side_effect = contratto.__getitem__
    repo.list_enti_incasso.return_value = ([], 0)
    repo.list_conti_incasso.return_value = [
        {"soggetto_ruolo_conto_bancario_id": 312, "iban": "IT22…", "predefinito": True}
    ]
    # ⛔ Il perimetro NON si prova qui: e' una domanda al database (le GUC
    #    dell'identita'), e un doppio non ha un perimetro — risponderebbe
    #    quello che gli si dice. La prova vera sta in
    #    `tests/db/test_perimetro_conti_incasso.py`, contro il DB provvisto.
    repo.emittente_nel_perimetro.return_value = True
    return repo


class _Base(TestCase):
    # Scopo: Sostituisce il repository con un doppio.
    def setUp(self) -> None:
        self.repo = _repo()
        patcher = patch.object(
            enti_incasso_service, "PagamentiRepository", autospec=True, return_value=self.repo
        )
        patcher.start()
        self.addCleanup(patcher.stop)


class ContiIncassoTests(_Base):
    # Scopo: 🔴 BE-8. Il database rifiuta un conto che non e' di incasso, ma un
    #        elenco che lo propone fa sbagliare — e chi sbaglia se ne accorge
    #        dopo aver compilato tutto il resto.
    def test_solo_i_conti_di_incasso(self):
        enti_incasso_service.list_conti_incasso(72)
        self.repo.list_conti_incasso.assert_called_once_with(72)

    # Scopo: ⚠️ Un elenco vuoto NON e' un guasto: quel soggetto non ha ancora un
    #        conto di incasso censito a livello di RUOLO. E' la condizione
    #        voluta (si fallisce alla configurazione), e la risposta la dichiara
    #        — un menu vuoto senza spiegazione sembra un errore dell'applicazione.
    def test_elenco_vuoto_lo_dichiara(self):
        self.repo.list_conti_incasso.return_value = []
        esito = enti_incasso_service.list_conti_incasso(72)
        self.assertTrue(esito["nessun_conto_di_incasso"])
        self.assertEqual(esito["count"], 0)

    def test_elenco_pieno_non_lo_dichiara(self):
        esito = enti_incasso_service.list_conti_incasso(64)
        self.assertFalse(esito["nessun_conto_di_incasso"])


class CreaEnteTests(_Base):
    _OK = {
        "codice": "BANCA-1",
        "descrizione": "Conto principale",
        "tipo": "POSTE",
        "soggetto_ruolo_conto_bancario_id": 312,
        "centro_riscossione_id": 2,
    }

    # Scopo: 🔴 Il conto e' obbligatorio su TUTTI i tipi, non solo su BANCA: un
    #        canale POSTE, PSP o ALTRO senza conto sarebbe lo stesso difetto
    #        travestito, con la coda invisibile spostata su un altro tipo.
    def test_il_conto_e_obbligatorio_su_tutti_i_tipi(self):
        for tipo in enti_incasso_service.TIPI:
            payload = {**self._OK, "tipo": tipo}
            payload.pop("soggetto_ruolo_conto_bancario_id")
            with self.assertRaises(ServiceError, msg=f"tipo {tipo}"):
                enti_incasso_service.crea_ente_incasso(payload)
        self.repo.create_ente_incasso.assert_not_called()

    def test_il_centro_e_obbligatorio(self):
        for payload in (
            {k: v for k, v in self._OK.items() if k != "centro_riscossione_id"},
            {**self._OK, "centro_riscossione_id": None},
        ):
            with self.assertRaises(ServiceError) as ctx:
                enti_incasso_service.crea_ente_incasso(payload)
            self.assertEqual(ctx.exception.context["field"], "centro_riscossione_id")
        self.repo.create_ente_incasso.assert_not_called()

    # Scopo: la filiale e' quella del conto (la colonna del canale non c'e'
    #        piu'), e un canale nasce in uso: i tre non sono del contratto.
    def test_filiale_attivo_e_ritiro_non_sono_della_nascita(self):
        for chiave, valore in (
            ("bank_branch_id", 1), ("attivo", True), ("obsoleto_dal", "2026-12-01"),
        ):
            with self.subTest(chiave=chiave), self.assertRaises(ServiceError):
                enti_incasso_service.crea_ente_incasso({**self._OK, chiave: valore})
        self.repo.create_ente_incasso.assert_not_called()

    # Scopo: il codice e' unico DENTRO l'azienda, e il campo si accende.
    def test_il_codice_doppio_nomina_azienda_e_campo(self):
        violazione = UniqueViolation("duplicate key")
        errore = IntegrityError('viola "uq_enti_incasso_emittente_codice"')
        errore.__cause__ = violazione
        self.repo.create_ente_incasso.side_effect = errore
        with self.assertRaises(ServiceError) as ctx:
            enti_incasso_service.crea_ente_incasso(dict(self._OK))
        self.assertIn("azienda", ctx.exception.message)
        self.assertEqual(ctx.exception.context["field"], "codice")

    def test_tipo_inventato_rifiutato(self):
        with self.assertRaises(ServiceError):
            enti_incasso_service.crea_ente_incasso({**self._OK, "tipo": "CONTANTI"})

    def test_tipo_normalizzato_maiuscolo(self):
        enti_incasso_service.crea_ente_incasso({**self._OK, "tipo": "poste"})
        self.assertEqual(
            self.repo.create_ente_incasso.call_args.args[0]["tipo"], "POSTE"
        )

    def test_codice_e_descrizione_obbligatori(self):
        for chiave in ("codice", "descrizione"):
            payload = {k: v for k, v in self._OK.items() if k != chiave}
            with self.assertRaises(ServiceError):
                enti_incasso_service.crea_ente_incasso(payload)


class PatchTests(_Base):
    # Scopo: ⛔ `codice_interno` e' la chiave stabile con cui il resto del
    #        sistema nomina il canale: cambiarla romperebbe i riferimenti senza
    #        che niente lo dica.
    def test_codice_interno_non_e_aggiornabile(self):
        with self.assertRaises(ServiceError):
            enti_incasso_service.aggiorna_ente_incasso(4, {"codice_interno": "X"})
        self.repo.update_ente_incasso.assert_not_called()

    # ⛔ Un PATCH senza campi e' un 400 (Tid, 2026-10-20, §A2), e non scrive.
    def test_patch_vuoto_rifiutato(self):
        with self.assertRaises(ServiceError):
            enti_incasso_service.aggiorna_ente_incasso(4, {})
        self.repo.update_ente_incasso.assert_not_called()

    # Scopo: un canale inesistente risponde 404, e lo si verifica sullo STATO
    #        risolto — non sul nome del codice.
    # Note: ⚠️ Fino al 2026-08-27 questo test confrontava `exception.code` con
    #        `E_ENTE_NON_TROVATO`, cioe' con la costante che il codice stesso
    #        legge: una tautologia, verde anche mentre il ripiego rispondeva
    #        **400**. Il nome del test prometteva un 404 che nessuna asserzione
    #        guardava. Lo stato lo decide la CLASSE del codice a catalogo, ed e'
    #        quello il fatto che questo test deve tenere fermo.
    def test_canale_inesistente_404(self):
        self.repo.get_ente_incasso.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            enti_incasso_service.aggiorna_ente_incasso(999, {"descrizione": "x"})
        self.assertEqual(ctx.exception.code, enti_incasso_service.E_ENTE_NON_TROVATO)
        self.assertEqual(ErrorPolicyRegistry.resolve(ctx.exception.code).http_status, 404)


    # Scopo: un canale usato si ritira; `null` lo rimette in uso.
    def test_il_ritiro_viaggia_come_data_e_null_rimette_in_uso(self):
        for valore, atteso in (("2026-12-01", date(2026, 12, 1)), (None, None)):
            enti_incasso_service.aggiorna_ente_incasso(4, {"obsoleto_dal": valore})
            self.assertEqual(
                self.repo.update_ente_incasso.call_args.args, (4, {"obsoleto_dal": atteso})
            )

    # Scopo: la colonna e' NOT NULL: `null` vuol dire «nessuna regola», `{}`.
    def test_regole_match_a_null_diventa_vuoto(self):
        enti_incasso_service.aggiorna_ente_incasso(4, {"regole_match": None})
        self.assertEqual(self.repo.update_ente_incasso.call_args.args, (4, {"regole_match": {}}))


class ListaTests(_Base):
    def test_il_filtro_dei_ritirati_arriva_al_repository(self):
        enti_incasso_service.list_enti_incasso(attivo=True, ritirato=False)
        kwargs = self.repo.list_enti_incasso.call_args.kwargs
        self.assertIs(kwargs["ritirato"], False)
        self.assertIs(kwargs["attivo"], True)

    def test_tipo_fuori_vocabolario_rifiutato(self):
        with self.assertRaises(ServiceError):
            enti_incasso_service.list_enti_incasso(tipo="CONTANTI")
        self.repo.list_enti_incasso.assert_not_called()

    def test_ordinamento_fuori_whitelist_rifiutato(self):
        with self.assertRaises(ServiceError):
            enti_incasso_service.list_enti_incasso(order_by="codice; DROP")
        self.repo.list_enti_incasso.assert_not_called()

    # Scopo: Un elenco di configurazione si legge in ordine alfabetico, non dal
    #        piu' recente: qui non c'e' una cronologia da scorrere.
    def test_default_per_codice_crescente(self):
        enti_incasso_service.list_enti_incasso()
        kwargs = self.repo.list_enti_incasso.call_args.kwargs
        self.assertEqual(kwargs["order_by"], "codice")
        self.assertEqual(kwargs["order_dir"], "asc")
