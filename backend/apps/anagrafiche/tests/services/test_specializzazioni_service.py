# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il contratto del BB delle specializzazioni senza DB: le chiavi della
#        creazione e della PATCH, cio' che arriva alla madre, e il controllo
#        del `lista_codice` letterale delle view sulla sorgente.
# Note: la prova sul DB vero (madri, viste, rifiuti) e' in
#       `tests/db/test_specializzazioni_db.py`.
# ------------------------------------------------------------
"""
Indice test:
1) test_crea_passa_alla_madre_i_soli_campi_dati — codice vuoto assente, descrizione ripulita
2) test_crea_chiavi_ignote_sono_400 — la madre non parte
3) test_crea_senza_soggetto_e_400
4) test_patch_fuori_contratto_vuota_e_attivo_nullo_sono_400 — la scrittura non parte
5) test_patch_descrizione_vuota_arriva_null — la rifiuta il NOT NULL del DB
6) test_patch_specializzazione_inesistente_e_404
7) test_view_con_lista_di_un_altra_specializzazione_esplode_all_import
8) test_ogni_specializzazione_ha_il_ripiego_d_integrita — 2026-12-03 (Q-BE-2): un'integrita' non mappata e' un 400 del dominio, anche per il fornitore
9) test_ritiro_solo_per_chi_si_ritira — `obsoleto_dal` e' un 400 sul vettore, si scrive sul reseller (data o null)
10) test_ritiro_data_storta_e_400 — la scrittura non parte
11) test_sorgente_con_ritiro_proietta_ordina_e_scrive_la_data — e il giudizio `ritirato` e' del DB
12) test_sorgente_senza_ritiro_resta_com_era — vettore e PSP non cambiano
13) test_reseller_traduce_i_suoi_vincoli — la seconda riga per la stessa azienda e il codice doppio
"""

from unittest import TestCase
from unittest.mock import patch

from apps.core.services.service_errors import ServiceError


REPO = "apps.anagrafiche.services.specializzazioni_service.SpecializzazioniRepository"
FAKE_UUID = "019bac81-3f96-7ce8-a086-7e0bd0a2fec1"


def _svc():
    from apps.anagrafiche.services.specializzazioni_service import (
        SPEC_VETTORE,
        SpecializzazioniService,
    )
    return SpecializzazioniService(SPEC_VETTORE)


class TestCreazione(TestCase):

    @patch(REPO, autospec=True)
    def test_crea_passa_alla_madre_i_soli_campi_dati(self, mock_repo):
        mock_repo.return_value.crea.return_value = (7, 70)
        esito = _svc().crea({"soggetto_id": FAKE_UUID, "codice": "", "descrizione": " Corriere "})
        self.assertEqual(esito, {"id": 7, "soggetto_ruolo_id": 70})
        soggetto, campi, contatto, indirizzi = mock_repo.return_value.crea.call_args.args
        self.assertEqual((soggetto, campi, contatto, indirizzi),
                         (FAKE_UUID, {"descrizione": "Corriere"}, None, []))

    @patch(REPO, autospec=True)
    def test_crea_chiavi_ignote_sono_400(self, mock_repo):
        for campo in ("attivo", "stato_fornitore_id", "regime_fiscale_rf", "meta"):
            with self.subTest(campo=campo):
                with self.assertRaises(ServiceError) as ctx:
                    _svc().crea({"soggetto_id": FAKE_UUID, "descrizione": "x", campo: 1})
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.crea.assert_not_called()

    @patch(REPO, autospec=True)
    def test_crea_senza_soggetto_e_400(self, mock_repo):
        with self.assertRaises(ServiceError) as ctx:
            _svc().crea({"descrizione": "x"})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.crea.assert_not_called()


class TestAggiornamento(TestCase):

    @patch(REPO, autospec=True)
    def test_patch_fuori_contratto_vuota_e_attivo_nullo_sono_400(self, mock_repo):
        mock_repo.return_value.dettaglio.return_value = {"id": 1}
        for payload in ({"codice": "X"}, {"soggetto_ruolo_id": 2}, {}, {"attivo": None}):
            with self.subTest(payload=payload):
                with self.assertRaises(ServiceError) as ctx:
                    _svc().aggiorna(1, payload)
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.aggiorna.assert_not_called()

    @patch(REPO, autospec=True)
    def test_patch_descrizione_vuota_arriva_null(self, mock_repo):
        mock_repo.return_value.dettaglio.return_value = {"id": 1}
        mock_repo.return_value.aggiorna.return_value = True
        _svc().aggiorna(1, {"descrizione": "  ", "attivo": False})
        self.assertEqual(
            mock_repo.return_value.aggiorna.call_args.args,
            (1, {"descrizione": None, "attivo": False}),
        )

    @patch(REPO, autospec=True)
    def test_patch_specializzazione_inesistente_e_404(self, mock_repo):
        mock_repo.return_value.dettaglio.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            _svc().aggiorna(99, {"attivo": True})
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")


class TestViews(TestCase):

    def test_view_con_lista_di_un_altra_specializzazione_esplode_all_import(self):
        from apps.anagrafiche.api.views_specializzazioni import SpecializzazioneListaView
        from apps.anagrafiche.services.specializzazioni_service import SPEC_PSP

        with self.assertRaises(TypeError):
            type("ListaSbagliata", (SpecializzazioneListaView,), {
                "lista_codice": "anagrafiche.vettori", "spec": SPEC_PSP,
            })


class TestRipiegoIntegrita(TestCase):
    # 8. Le tre specializzazioni traducono un'integrita' non mappata: al
    #    fornitore il ripiego mancava per far arrivare la FK del regime a
    #    `regime_nel_catalogo`, ritirato il 2026-12-03 (Q-BE-2 di
    #    brief-db-padre-inesistente-prima-della-fk).
    def test_ogni_specializzazione_ha_il_ripiego_d_integrita(self):
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_FORNITORE,
            SPEC_PSP,
            SPEC_VETTORE,
        )
        from apps.anagrafiche.services.specializzazioni_service import SPEC_RESELLER

        for spec in (SPEC_FORNITORE, SPEC_VETTORE, SPEC_PSP, SPEC_RESELLER):
            with self.subTest(spec=spec.nome):
                self.assertTrue(spec.ripiego_integrita)


def _svc_reseller():
    from apps.anagrafiche.services.specializzazioni_service import (
        SPEC_RESELLER,
        SpecializzazioniService,
    )
    return SpecializzazioniService(SPEC_RESELLER)


class TestRitiro(TestCase):
    # 9-13. Il reseller si ritira con una data (D-R-3 di brief-db-reseller);
    #       vettore e PSP no (brief-db-reseller §6.6.3, ok Tid 2026-12-20).

    @patch(REPO, autospec=True)
    def test_ritiro_solo_per_chi_si_ritira(self, mock_repo):
        mock_repo.return_value.dettaglio.return_value = {"id": 1}
        mock_repo.return_value.aggiorna.return_value = True
        with self.assertRaises(ServiceError) as ctx:
            _svc().aggiorna(1, {"obsoleto_dal": "2027-01-31"})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.aggiorna.assert_not_called()

        from datetime import date
        for valore, atteso in (("2027-01-31", date(2027, 1, 31)), (None, None)):
            with self.subTest(valore=valore):
                _svc_reseller().aggiorna(1, {"obsoleto_dal": valore})
                self.assertEqual(
                    mock_repo.return_value.aggiorna.call_args.args,
                    (1, {"obsoleto_dal": atteso}),
                )

    @patch(REPO, autospec=True)
    def test_ritiro_data_storta_e_400(self, mock_repo):
        mock_repo.return_value.dettaglio.return_value = {"id": 1}
        with self.assertRaises(ServiceError) as ctx:
            _svc_reseller().aggiorna(1, {"obsoleto_dal": "31/01/2027"})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.aggiorna.assert_not_called()

    def test_sorgente_con_ritiro_proietta_ordina_e_scrive_la_data(self):
        from apps.anagrafiche.db.specializzazioni_repository import SORGENTE_RESELLER as s

        self.assertIn("obsoleto_dal", s.colonne_vista())
        self.assertIn("emittente_ragione_sociale", s.colonne_vista())
        self.assertIn("script.fn_e_obsoleto(v.obsoleto_dal) AS ritirato", s.proiezione())
        self.assertEqual(s.colonne_ordine()["obsoleto_dal"], "v.obsoleto_dal")
        self.assertEqual(s.colonne_scrivibili(), {"descrizione", "attivo", "obsoleto_dal"})

    def test_sorgente_senza_ritiro_resta_com_era(self):
        from apps.anagrafiche.db.specializzazioni_repository import (
            SORGENTE_PSP,
            SORGENTE_VETTORE,
            SPECIALIZZAZIONE_UPDATE_ALLOWED,
        )
        for s in (SORGENTE_VETTORE, SORGENTE_PSP):
            with self.subTest(tabella=s.tabella):
                self.assertNotIn("obsoleto_dal", s.colonne_vista())
                self.assertNotIn("ritirato", s.proiezione())
                self.assertNotIn("obsoleto_dal", s.colonne_ordine())
                self.assertEqual(s.colonne_scrivibili(), SPECIALIZZAZIONE_UPDATE_ALLOWED)

    def test_reseller_traduce_i_suoi_vincoli(self):
        from apps.anagrafiche.services.specializzazioni_service import SPEC_RESELLER

        self.assertEqual(
            set(SPEC_RESELLER.vincoli),
            {"uq_resellers_ruolo_emittente", "uq_resellers_codice"},
        )
        self.assertEqual(SPEC_RESELLER.vincoli["uq_resellers_codice"][1], "codice")
