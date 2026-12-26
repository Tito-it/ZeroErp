# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per SoggettiService — validazione, dedup, not found,
#        orchestrazione creazione PF. Mock repository, CI-compatible.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_list_soggetti_ok — happy path lista
 2) test_get_soggetto_ok — dettaglio con contatti, indirizzi, ruoli
 3) test_get_soggetto_not_found — id inesistente → E_ANAG_NOT_FOUND
 4) test_create_soggetto_pf_ok — creazione PF completa
 5) test_create_soggetto_missing_tipo — tipo mancante → E_ANAG_VALIDAZIONE
 6) test_create_soggetto_pf_missing_cognome — cognome vuoto → E_ANAG_VALIDAZIONE
 7) test_create_soggetto_pf_duplicate_cf — IntegrityError → E_ANAG_DUPLICATO
 8) test_create_soggetto_pg_ok — creazione PG completa (via _create_pg)
 9) test_update_soggetto_ok — aggiorna campi
10) test_update_soggetto_not_found — id inesistente → E_ANAG_NOT_FOUND
11) test_create_contatto_ok — crea contatto
12) test_create_contatto_incompleto — nominativo o tipo mancanti → E_CONTATTO_INCOMPLETO col campo
13) test_update_contatto_not_found — contatto inesistente → E_ANAG_NOT_FOUND
14) test_create_indirizzo_soggetto_ok — crea indirizzo
14-bis) test_create_indirizzo_libero_porta_comune_e_cap — comune e CAP arrivano alla madre
15) test_create_indirizzo_missing_tipo — tipo mancante → E_ANAG_VALIDAZIONE
15-bis) test_create_indirizzo_chiave_vecchia_rifiutata — `tipo_indirizzo_codice` non e' piu' la chiave d'ingresso
16) test_assign_ruolo_ok — assegna ruolo
17) test_assign_ruolo_missing_codice — codice vuoto → E_ANAG_VALIDAZIONE
18) test_auto_clone_tipi_obbligatori — gli indirizzi alla madre plurale, copia degli obbligatori accesa di default (2026-10-19)
19) test_no_auto_clone_if_flag_false — auto_clone=False, la madre non copia
20) test_senza_indirizzi_la_madre_non_si_chiama — (era test_ogni_indirizzo_risolve_il_suo_dettaglio: la via e' della madre, pgTAP)
20b) test_via_nuova_incompleta_e_un_400_prima_della_madre — il pre-check resta nel backend
20c) test_auto_clone_non_booleano_e_un_400 — "false" stringa non accende la copia
20d) test_indirizzi_malformati_non_si_scartano — non lista / non oggetto → 400 (prima scartati)
20e) test_fk_dentro_la_madre_e_un_400 — l'integrita' violata nella plurale → E_ANAG_FK
21) test_resolve_filtri_export_label_completo — DEF-1 mapping con search+tipo
22) test_resolve_filtri_export_label_fallback_id — descrizione mancante → id=N
23) test_resolve_filtri_export_label_vuoto — nessun filtro → dict vuoto
24) test_search_ruoli_lookup_ok — happy path + normalizzazione tipo_ruolo upper
25) test_search_ruoli_lookup_q_troppo_corta — q < 2 char → E_ANAG_VALIDAZIONE
26) test_search_ruoli_lookup_limit_cap — limit oltre il max → cap a 50
26-bis) test_search_ruoli_lookup_con_ruolo — con_ruolo arriva al repo, tipo_ruolo resta None
26-ter) test_search_ruoli_lookup_solo_utilizzabili — solo_utilizzabili arriva al repo col tipo
27) test_by_id_ruolo_ok — restore riga ruolo via soggetto_ruolo_id
28) test_by_id_senza_ruolo_ok — restore riga "senza ruolo" via soggetto_id
29) test_by_id_chiavi_entrambe_o_nessuna — 0 o 2 chiavi → E_ANAG_VALIDAZIONE
30) test_by_id_uuid_malformato — soggetto_id non-UUID → E_ANAG_VALIDAZIONE
31) test_by_id_not_found — record inesistente → E_ANAG_NOT_FOUND
32) test_create_soggetto_pf_senza_sesso_non_lo_inventa — sesso assente → None al repository: lo giudica il guard DB
33) test_create_soggetto_pf_passa_dettaglio_e_piva — DI: dettaglio scelto e P.IVA arrivano al repository
34) test_genera_cf_dal_db — il calcolo e' del DB: i dati nella forma del soggetto, nessun giudizio qui
35) test_assign_ruolo_con_indirizzi_del_ruolo — gli indirizzi vanno al RUOLO, dalla madre del DB
35-bis) test_indirizzi_ruolo_pre_check_della_via_nuova — via nuova incompleta, non-oggetto, non-lista: 400 prima di scrivere
36) test_assign_ruolo_con_flusso_dedicato_rifiutato — CL/FO/EF/RIS_UMANA → E_ANAG_VALIDAZIONE, rimando al flusso
35) test_update_soggetto_sesso_stessa_forma_della_creazione — «x» → «X», vuoto → None
36) test_create_soggetto_pf_non_giudica_la_coerenza_del_cf — CF incoerente al repository, sesso normalizzato: lo giudica il guard DB
37) test_update_soggetto_dati_societari_al_verbo — `dati_societari` al verbo, stato intero; la natura all'UPDATE
38) test_update_soggetto_solo_dati_societari_non_tocca_il_soggetto — niente UPDATE vuoto, il «non trovato» e' del verbo
39) test_update_soggetto_dati_societari_contratto — sezione non oggetto, chiave ignota, tipo errato → E_ANAG_VALIDAZIONE
40) test_create_soggetto_pg_sezione_intera_con_la_data — la PG porta la sezione intera, data di costituzione compresa
41) test_create_soggetto_pf_ditta_individuale_con_la_sezione — la DI porta la sua sezione alla porta PF (2026-10-22)
42) test_create_soggetto_senza_sezione_la_porta_non_la_riceve — chiave assente → None alla porta
43) test_create_soggetto_dati_societari_contratto — in creazione lo stesso contratto della PATCH, PF e PG
44) test_create_soggetto_pf_cf_duplicato_accende_il_campo — il vincolo CF/P.IVA della PF → campo `codice_fiscale`
45) test_valida_cf_piva_motivi_dal_db — i dati della persona al DB, normalizzati; un errore per motivo,
    col codice, il campo e la frase del registro
46) test_valida_cf_piva_non_testo — CF o P.IVA numerici → E_ANAG_VALIDAZIONE col campo, non un 500
"""

from unittest import TestCase
from unittest.mock import patch

from apps.core.tests.db_error_fakes import SQLSTATE_UNICITA, make_integrity_error

from apps.core.services.service_errors import ServiceError


SOGG_REPO = "apps.anagrafiche.services.soggetti_service.SoggettiRepository"
# I lock del DB li legge il BB `compute_non_editable_fields` (2026-11-09).
_LOCK_REPO = "apps.core.services.non_editable_fields_helper.LockColumnsRepository"
IND_REPO = "apps.anagrafiche.services.soggetti_service.IndirizziRepository"

FAKE_UUID = "019bac81-3f96-7ce8-a086-7e0bd0a2fec1"


class TestSoggettiListDetail(TestCase):
    """Test lista e dettaglio soggetti."""

    @patch(SOGG_REPO, autospec=True)
    def test_list_soggetti_ok(self, mock_repo):
        """Happy path: lista soggetti."""
        mock_repo.return_value.list_soggetti.return_value = (
            [{"id": FAKE_UUID, "ragione_sociale_completa": "Rossi Mario"}], 1
        )
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        results, total = SoggettiService().list_soggetti(emittente_ids=None)
        self.assertEqual(total, 1)
        self.assertEqual(results[0]["ragione_sociale_completa"], "Rossi Mario")

    @patch(_LOCK_REPO, autospec=True)
    @patch(SOGG_REPO, autospec=True)
    def test_get_soggetto_ok(self, mock_repo, mock_lock):
        """Dettaglio soggetto con contatti, indirizzi, ruoli."""
        repo = mock_repo.return_value
        repo.get_soggetto.return_value = {"id": FAKE_UUID, "cognome": "Rossi"}
        mock_lock.list_non_editable_for_record.return_value = ()
        repo.get_soggetto_contatti.return_value = [{"id": 1, "nominativo": "Mario Rossi"}]
        repo.get_soggetto_indirizzi.return_value = []
        repo.get_soggetto_ruoli.return_value = []
        repo.get_dati_societari.return_value = None
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().get_soggetto(FAKE_UUID, None, figli_bloccati=frozenset())
        self.assertEqual(result["cognome"], "Rossi")
        self.assertEqual(len(result["contatti"]), 1)
        # Fase 6 B4: campo non_editable_fields presente, vuoto senza lock dal DB.
        self.assertEqual(result["non_editable_fields"], [])

    @patch(_LOCK_REPO, autospec=True)
    @patch(SOGG_REPO, autospec=True)
    def test_get_soggetto_non_editable_fields_with_cf_and_piva(self, mock_repo, mock_lock):
        """S-BE-3 (2026-11-09): la lista viene dal DB, letta SUL RECORD — CF e
        P.IVA scritti sono lock condizionali di `fn_non_editable_fields`."""
        repo = mock_repo.return_value
        repo.get_soggetto.return_value = {
            "id": FAKE_UUID, "codice_fiscale": "RSSMRA80A01H501Z",
            "partita_iva": "12345678901",
        }
        mock_lock.list_non_editable_for_record.return_value = ("codice", "codice_fiscale", "partita_iva")
        repo.get_soggetto_contatti.return_value = []
        repo.get_soggetto_indirizzi.return_value = []
        repo.get_soggetto_ruoli.return_value = []
        repo.get_dati_societari.return_value = None
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().get_soggetto(FAKE_UUID, None, figli_bloccati=frozenset())
        self.assertEqual(result["non_editable_fields"], ["codice", "codice_fiscale", "partita_iva"])
        mock_lock.list_non_editable_for_record.assert_called_once_with(
            "anagrafiche", "soggetti", FAKE_UUID,
        )

    @patch(_LOCK_REPO, autospec=True)
    @patch(SOGG_REPO, autospec=True)
    def test_get_soggetto_dato_scritto_che_il_db_non_blocca(self, mock_repo, mock_lock):
        """Il backend non ripete la regola: un CF scritto che il DB non blocca
        (il SUPER_ADMIN lo puo' correggere) resta modificabile."""
        repo = mock_repo.return_value
        repo.get_soggetto.return_value = {
            "id": FAKE_UUID, "codice_fiscale": "RSSMRA80A01H501Z",
            "partita_iva": "12345678901",
        }
        mock_lock.list_non_editable_for_record.return_value = ("codice",)
        repo.get_soggetto_contatti.return_value = []
        repo.get_soggetto_indirizzi.return_value = []
        repo.get_soggetto_ruoli.return_value = []
        repo.get_dati_societari.return_value = None
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().get_soggetto(FAKE_UUID, None, figli_bloccati=frozenset())
        self.assertEqual(result["non_editable_fields"], ["codice"])

    @patch(_LOCK_REPO, autospec=True)
    @patch(SOGG_REPO, autospec=True)
    def test_get_soggetto_omette_i_figli_bloccati(self, mock_repo, mock_lock):
        """D-SO-12: un figlio BLOCCATO esce vuoto, e non si legge nemmeno."""
        repo = mock_repo.return_value
        mock_lock.list_non_editable_for_record.return_value = ()
        repo.get_soggetto_ruoli.return_value = []
        repo.get_dati_societari.return_value = None
        letture = {
            ("anagrafiche", "contatto"): ("contatti", repo.get_soggetto_contatti),
            ("anagrafiche", "indirizzo"): ("indirizzi", repo.get_soggetto_indirizzi),
        }
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for bloccato in letture:
            with self.subTest(bloccato=bloccato):
                repo.get_soggetto.return_value = {"id": FAKE_UUID}
                for _chiave, lettura in letture.values():
                    lettura.reset_mock()
                    lettura.return_value = [{"id": 1}]
                result = SoggettiService().get_soggetto(
                    FAKE_UUID, None, figli_bloccati=frozenset({bloccato}),
                )
                for oggetto, (chiave, lettura) in letture.items():
                    if oggetto == bloccato:
                        self.assertEqual(result[chiave], [])
                        lettura.assert_not_called()
                    else:
                        self.assertEqual(result[chiave], [{"id": 1}])

    @patch(SOGG_REPO, autospec=True)
    def test_get_soggetto_not_found(self, mock_repo):
        """Soggetto inesistente → E_ANAG_NOT_FOUND."""
        mock_repo.return_value.get_soggetto.return_value = None
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().get_soggetto(FAKE_UUID, None, figli_bloccati=frozenset())
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")


class TestSoggettiCreate(TestCase):
    """Test creazione soggetti."""

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pf_ok(self, mock_repo):
        """Happy path: crea soggetto PF."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.return_value = FAKE_UUID
        repo.get_soggetto_contatti.return_value = [{"id": 1}]
        repo.update_contatto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().create_soggetto({
            "tipo_soggetto_dettaglio_id": 1,
            "cognome": "Rossi",
            "nome": "Mario",
            "codice_fiscale": "RSSMRA80A01H501Z",
            "sesso": "M",
            "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1, "email": "m@r.it"},
        })
        self.assertEqual(result["id"], FAKE_UUID)
        repo.crea_soggetto_pf.assert_called_once()
        kwargs = repo.crea_soggetto_pf.call_args.kwargs
        self.assertEqual((kwargs["sesso"], kwargs["tipo_soggetto_dettaglio_id"]), ("M", 1))

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_missing_tipo(self, mock_repo):
        """Tipo mancante → E_ANAG_VALIDAZIONE."""
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_soggetto({"cognome": "Rossi"})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pf_missing_cognome(self, mock_repo):
        """Cognome vuoto → E_ANAG_VALIDAZIONE."""
        mock_repo.return_value.get_natura_by_tipo_id.return_value = "PF"
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_soggetto({
                "tipo_soggetto_dettaglio_id": 1,
                "cognome": "",
                "nome": "Mario",
                "codice_fiscale": "RSSMRA80A01H501Z",
                "sesso": "M",
                "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1},
            })
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pf_duplicate_cf(self, mock_repo):
        """CF duplicato → E_ANAG_DUPLICATO."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.side_effect = make_integrity_error(SQLSTATE_UNICITA)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_soggetto({
                "tipo_soggetto_dettaglio_id": 1,
                "cognome": "Rossi",
                "nome": "Mario",
                "codice_fiscale": "RSSMRA80A01H501Z",
                "sesso": "M",
                "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1},
            })
        self.assertEqual(ctx.exception.code, "E_ANAG_DUPLICATO")

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pf_unicita_ignota_non_accende_il_cf(self, mock_repo):
        """Un'unicita' che la mappa non riconosce e' il ripiego neutro, senza
        campo: il doppione del CF non arriva piu' come `23505`, lo traduce la
        porta in `E_ADMIN_CF_DUPLICATO` col campo (brief-db-revisione-anagrafiche
        §20.7; la strada vera la prova `tests/db/test_soggetti_identificativo_doppio_db`)."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.side_effect = make_integrity_error(
            SQLSTATE_UNICITA, vincolo="uq_vincolo_che_nessuno_mappa",
        )
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_soggetto({
                "tipo_soggetto_dettaglio_id": 1,
                "cognome": "Rossi",
                "nome": "Mario",
                "codice_fiscale": "RSSMRA80A01H501Z",
                "sesso": "M",
                "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1},
            })
        self.assertEqual(ctx.exception.code, "E_ANAG_DUPLICATO")
        self.assertFalse(ctx.exception.context)

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pf_senza_sesso_non_lo_inventa(self, mock_repo):
        """Sesso assente (o vuoto) → None al repository, nessun default e nessun
        controllo: QUANDO serve lo dice la natura, e lo giudica il guard DB
        `trgfn_soggetti_guard_sesso_policy` (brief-db-sesso-senza-default §6).
        Il rifiuto vero lo prova `tests/db/test_soggetti_sesso_policy_db`."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.return_value = FAKE_UUID
        repo.get_soggetto_contatti.return_value = [{"id": 1}]
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for sesso in (None, "", "  "):
            with self.subTest(sesso=sesso):
                repo.crea_soggetto_pf.reset_mock()
                SoggettiService().create_soggetto({
                    "tipo_soggetto_dettaglio_id": 1,
                    "cognome": "Rossi",
                    "nome": "Mario",
                    "codice_fiscale": "RSSMRA80A01H501Z",
                    "sesso": sesso,
                    "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1, "email": "m@r.it"},
                })
                self.assertIsNone(repo.crea_soggetto_pf.call_args.kwargs["sesso"])

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pf_passa_dettaglio_e_piva(self, mock_repo):
        """Ditta individuale: il dettaglio scelto e la P.IVA arrivano al
        repository. Fino al 2026-10-09 la funzione DB cablava PR e la P.IVA si
        perdeva: la DI nasceva privato."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.return_value = FAKE_UUID
        repo.get_soggetto_contatti.return_value = [{"id": 1}]
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_soggetto({
            "tipo_soggetto_dettaglio_id": 2,
            "cognome": "Rossi",
            "nome": "Mario",
            "codice_fiscale": "RSSMRA80A01H501Z",
            "partita_iva": " 01234567890 ",
            "sesso": "x",
            "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1, "email": "m@r.it"},
        })
        kwargs = repo.crea_soggetto_pf.call_args.kwargs
        self.assertEqual(
            (kwargs["tipo_soggetto_dettaglio_id"], kwargs["partita_iva"], kwargs["sesso"]),
            (2, "01234567890", "X"),
        )

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pf_non_giudica_la_coerenza_del_cf(self, mock_repo):
        """Un CF maschile con « f » arriva al repository, col sesso normalizzato:
        la coerenza la giudica il guard del DB (`E_CF_INCOERENTE_*`, sede unica
        `script.fn_check_codice_fiscale_coerente`), che lascia passare il
        SUPER_ADMIN col codice vero della tessera. Fino al 2026-12-07 una copia
        Python rifiutava qui con `E_ANAG_VALIDAZIONE`, per tutti. Il rifiuto del
        guard sul percorso del service: `tests/db/test_soggetti_cf_coerente_db`."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.return_value = FAKE_UUID
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_soggetto({
            "tipo_soggetto_dettaglio_id": 1,
            "cognome": "Rossi",
            "nome": "Mario",
            "codice_fiscale": "RSSMRA80A01H501Z",
            "sesso": " f ",
            "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1, "email": "m@r.it"},
        })
        kwargs = repo.crea_soggetto_pf.call_args.kwargs
        self.assertEqual(
            (kwargs["codice_fiscale"], kwargs["sesso"]), ("RSSMRA80A01H501Z", "F"),
        )
        repo.codice_fiscale_calcolato.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_valida_cf_piva_non_testo(self, mock_repo):
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for campo in ("codice_fiscale", "partita_iva"):
            with self.subTest(campo=campo):
                with self.assertRaises(ServiceError) as ctx:
                    SoggettiService().valida_cf_piva({campo: 12345678901})
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
                self.assertEqual(ctx.exception.context.get("field"), campo)

    @patch(SOGG_REPO, autospec=True)
    def test_valida_cf_piva_motivi_dal_db(self, mock_repo):
        """La coerenza la dice il DB: il service passa i dati, normalizzati, e
        traduce ogni motivo in un errore del referto. Il binding vero della
        funzione: `tests/db/test_soggetti_cf_coerente_db` (4)."""
        repo = mock_repo.return_value
        repo.motivi_codice_fiscale_incoerente.return_value = [{
            "codice": "E_CF_INCOERENTE_NOME", "reason": "NOME",
            "dettaglio": {"campo": "nome", "atteso": "MRA", "letto": "XXX"},
            "valori": ["RSSMRA80A01H501Z", "Mario"],
        }]
        repo.find_by_codice_fiscale.return_value = None
        from datetime import date
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        from apps.core.services.error_messages_fallback import USER_MESSAGE_FALLBACK
        referto = SoggettiService().valida_cf_piva({
            "codice_fiscale": " rssmra80a01h501z ", "cognome": " Rossi ", "nome": "Mario",
            "sesso": " m ", "data_nascita": "1980-01-01", "comune_nascita_id": 7,
        })
        repo.motivi_codice_fiscale_incoerente.assert_called_once_with(
            "RSSMRA80A01H501Z", cognome="Rossi", nome="Mario",
            data_nascita=date(1980, 1, 1), sesso="M", comune_nascita_id=7,
        )
        self.assertEqual(referto["errors"], [{
            "field": "codice_fiscale", "campo": "nome", "codice": "E_CF_INCOERENTE_NOME",
            "message": USER_MESSAGE_FALLBACK["E_CF_INCOERENTE_NOME"],
        }])

    @patch(SOGG_REPO, autospec=True)
    def test_genera_cf_dal_db(self, mock_repo):
        """Il calcolo e' del DB (8-bis, `script.fn_codice_fiscale_calcolato`):
        il service passa i dati nella forma del soggetto (sesso maiuscolo, la
        data come data, il luogo `comune_nascita_id` come `comune_id`) e non
        giudica niente, nemmeno il sesso X: lo rifiuta la funzione, col campo.
        Il binding e i rifiuti veri: `tests/db/test_soggetti_cf_coerente_db`
        (5, 6)."""
        from datetime import date
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        repo = mock_repo.return_value
        repo.codice_fiscale_calcolato.return_value = "RSSMRA80A01H501U"
        esito = SoggettiService().genera_cf({
            "cognome": " Rossi ", "nome": "Mario", "sesso": " x ",
            "comune_nascita_id": 7, "data_nascita": "1980-01-01",
        })
        self.assertEqual(esito, {"codice_fiscale": "RSSMRA80A01H501U"})
        repo.codice_fiscale_calcolato.assert_called_once_with(
            cognome="Rossi", nome="Mario", data_nascita=date(1980, 1, 1), sesso="X", comune_id=7,
        )

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pg_ok(self, mock_repo):
        """Happy path: crea soggetto PG."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PG"
        repo.crea_soggetto_pg.return_value = FAKE_UUID
        repo.get_soggetto_contatti.return_value = [{"id": 1}]
        repo.update_contatto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().create_soggetto({
            "tipo_soggetto_dettaglio_id": 3,
            "ragione_sociale": "Test SRL",
            "codice_fiscale": "12345678901",
            "contatto": {"nominativo": "Admin", "tipo_contatto_id": 1, "email": "admin@test.it"},
            "dati_societari": {
                "forma_giuridica_id": 4,
                "id_prov_iscri_rea": 1,
                "iscrizione_rea": "MI-123456",
                "capitale_sociale": 10000.00,
            },
        })
        self.assertEqual(result["id"], FAKE_UUID)
        repo.crea_soggetto_pg.assert_called_once()

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pg_sezione_intera_con_la_data(self, mock_repo):
        """La sezione arriva alla porta INTERA, data di costituzione compresa
        (brief-db-dati-societari-in-creazione §6): fino al 2026-10-22 la data
        si perdeva, e il FE la offriva solo in modifica."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PG"
        repo.crea_soggetto_pg.return_value = FAKE_UUID
        repo.get_soggetto_contatti.return_value = [{"id": 1}]
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_soggetto({
            "tipo_soggetto_dettaglio_id": 3,
            "ragione_sociale": "Test SRL",
            "contatto": {"nominativo": "Admin", "tipo_contatto_id": 1, "email": "admin@test.it"},
            "dati_societari": {
                "forma_giuridica_id": 4, "destinatario_fe": "c", "codice_sdi": " ABC1234 ",
                "data_costituzione": "2020-03-15",
            },
        })
        ds = repo.crea_soggetto_pg.call_args.kwargs["dati_societari"]
        self.assertEqual(str(ds["data_costituzione"]), "2020-03-15")
        self.assertEqual((ds["destinatario_fe"], ds["codice_sdi"]), ("C", "ABC1234"))
        self.assertIsNone(ds["pec_fatturazione"])

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_pf_ditta_individuale_con_la_sezione(self, mock_repo):
        """La DI porta la sua sezione alla porta delle persone fisiche: fino al
        2026-10-22 `_create_pf` non la leggeva, e l'operatore leggeva «creato»
        con la sezione vuota alla riapertura."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.return_value = FAKE_UUID
        repo.get_soggetto_contatti.return_value = [{"id": 1}]
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_soggetto({
            "tipo_soggetto_dettaglio_id": 2,
            "cognome": "Rossi",
            "nome": "Mario",
            "codice_fiscale": "RSSMRA80A01H501Z",
            "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1, "email": "m@r.it"},
            "dati_societari": {"forma_giuridica_id": 9, "destinatario_fe": "P",
                               "pec_fatturazione": "di@pec.it"},
        })
        ds = repo.crea_soggetto_pf.call_args.kwargs["dati_societari"]
        self.assertEqual(
            (ds["forma_giuridica_id"], ds["destinatario_fe"], ds["pec_fatturazione"]),
            (9, "P", "di@pec.it"),
        )

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_senza_sezione_la_porta_non_la_riceve(self, mock_repo):
        """Chiave assente = nessuna sezione: alla porta va None, e QUANDO
        scrivere lo decide il DB dalla policy della natura."""
        repo = mock_repo.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.return_value = FAKE_UUID
        repo.get_soggetto_contatti.return_value = [{"id": 1}]
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_soggetto({
            "tipo_soggetto_dettaglio_id": 1,
            "cognome": "Rossi",
            "nome": "Mario",
            "codice_fiscale": "RSSMRA80A01H501Z",
            "sesso": "M",
            "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1, "email": "m@r.it"},
        })
        self.assertIsNone(repo.crea_soggetto_pf.call_args.kwargs["dati_societari"])

    @patch(SOGG_REPO, autospec=True)
    def test_create_soggetto_dati_societari_contratto(self, mock_repo):
        """In creazione la sezione ha lo stesso contratto della PATCH, per le
        due porte. Prima la PG la leggeva chiave per chiave: una chiave ignota
        o un `null` passavano senza errore."""
        repo = mock_repo.return_value
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        anagrafica = {
            "PF": {"cognome": "Rossi", "nome": "Mario", "codice_fiscale": "RSSMRA80A01H501Z"},
            "PG": {"ragione_sociale": "Test SRL"},
        }
        for natura, campi in anagrafica.items():
            repo.get_natura_by_tipo_id.return_value = natura
            for sezione in (None, [], {"soggetto_id": FAKE_UUID}, {"data_costituzione": "x"}):
                with self.subTest(natura=natura, sezione=sezione):
                    with self.assertRaises(ServiceError) as ctx:
                        SoggettiService().create_soggetto({
                            "tipo_soggetto_dettaglio_id": 2, **campi,
                            "contatto": {"nominativo": "X", "tipo_contatto_id": 1,
                                         "email": "x@x.it"},
                            "dati_societari": sezione,
                        })
                    self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.crea_soggetto_pf.assert_not_called()
        repo.crea_soggetto_pg.assert_not_called()


class TestSoggettiUpdate(TestCase):
    """Test aggiornamento soggetti."""

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_ok(self, mock_repo):
        """Aggiorna campi soggetto."""
        mock_repo.return_value.update_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().update_soggetto(FAKE_UUID, {"cognome": "Bianchi"})
        self.assertTrue(result["updated"])

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_not_found(self, mock_repo):
        """Soggetto inesistente → E_ANAG_NOT_FOUND."""
        mock_repo.return_value.update_soggetto.return_value = False
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().update_soggetto(FAKE_UUID, {"cognome": "X"})
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_sesso_stessa_forma_della_creazione(self, mock_repo):
        """Il sesso in modifica ha la forma della creazione: «x» e' «X», il
        vuoto e' None. Prima la creazione normalizzava e l'update no: «x»
        finiva nel CHECK `chk_soggetti_sesso` come rifiuto d'integrita'."""
        mock_repo.return_value.update_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for sesso, atteso in ((" x ", "X"), ("f", "F"), ("  ", None), (None, None)):
            with self.subTest(sesso=sesso):
                SoggettiService().update_soggetto(FAKE_UUID, {"sesso": sesso})
                payload = mock_repo.return_value.update_soggetto.call_args.args[1]
                self.assertEqual(payload["sesso"], atteso)

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_flag_fiscali_ok(self, mock_repo):
        """I0/D8: `split_payment` e `cliente_pa` arrivano al repository.

        ⭐ La sede e' il SOGGETTO e non il ruolo: un ente E' o NON E' una
        Pubblica Amministrazione, e non lo e' per il gas e non per l'acqua.
        Prima stavano su `anagrafiche.clienti`, che e' una riga per fornitura.
        """
        mock_repo.return_value.update_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().update_soggetto(
            FAKE_UUID, {"split_payment": "S", "cliente_pa": "S"},
        )
        self.assertTrue(result["updated"])
        payload = mock_repo.return_value.update_soggetto.call_args.args[1]
        self.assertEqual(payload["split_payment"], "S")
        self.assertEqual(payload["cliente_pa"], "S")

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_flag_fiscali_normalizza(self, mock_repo):
        """Minuscole e spazi sono normalizzati prima dell'UPDATE.

        ⚠️ La colonna e' `character(1)` con CHECK ('S','N'): senza normalizzare,
        una 's' finirebbe a DB come violazione di vincolo invece che come
        valore valido.
        """
        mock_repo.return_value.update_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        originale = {"split_payment": " s "}
        SoggettiService().update_soggetto(FAKE_UUID, originale)
        payload = mock_repo.return_value.update_soggetto.call_args.args[1]
        self.assertEqual(payload["split_payment"], "S")
        # ⭐ Il payload del chiamante NON viene mutato: qui arriva `request.data`
        #   della view, e normalizzarlo sul posto sarebbe un effetto collaterale
        #   che il nome della funzione non annuncia. Su un `QueryDict`
        #   immutabile l'assegnamento avrebbe anche sollevato.
        self.assertEqual(originale, {"split_payment": " s "})

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_flag_fiscali_valore_ignoto(self, mock_repo):
        """Un valore fuori da ('S','N') e' respinto con la SUA classe.

        ⛔ Il guard non e' ridondante rispetto al CHECK a DB: dice quale campo
        e quali valori. Senza, il CHECK uscirebbe come validazione generica
        (`rifiuto_integrita`, dal 2026-10-07; prima `update_with_dedup` lo
        traduceva in «Codice fiscale o partita IVA duplicata», il falso).
        ⭐ E il valore sbagliato non e' innocuo: 'Y' si comporterebbe come «non
        applicare lo split» al primo `= 'S'`, cioe' un errore fiscale silenzioso
        nella direzione peggiore.
        """
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().update_soggetto(FAKE_UUID, {"split_payment": "Y"})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.update_soggetto.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_dati_societari_al_verbo(self, mock_repo):
        """Parte B (brief-db-dati-fiscali-e-societari-del-soggetto): la chiave
        `dati_societari` va al verbo DB, STATO INTERO — una chiave assente
        arriva come None — e DOPO l'update del soggetto.

        ⚠️ Che l'ordine sia giusto lo prova il test sul DB vero (natura e forma
        nella stessa PATCH); qui si prova che la natura NON finisce nel verbo
        e i dati societari NON finiscono nell'UPDATE di `soggetti`.
        """
        mock_repo.return_value.update_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().update_soggetto(FAKE_UUID, {
            "tipo_soggetto_dettaglio_id": "4",
            "dati_societari": {
                "forma_giuridica_id": 7, "codice_sdi": " ABC1234 ",
                "destinatario_fe": "c", "capitale_sociale": 1000.5,
                "data_costituzione": "2020-03-15",
            },
        })
        payload = mock_repo.return_value.update_soggetto.call_args.args[1]
        self.assertEqual(payload, {"tipo_soggetto_dettaglio_id": 4})
        kwargs = mock_repo.return_value.scrivi_dati_societari.call_args.args[1]
        self.assertEqual(kwargs["forma_giuridica_id"], 7)
        self.assertEqual(kwargs["codice_sdi"], "ABC1234")
        self.assertEqual(kwargs["destinatario_fe"], "C")
        self.assertEqual(str(kwargs["capitale_sociale"]), "1000.5")
        self.assertEqual(str(kwargs["data_costituzione"]), "2020-03-15")
        # Stato intero: cio' che non c'e' e' None, non «non toccare».
        self.assertIsNone(kwargs["pec_fatturazione"])
        self.assertIsNone(kwargs["iscrizione_rea"])

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_solo_dati_societari_non_tocca_il_soggetto(self, mock_repo):
        """Con i soli dati societari non c'e' un UPDATE vuoto (che direbbe «non
        trovato»): il soggetto inesistente lo dice il verbo."""
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().update_soggetto(
            FAKE_UUID, {"dati_societari": {"forma_giuridica_id": 7}},
        )
        self.assertTrue(result["updated"])
        mock_repo.return_value.update_soggetto.assert_not_called()
        mock_repo.return_value.scrivi_dati_societari.assert_called_once()

    @patch(SOGG_REPO, autospec=True)
    def test_update_soggetto_dati_societari_contratto(self, mock_repo):
        """Il contratto della sezione: un oggetto, con le sole chiavi del verbo.
        Fuori contratto → 400 E_ANAG_VALIDAZIONE, e niente scrive."""
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for sezione in (None, [], "x", {"soggetto_id": FAKE_UUID}, {"forma_giuridica_id": "abc"}):
            with self.subTest(sezione=sezione):
                with self.assertRaises(ServiceError) as ctx:
                    SoggettiService().update_soggetto(FAKE_UUID, {"dati_societari": sezione})
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.update_soggetto.assert_not_called()
        mock_repo.return_value.scrivi_dati_societari.assert_not_called()


class TestSoggettiContatti(TestCase):
    """Test contatti soggetto."""

    @patch(SOGG_REPO, autospec=True)
    def test_create_contatto_ok(self, mock_repo):
        """Crea contatto."""
        repo = mock_repo.return_value
        repo.exists_soggetto.return_value = True
        repo.crea_contatto.return_value = {"id": 10, "nominativo": "Luigi Verdi"}
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().create_contatto(
            FAKE_UUID, {"nominativo": "Luigi Verdi", "tipo_contatto_id": 2},
        )
        self.assertEqual(result["nominativo"], "Luigi Verdi")
        self.assertEqual(repo.crea_contatto.call_args.kwargs["tipo_contatto_id"], 2)

    @patch(SOGG_REPO, autospec=True)
    def test_create_contatto_incompleto(self, mock_repo):
        """Nominativo o tipo mancanti → E_CONTATTO_INCOMPLETO col campo da
        accendere, prima del DB (fino al 2026-10-09 il tipo mancante arrivava
        al NOT NULL e usciva `E_DATABASE`)."""
        repo = mock_repo.return_value
        repo.exists_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for payload, campo in (
            ({"nominativo": "", "tipo_contatto_id": 2}, "nominativo"),
            ({"nominativo": "Luigi Verdi"}, "tipo_contatto_id"),
        ):
            with self.subTest(campo=campo):
                with self.assertRaises(ServiceError) as ctx:
                    SoggettiService().create_contatto(FAKE_UUID, payload)
                self.assertEqual(ctx.exception.code, "E_CONTATTO_INCOMPLETO")
                self.assertIn(campo, ctx.exception.fields)
        repo.crea_contatto.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_update_contatto_not_found(self, mock_repo):
        """Contatto inesistente → E_ANAG_NOT_FOUND."""
        mock_repo.return_value.update_contatto.return_value = False
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().update_contatto(999, {"nominativo": "X"})
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")


class TestSoggettiIndirizzi(TestCase):
    """Test indirizzi soggetto."""

    @patch(SOGG_REPO, autospec=True)
    def test_create_indirizzo_soggetto_ok(self, mock_repo):
        """Crea indirizzo soggetto."""
        repo = mock_repo.return_value
        repo.exists_soggetto.return_value = True
        repo.crea_indirizzo_soggetto.return_value = 42
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().create_indirizzo_soggetto(FAKE_UUID, {
            "tipo_indirizzo_codice_interno": "RES",
            "indirizzo_dettaglio_id": 100,
        })
        self.assertEqual(result["id"], 42)

    @patch(SOGG_REPO, autospec=True)
    def test_create_indirizzo_libero_porta_comune_e_cap(self, mock_repo):
        """L'indirizzo libero del soggetto arriva alla madre com'e', nell'oggetto
        della firma nuova (2026-10-18): la forma estera compresa, vuoti tolti.
        La sua completezza la giudica il guard della tabella."""
        repo = mock_repo.return_value
        repo.exists_soggetto.return_value = True
        repo.crea_indirizzo_soggetto.return_value = 43
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_indirizzo_soggetto(FAKE_UUID, {
            "tipo_indirizzo_codice_interno": "RES", "indirizzo_libero": "Hauptstrasse 5",
            "stato_id": 1, "locality": "Berlin", "postal_code": "10115", "administrative_area": "",
        })
        repo.crea_indirizzo_soggetto.assert_called_once_with(FAKE_UUID, {
            "tipo_indirizzo_codice_interno": "RES", "indirizzo_libero": "Hauptstrasse 5",
            "stato_id": 1, "locality": "Berlin", "postal_code": "10115",
        })

    @patch(SOGG_REPO, autospec=True)
    def test_create_indirizzo_missing_tipo(self, mock_repo):
        """Tipo mancante → E_ANAG_VALIDAZIONE."""
        mock_repo.return_value.exists_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_indirizzo_soggetto(FAKE_UUID, {
                "indirizzo_dettaglio_id": 100,
            })
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")

    @patch(SOGG_REPO, autospec=True)
    def test_create_indirizzo_chiave_vecchia_rifiutata(self, mock_repo):
        """La chiave d'ingresso e' `tipo_indirizzo_codice_interno` (2026-11-01,
        regola C del naming): la vecchia `tipo_indirizzo_codice` vale come tipo
        mancante, e il DB la rifiuterebbe con E_CAMPO_NON_AMMESSO. Nessun alias,
        ne' qui ne' nella madre."""
        repo = mock_repo.return_value
        repo.exists_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_indirizzo_soggetto(FAKE_UUID, {
                "tipo_indirizzo_codice": "RES", "indirizzo_dettaglio_id": 100,
            })
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.crea_indirizzo_soggetto.assert_not_called()


class TestSoggettiRuoli(TestCase):
    """Test ruoli soggetto."""

    @patch(SOGG_REPO, autospec=True)
    def test_assign_ruolo_ok(self, mock_repo):
        """Assegna ruolo."""
        repo = mock_repo.return_value
        repo.exists_soggetto.return_value = True
        repo.assign_ruolo.return_value = 5
        repo.resolve_tipo_ruolo.return_value = {
            "codice_interno": "VT", "codice": "VETTORE", "descrizione": "Vettore",
        }
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().assign_ruolo(FAKE_UUID, {"codice_ruolo": "VETTORE"})
        self.assertEqual(result["id"], 5)
        # Al DB arriva il codice interno gia' risolto: la risoluzione ha una sede sola.
        repo.assign_ruolo.assert_called_once_with(FAKE_UUID, "VT")
        repo.crea_indirizzo_ruolo.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_assign_ruolo_con_flusso_dedicato_rifiutato(self, mock_repo):
        """I ruoli con un flusso dedicato non nascono dall'endpoint generico
        (decisione di Tid, 2026-10-09): rifiuto sul campo, nessuna scrittura."""
        repo = mock_repo.return_value
        repo.exists_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for codice in ("CL", "FO", "EF", "RIS_UMANA"):
            with self.subTest(codice=codice):
                # Codice e descrizione finti e diversi dal codice interno: il
                # messaggio mostra cio' che viene dal DB, non la chiave.
                repo.resolve_tipo_ruolo.return_value = {
                    "codice_interno": codice, "codice": f"COD_{codice}",
                    "descrizione": f"Descr {codice}",
                }
                with self.assertRaises(ServiceError) as ctx:
                    SoggettiService().assign_ruolo(FAKE_UUID, {"codice_ruolo": codice})
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
                self.assertEqual(ctx.exception.context.get("field"), "codice_ruolo")
                self.assertEqual(ctx.exception.context.get("codice_ruolo"), f"COD_{codice}")
                self.assertIn(f"Descr {codice}", ctx.exception.message)
        repo.assign_ruolo.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_assign_ruolo_con_indirizzi_del_ruolo(self, mock_repo):
        """Gli indirizzi del payload diventano indirizzi DEL RUOLO, scritti dalla
        madre del DB (`fn_crea_indirizzi_ruolo`, che legge il tipo di ruolo e
        clona gli obbligatori mancanti). Fino al 2026-10-09 l'endpoint non li
        accettava; dal 2026-10-18 la matrice non si legge piu' qui."""
        repo = mock_repo.return_value
        repo.exists_soggetto.return_value = True
        repo.assign_ruolo.return_value = 5
        repo.resolve_tipo_ruolo.return_value = {
            "codice_interno": "GE", "codice": "GESTORE", "descrizione": "Gestore",
        }
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().assign_ruolo(FAKE_UUID, {
            "codice_ruolo": "GESTORE",
            "indirizzi": [{"tipo_indirizzo_codice_interno": "SEDELEG", "indirizzo_dettaglio_id": 77, "scala": " "}],
        })
        repo.crea_indirizzi_ruolo.assert_called_once_with(
            5, [{"tipo_indirizzo_codice_interno": "SEDELEG", "indirizzo_dettaglio_id": 77}],
        )

    @patch(SOGG_REPO, autospec=True)
    def test_indirizzi_ruolo_contratto_dell_elemento(self, mock_repo):
        """Un id della via non positivo si ferma prima di scrivere; un elemento
        che non e' un oggetto pure, e un elenco che non e' una lista (era un
        TypeError, cioe' un 500). La via nuova senza comune non si ferma qui:
        la rifiuta `fn_create_indirizzo` col campo (§21.7, 2026-11-26)."""
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for indirizzi in (
            [{"tipo_indirizzo_codice_interno": "FATT", "toponomastica_id": -1, "descrizione_via": "Roma", "codice_postale_id": 3}],
            ["FATT"],
            5,
            {"tipo_indirizzo_codice_interno": "FATT"},
        ):
            with self.subTest(indirizzi=indirizzi), self.assertRaises(ServiceError) as ctx:
                SoggettiService().create_indirizzi_ruolo(5, indirizzi)
            self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.crea_indirizzi_ruolo.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_assign_ruolo_missing_codice(self, mock_repo):
        """Codice vuoto → E_ANAG_VALIDAZIONE."""
        mock_repo.return_value.exists_soggetto.return_value = True
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().assign_ruolo(FAKE_UUID, {"codice_ruolo": ""})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")


class TestAutoCloneIndirizzi(TestCase):
    """Gli indirizzi della creazione vanno alla madre plurale del DB
    (`fn_crea_indirizzi_soggetto`): copia degli obbligatori, salto dei tipi
    presenti e via di ogni elemento sono regole sue, provate dal pgTAP
    `anagrafiche/test-indirizzi-singolare-e-plurale-v1`. Qui: che cosa le
    arriva. Dal 2026-10-19 (R-DB-16b); fino ad allora la copia la faceva il
    backend con la matrice letta da `LookupRepository`."""

    _PAYLOAD = {
        "tipo_soggetto_dettaglio_id": 1,
        "cognome": "Rossi", "nome": "Mario",
        "codice_fiscale": "RSSMRA80A01H501Z",
        "sesso": "M",
        "contatto": {"nominativo": "Mario Rossi", "tipo_contatto_id": 1},
    }

    def _repo(self, mock_sogg):
        repo = mock_sogg.return_value
        repo.get_natura_by_tipo_id.return_value = "PF"
        repo.crea_soggetto_pf.return_value = FAKE_UUID
        repo.get_soggetto_contatti.return_value = [{"id": 1}]
        repo.update_contatto.return_value = True
        repo.crea_indirizzi_soggetto.return_value = 2
        return repo

    @patch(SOGG_REPO, autospec=True)
    def test_auto_clone_tipi_obbligatori(self, mock_sogg):
        """auto_clone assente vale vero: la madre copia gli obbligatori. Ogni
        elemento le arriva con la SUA via, le stringhe vuote tolte."""
        repo = self._repo(mock_sogg)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_soggetto({
            **self._PAYLOAD,
            "indirizzi": [
                {"tipo_indirizzo_codice_interno": "RESID", "stradario_id": 100, "civico": 1, "scala": ""},
                {"tipo_indirizzo_codice_interno": "FATT", "stradario_id": 200, "civico": 9},
            ],
        })
        repo.crea_indirizzi_soggetto.assert_called_once_with(
            FAKE_UUID,
            [
                {"tipo_indirizzo_codice_interno": "RESID", "stradario_id": 100, "civico": 1},
                {"tipo_indirizzo_codice_interno": "FATT", "stradario_id": 200, "civico": 9},
            ],
            copia_obbligatori=True,
        )
        repo.crea_indirizzo_soggetto.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_no_auto_clone_if_flag_false(self, mock_sogg):
        """auto_clone=False: la madre non copia."""
        repo = self._repo(mock_sogg)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_soggetto({
            **self._PAYLOAD,
            "indirizzi": [{"tipo_indirizzo_codice_interno": "RESID", "stradario_id": 100, "civico": 1}],
            "auto_clone": False,
        })
        self.assertIs(repo.crea_indirizzi_soggetto.call_args.kwargs["copia_obbligatori"], False)

    @patch(SOGG_REPO, autospec=True)
    def test_senza_indirizzi_la_madre_non_si_chiama(self, mock_sogg):
        repo = self._repo(mock_sogg)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().create_soggetto(dict(self._PAYLOAD))
        repo.crea_indirizzi_soggetto.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_id_della_via_non_positivo_e_un_400_prima_della_madre(self, mock_sogg):
        """Il contratto degli id della via (`indirizzo_per_madre`) resta: un id
        <= 0 non arriva al DB. La completezza della via nuova invece la giudica
        il DB, col campo (§21.7, 2026-11-26): un elemento senza i suoi campi
        arriva alla madre."""
        repo = self._repo(mock_sogg)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_soggetto({
                **self._PAYLOAD,
                "indirizzi": [{"tipo_indirizzo_codice_interno": "RESID", "comune_id": 0, "civico": 1}],
            })
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.crea_indirizzi_soggetto.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_auto_clone_non_booleano_e_un_400(self, mock_sogg):
        """La stringa "false" non e' un booleano: con `bool(...)` accendeva la copia."""
        repo = self._repo(mock_sogg)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_soggetto({
                **self._PAYLOAD,
                "indirizzi": [{"tipo_indirizzo_codice_interno": "RESID", "stradario_id": 100, "civico": 1}],
                "auto_clone": "false",
            })
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.crea_soggetto_pf.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_indirizzi_malformati_non_si_scartano(self, mock_sogg):
        """Un elenco che non e' una lista, o un elemento che non e' un oggetto, e'
        un 400: fino al 2026-10-19 si scartavano e il soggetto nasceva senza."""
        repo = self._repo(mock_sogg)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        for indirizzi in ({"tipo_indirizzo_codice_interno": "RESID"}, ["RESID"]):
            with self.subTest(indirizzi=indirizzi), self.assertRaises(ServiceError) as ctx:
                SoggettiService().create_soggetto({**self._PAYLOAD, "indirizzi": indirizzi})
            self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.crea_soggetto_pf.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_fk_dentro_la_madre_e_un_400(self, mock_sogg):
        """Una FK violata dentro la madre plurale e' `E_ANAG_FK`, non un 500."""
        from apps.core.tests.db_error_fakes import SQLSTATE_FK, make_integrity_error
        repo = self._repo(mock_sogg)
        repo.crea_indirizzi_soggetto.side_effect = make_integrity_error(
            SQLSTATE_FK, vincolo="fk_indirizzi_soggetti_stato",
        )
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().create_soggetto({
                **self._PAYLOAD,
                "indirizzi": [{"tipo_indirizzo_codice_interno": "RESID", "stradario_id": 100, "civico": 1}],
            })
        self.assertEqual(ctx.exception.code, "E_ANAG_FK")


class TestResolveFiltriExportLabel(TestCase):
    """DEF-1: traduzione filtri attivi in label leggibili per header export."""

    @patch(SOGG_REPO, autospec=True)
    def test_resolve_filtri_export_label_completo(self, mock_repo):
        """Mapping completo (la ricerca la dichiara `filtri_export_con_ricerca`): tipo_soggetto_dettaglio_id."""
        repo = mock_repo.return_value
        repo.get_tipo_soggetto_dettaglio_descrizione.return_value = "Persona Fisica"

        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().resolve_filtri_export_label(
            tipo_soggetto_dettaglio_id=3,
        )

        self.assertEqual(result, {"Tipo": "Persona Fisica"})
        repo.get_tipo_soggetto_dettaglio_descrizione.assert_called_once_with(3)

    @patch(SOGG_REPO, autospec=True)
    def test_resolve_filtri_export_label_fallback_id(self, mock_repo):
        """Lookup descrizione mancante (id obsoleto): fallback 'id=N'."""
        repo = mock_repo.return_value
        repo.get_tipo_soggetto_dettaglio_descrizione.return_value = None

        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().resolve_filtri_export_label(
            tipo_soggetto_dettaglio_id=999,
        )

        self.assertEqual(result, {"Tipo": "id=999"})

    @patch(SOGG_REPO, autospec=True)
    def test_resolve_filtri_export_label_vuoto(self, mock_repo):
        """Nessun filtro attivo: dict vuoto."""
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().resolve_filtri_export_label()

        self.assertEqual(result, {})
        mock_repo.return_value.get_tipo_soggetto_dettaglio_descrizione.assert_not_called()


class TestSearchRuoliLookup(TestCase):
    """Test lookup ricco soggetti-ruoli (selezione contesto pratica)."""

    @patch(SOGG_REPO, autospec=True)
    def test_search_ruoli_lookup_ok(self, mock_repo):
        """Happy path: delega al repo; tipo_ruolo e' il codice_interno, passa com'e' (solo strip)."""
        repo = mock_repo.return_value
        repo.search_ruoli_lookup.return_value = (
            [{
                "soggetto_id": FAKE_UUID, "soggetto_ruolo_id": 7,
                "ruolo_codice_interno": "CL", "ruolo_descrizione": "Cliente",
                "ragione_sociale_completa": "Rossi Mario",
                "id_fiscale": "RSSMRA80A01H501U", "soggetto_codice": "SOG-1",
                "n_billing_account": 2,
            }],
            1,
        )
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().search_ruoli_lookup(
            q="  rossi ", tipo_ruolo=" CL ", emittente_ids=[5],
        )
        self.assertEqual(result["total_count"], 1)
        self.assertEqual(result["results"][0]["ruolo_codice_interno"], "CL")
        self.assertEqual(result["limit"], 20)
        repo.search_ruoli_lookup.assert_called_once_with(
            q="rossi", tipo_ruolo="CL", emittente_ids=[5], limit=20,
            con_ruolo=False, solo_utilizzabili=False,
        )

    @patch(SOGG_REPO, autospec=True)
    def test_search_ruoli_lookup_q_troppo_corta(self, mock_repo):
        """q < 2 char solleva E_ANAG_VALIDAZIONE senza chiamare il repo."""
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().search_ruoli_lookup(q="r")
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.search_ruoli_lookup.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_search_ruoli_lookup_limit_cap(self, mock_repo):
        """limit oltre il massimo viene cappato a 50."""
        repo = mock_repo.return_value
        repo.search_ruoli_lookup.return_value = ([], 0)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().search_ruoli_lookup(q="rossi", limit=999)
        self.assertEqual(result["limit"], 50)
        _, kwargs = repo.search_ruoli_lookup.call_args
        self.assertEqual(kwargs["limit"], 50)

    @patch(SOGG_REPO, autospec=True)
    def test_search_ruoli_lookup_con_ruolo(self, mock_repo):
        """con_ruolo arriva al repo, senza restringere il tipo di ruolo."""
        repo = mock_repo.return_value
        repo.search_ruoli_lookup.return_value = ([], 0)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().search_ruoli_lookup(q="rossi", con_ruolo=True)
        _, kwargs = repo.search_ruoli_lookup.call_args
        self.assertTrue(kwargs["con_ruolo"])
        self.assertIsNone(kwargs["tipo_ruolo"])

    @patch(SOGG_REPO, autospec=True)
    def test_search_ruoli_lookup_solo_utilizzabili(self, mock_repo):
        """solo_utilizzabili arriva al repo col tipo di ruolo (il picker del vettore)."""
        repo = mock_repo.return_value
        repo.search_ruoli_lookup.return_value = ([], 0)
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        SoggettiService().search_ruoli_lookup(q="rossi", tipo_ruolo="VT", solo_utilizzabili=True)
        _, kwargs = repo.search_ruoli_lookup.call_args
        self.assertTrue(kwargs["solo_utilizzabili"])
        self.assertFalse(kwargs["con_ruolo"])
        self.assertEqual(kwargs["tipo_ruolo"], "VT")


class TestGetRuoliLookupById(TestCase):
    """Test restore by-id del lookup contesto pratica."""

    @patch(SOGG_REPO, autospec=True)
    def test_by_id_ruolo_ok(self, mock_repo):
        """Restore riga ruolo via soggetto_ruolo_id."""
        repo = mock_repo.return_value
        repo.get_ruolo_lookup_by_id.return_value = {
            "soggetto_id": FAKE_UUID, "soggetto_ruolo_id": 165,
            "ruolo_codice_interno": "CL", "n_billing_account": 1,
        }
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().get_ruoli_lookup_by_id(soggetto_ruolo_id=165, emittente_ids=[7])
        self.assertEqual(result["ruolo_codice_interno"], "CL")
        # Lo scope arriva al repository: e' li' che decide (D10-bis).
        repo.get_ruolo_lookup_by_id.assert_called_once_with(
            soggetto_ruolo_id=165, soggetto_id=None, emittente_ids=[7],
        )

    @patch(SOGG_REPO, autospec=True)
    def test_by_id_senza_ruolo_ok(self, mock_repo):
        """Restore riga 'senza ruolo' via soggetto_id (UUID)."""
        repo = mock_repo.return_value
        repo.get_ruolo_lookup_by_id.return_value = {
            "soggetto_id": FAKE_UUID, "soggetto_ruolo_id": None,
            "ruolo_codice_interno": None, "n_billing_account": 0,
        }
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        result = SoggettiService().get_ruoli_lookup_by_id(soggetto_id=FAKE_UUID, emittente_ids=None)
        self.assertIsNone(result["soggetto_ruolo_id"])

    @patch(SOGG_REPO, autospec=True)
    def test_by_id_chiavi_entrambe_o_nessuna(self, mock_repo):
        """Zero o due chiavi → E_ANAG_VALIDAZIONE (esattamente una richiesta)."""
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().get_ruoli_lookup_by_id(emittente_ids=None)
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        with self.assertRaises(ServiceError):
            SoggettiService().get_ruoli_lookup_by_id(
                soggetto_ruolo_id=1, soggetto_id=FAKE_UUID, emittente_ids=None,
            )
        mock_repo.return_value.get_ruolo_lookup_by_id.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_by_id_uuid_malformato(self, mock_repo):
        """soggetto_id non-UUID → E_ANAG_VALIDAZIONE prima del repo."""
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().get_ruoli_lookup_by_id(soggetto_id="non-un-uuid", emittente_ids=None)
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        mock_repo.return_value.get_ruolo_lookup_by_id.assert_not_called()

    @patch(SOGG_REPO, autospec=True)
    def test_by_id_not_found(self, mock_repo):
        """Record inesistente o fuori scope → E_ANAG_NOT_FOUND."""
        mock_repo.return_value.get_ruolo_lookup_by_id.return_value = None
        from apps.anagrafiche.services.soggetti_service import SoggettiService
        with self.assertRaises(ServiceError) as ctx:
            SoggettiService().get_ruoli_lookup_by_id(soggetto_ruolo_id=999, emittente_ids=[7])
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")
