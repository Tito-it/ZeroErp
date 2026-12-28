# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La creazione di clienti (con billing account) e fornitori sul
#        DATABASE VERO. Dal 2026-10-18 (2b-2 di
#        brief-db-processi-accensione-per-ambiente) la fanno le madri del DB
#        `anagrafiche.fn_crea_cliente` e `fn_crea_fornitore`, chiamate dai
#        service: lo stato di nascita, la data operativa e i DEFAULT delle
#        chiavi assenti sono regole della madre, e qui si prova che arrivino —
#        cio' che i test di servizio, che mockano il repository, non vedono.
# Note: ⚠️ Il mondo si COSTRUISCE (`dbops.fn_pgtap_crea_mondo_cliente`,
#       `fn_pgtap_crea_soggetto_pg`), in transazione ANNULLATA. Opt-in
#       `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
#       ⛔ Fino al 2026-10-18 il file provava le INSERT del repository
#       (`execute_dynamic_insert`) e il rifiuto delle chiavi fuori whitelist
#       senza DB: quelle INSERT sono ritirate, e la chiave estranea la
#       rifiuta la madre (`E_CAMPO_NON_AMMESSO`, pgTAP delle madri).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) ScritturaClientiFornitoriDbTests.test_billing_account_e_cliente
   BA nuovo: `fatturazione_ordini` assente -> DEFAULT CONFERMATO, parent NULL.
   Cliente: stato AT e data di attivazione di oggi dalla madre, garanzia al DEFAULT,
   che e' il tipo che `GET /clienti/form-defaults/` propone (stesso lettore, stesso
   `p_chi`); il dettaglio ne porta codice e descrizione dal catalogo (2026-12-01).
2) ScritturaClientiFornitoriDbTests.test_fornitore_nasce_ve
   stato VE dalla madre, opzionali assenti al DEFAULT, `note` scritta, codice generato.
3) ScritturaClientiFornitoriDbTests.test_fornitore_privato_coi_soli_obbligatori_della_natura
   un privato diventa fornitore dal flusso Fornitori con i soli indirizzi che il picker del
   ruolo da assegnare, letto col soggetto, segna obbligatori (la fatturazione, non la sede
   legale): i guard differiti, richiusi, non rifiutano (R-4 di
   brief-db-fornitore-privato-indirizzi, 2026-11-17).
4) ScritturaClientiFornitoriDbTests.test_update_cliente_chiave_estranea_la_rifiuta_la_madre
   la PATCH con una chiave estranea arriva alla fn madre, che risponde
   E_CAMPO_NON_AMMESSO e non scrive la categoria; senza l'estranea passa (2026-12-01).
5) ScritturaClientiFornitoriDbTests.test_fornitore_una_riga_per_azienda
   lo stesso soggetto fornitore di due aziende: due righe sullo stesso ruolo; ogni
   operatore vede in lista e in dettaglio la sua, con la ragione sociale della sua
   azienda, e quella dell'altra e' un 404; la seconda per la stessa azienda e'
   E_ANAG_DUPLICATO con la frase dell'azienda (brief-db-fornitore-per-azienda).
6) ScritturaClientiFornitoriDbTests.test_etichette_e_ruolo_di_un_altra_azienda
   le etichette di un soggetto (lista e scheda): fornitore e reseller di A si vedono da A
   e non da B, il vettore da tutti e due, senza restrizioni tutte; alla nascita B sa che
   il ruolo c'e' gia' (`ruolo_gia_presente`: gli indirizzi sono comuni).
7) ScritturaClientiFornitoriDbTests.test_form_defaults_valuta_dell_azienda
   la valuta proposta per un fornitore nuovo e' quella dell'azienda di chi agisce.
8) ScritturaClientiFornitoriDbTests.test_altre_forniture_e_indirizzo_per_tutte
   sotto la RLS, soggetto gia' cliente di due aziende: le altre forniture sono le sole non
   chiuse dell'azienda di lavoro, anche per il super amministratore; «solo per questa» non
   tocca le altre, «per tutte» le cambia, mai quelle dell'altra azienda ne' la chiusa
   (D-F-7 di brief-db-fornitore-per-azienda, 2026-12-27).
"""
from __future__ import annotations

import unittest

from django.db import DatabaseError, connection, transaction

from apps.anagrafiche.tests.db._matrice_indirizzi import imposta_matrice
from apps.core.services.db_error_fields import db_error_code
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    Annulla,
    apri_contesto_operatore,
    apri_contesto_su,
    apri_operatore_costruito,
    apri_super_admin_costruito,
    richiedi_db_provvisto,
    richiedi_ruolo_soggetto_a_rls,
)


class ScritturaClientiFornitoriDbTests(unittest.TestCase):
    def setUp(self):
        richiedi_db_provvisto("dbops.fn_pgtap_crea_mondo_cliente(text,character varying)")

    # Scopo: un cliente manuale nato dal service, cioe' dalla madre, nel contesto
    #        di un operatore costruito. Si chiama dentro la transazione annullata
    #        del test. Restituisce l'esito di `crea_cliente` e la categoria del BA.
    @staticmethod
    def _cliente_manuale(cur) -> tuple[dict, int]:
        from apps.anagrafiche.services.clienti_service import ClientiService

        # Il contesto dell'operatore pgTAP (con un emittente): la madre
        # rilegge BA e cliente sotto la RLS, e il legame BA → emittente
        # lo scrive il trigger da chi agisce.
        # ⭐ L'operatore si COSTRUISCE (BB `apri_operatore_costruito`, 2026-11-27):
        #    senza argomento `fn_pgtap_set_contesto_operatore` sceglieva il primo
        #    operatore del DB, cioe' i dati della macchina, e scriveva le GUC per la
        #    sessione.
        apri_operatore_costruito(cur)
        cur.execute(
            "CREATE TEMP TABLE _mondo AS "
            "SELECT m.* FROM dbops.fn_pgtap_crea_mondo_cliente('SCRCLI') m"
        )
        cur.execute(
            "SELECT ba.categoria_cliente_id"
            "  FROM _mondo m"
            "  JOIN anagrafiche.billing_account ba ON ba.id = m.billing_account_id"
        )
        (categoria_id,) = cur.fetchone()
        # ⚠️ L'utility del cliente MANUALE: `richiede_pdp = false`, come
        #    pretende `crea_cliente` (e il trigger
        #    `trgfn_clienti_sync_utility_from_ba`, E_PDP_OBBLIGATORIO).
        cur.execute(
            "SELECT id FROM config.utilities WHERE NOT richiede_pdp ORDER BY id LIMIT 1"
        )
        riga = cur.fetchone()
        if riga is None:
            raise unittest.SkipTest("nessuna utility senza PDP a catalogo")
        utility_id = riga[0]
        # Un soggetto NUOVO: «un cliente manuale per soggetto, utility e
        # azienda» (D33) rifiuterebbe un secondo cliente sul mondo.
        cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('Cliente scrcli')")
        soggetto_id = str(cur.fetchone()[0])
        # La finestra differita: istanza e indirizzi del ruolo li
        # pretendono i guard al COMMIT, che qui non arriva.
        cur.execute("SET CONSTRAINTS ALL DEFERRED")

        esito = ClientiService().crea_cliente({
            "soggetto_id": soggetto_id, "utility_id": utility_id,
            "ba_categoria_cliente_id": categoria_id, "servizio_da_fatturare": False,
        })
        return esito, categoria_id

    # 1. Un cliente manuale dal service, cioe' dalla madre: istanza fittizia,
    #    BA nuovo e cliente in un'istruzione.
    def test_billing_account_e_cliente(self):
        from apps.anagrafiche.services.clienti_service import ClientiService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                esito, categoria_id = self._cliente_manuale(cur)
                cur.execute(
                    "SELECT fatturazione_ordini, parent_account_id, categoria_cliente_id,"
                    "       istanza_utility_id"
                    "  FROM anagrafiche.billing_account WHERE id = %s",
                    [esito["billing_account_id"]],
                )
                self.assertEqual(
                    cur.fetchone(),
                    ("CONFERMATO", None, categoria_id, esito["istanza_utility_id"]),
                )
                cur.execute(
                    """
                    SELECT sc.codice_interno, cl.data_attivazione, cl.garanzia_tipo,
                           cl.servizio_da_fatturare, cl.soggetto_ruolo_id
                      FROM anagrafiche.clienti cl
                      JOIN config.stati_cliente sc ON sc.id = cl.stato_cliente_id
                     WHERE cl.id = %s
                    """,
                    [esito["id"]],
                )
                stato, attivazione, garanzia_tipo, da_fatturare, sr_id = cur.fetchone()
                self.assertEqual(stato, "AT")
                self.assertEqual(sr_id, esito["soggetto_ruolo_id"])
                cur.execute("SELECT script.fn_data_operativa()")
                self.assertEqual(attivazione, cur.fetchone()[0])
                # Chiave assente -> il DEFAULT della colonna, che e' il tipo
                # che il form propone: il form lo mostra, il DB lo scrive.
                # ⛔ Fino al 2026-12-01 era la costante 'D'; ora e' il parametro
                #    GARANZIA_TIPO_PROPOSTO, e un override lo cambia per tutti e due.
                proposto = ClientiService().form_defaults()["garanzia_tipo"]
                self.assertEqual(garanzia_tipo, proposto)
                cur.execute(
                    "SELECT codice, descrizione FROM config.tipi_garanzia WHERE codice_interno = %s",
                    [proposto],
                )
                codice, descrizione = cur.fetchone()
                dettaglio = ClientiService().get_cliente(esito["id"])
                self.assertEqual(
                    (dettaglio["garanzia_tipo"], dettaglio["garanzia_tipo_codice"],
                     dettaglio["garanzia_tipo_descrizione"]),
                    (proposto, codice, descrizione),
                )
                self.assertFalse(da_fatturare)
                raise Annulla
        except Annulla:
            pass

    # 2. Fornitore dal service, cioe' dalla madre: nasce VE, gli opzionali
    #    assenti non si scrivono, il codice lo genera `sistema_codici`.
    def test_fornitore_nasce_ve(self):
        from apps.anagrafiche.services.fornitori_service import FornitoriService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_contesto_operatore(cur)
                cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('Fornitore scrfor')")
                soggetto_id = str(cur.fetchone()[0])
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                esito = FornitoriService().crea_fornitore({
                    "soggetto_id": soggetto_id, "note": "Nota scrfor", "rating": None,
                })
                cur.execute(
                    """
                    SELECT sf.codice_interno, f.note, f.rating, f.codice, f.soggetto_ruolo_id
                      FROM anagrafiche.fornitori f
                      JOIN config.stati_fornitore sf ON sf.id = f.stato_fornitore_id
                     WHERE f.id = %s
                    """,
                    [esito["id"]],
                )
                stato, note, rating, codice, sr_id = cur.fetchone()
                self.assertEqual(stato, "VE")
                self.assertEqual(note, "Nota scrfor")
                self.assertIsNone(rating)
                self.assertTrue(codice)  # dal sistema_codici: la chiave e' stata omessa
                self.assertEqual(sr_id, esito["soggetto_ruolo_id"])
                raise Annulla
        except Annulla:
            pass

    # 3. Il fornitore privato (brief-db-fornitore-privato-indirizzi, R-4): gli
    #    indirizzi del ruolo sono quelli che il picker, col soggetto, segna
    #    obbligatori; nessun tipo e' scritto a mano. ⚠️ Il builder richiude la
    #    sua finestra: la saga del fornitore apre la propria, e
    #    `SET CONSTRAINTS ALL IMMEDIATE` fa giudicare i guard differiti
    #    (gli obbligatori del ruolo) prima dell'annullo.
    def test_fornitore_privato_coi_soli_obbligatori_della_natura(self):
        from apps.anagrafiche.services.fornitori_service import FornitoriService
        from apps.core.db.lookup_repository import LookupRepository

        try:
            with transaction.atomic(), connection.cursor() as cur:
                apri_contesto_operatore(cur)
                cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pf('Fornitore privato scrfor')")
                soggetto_id = str(cur.fetchone()[0])
                cur.execute(
                    "SELECT id FROM config.stati WHERE NOT catalogo_comuni_completo ORDER BY id LIMIT 1"
                )
                stato = cur.fetchone()
                if stato is None:
                    self.skipTest("Nessuno stato senza catalogo dei comuni.")
                # Il requisito lo scrive il test (il seed al fornitore non ne
                # chiede, dal 2026-12-27): due tipi, e la natura del privato
                # (`PR`, quella del builder) ne ammette uno solo.
                imposta_matrice("ruolo", "FO", "FATT", True)
                imposta_matrice("ruolo", "FO", "SEDELEG", True)
                imposta_matrice("natura", "PR", "FATT", False)
                imposta_matrice("natura", "PR", "SEDELEG", None)
                obbligatori = sorted(
                    r["codice_interno"]
                    for r in LookupRepository().list_tipi_indirizzo_proponibili_tipo_ruolo("FO", soggetto_id)
                    if r["obbligatorio"]
                )
                self.assertEqual(["FATT"], obbligatori)

                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                esito = FornitoriService().crea_fornitore({
                    "soggetto_id": soggetto_id,
                    "indirizzi": [
                        {
                            "tipo_indirizzo_codice_interno": tipo, "indirizzo_libero": "Via privato 1",
                            "stato_id": int(stato[0]), "locality": "Prova", "postal_code": "PR1",
                        }
                        for tipo in obbligatori
                    ],
                })
                cur.execute("SET CONSTRAINTS ALL IMMEDIATE")

                cur.execute(
                    """
                    SELECT ti.codice_interno
                      FROM anagrafiche.indirizzi i
                      JOIN config.tipi_indirizzi ti ON ti.id = i.tipo_indirizzo_id
                     WHERE i.soggetto_ruolo_id = %s
                     ORDER BY ti.codice_interno
                    """,
                    [esito["soggetto_ruolo_id"]],
                )
                self.assertEqual(obbligatori, [r[0] for r in cur.fetchall()])
                raise Annulla
        except Annulla:
            pass

    # 4. La PATCH del cliente: le chiavi le giudica la fn madre, non una copia
    #    nel backend (2026-12-01, T3 di brief-db-revisione-anagrafiche §33.6.1,
    #    scelta (a) di Tid). Una chiave estranea arriva al DB, che la rifiuta
    #    con `E_CAMPO_NON_AMMESSO`; la categoria spedita insieme non si scrive
    #    (una sola istruzione). I mock del service non vedono il rifiuto: qui si.
    def test_update_cliente_chiave_estranea_la_rifiuta_la_madre(self):
        from apps.anagrafiche.services.clienti_service import ClientiService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                esito, categoria_id = self._cliente_manuale(cur)
                cur.execute(
                    "SELECT id FROM anagrafiche.categorie_clienti WHERE id <> %s"
                    " ORDER BY id LIMIT 1",
                    [categoria_id],
                )
                riga = cur.fetchone()
                altra_categoria = riga[0] if riga else None
                for chiave in ("campo_ignoto", "stato_cliente_id", "iva_id"):
                    with self.subTest(chiave=chiave):
                        with self.assertRaises(DatabaseError) as ctx, transaction.atomic():
                            ClientiService().update_cliente(esito["id"], {
                                "ba_categoria_cliente_id": altra_categoria,
                                "modalita_pagamento_id": None, chiave: 1,
                            })
                        self.assertEqual(db_error_code(ctx.exception), "E_CAMPO_NON_AMMESSO")
                # Le chiavi ammesse passano: la PATCH senza l'estranea.
                # ⭐ Con un importo: il service lo legge come `Decimal` (2026-12-01,
                #    /verifica), e il viaggio jsonb → `::numeric` della madre
                #    si prova qui, non coi mock.
                # Il tipo che il cliente ha gia': un tipo vero del catalogo,
                # senza dipendere dalle righe del seed.
                ClientiService().update_cliente(
                    esito["id"], {
                        "garanzia_tipo": ClientiService().form_defaults()["garanzia_tipo"],
                        "garanzia_importo": "12.50",
                    },
                )
                cur.execute(
                    "SELECT garanzia_importo FROM anagrafiche.clienti WHERE id = %s",
                    [esito["id"]],
                )
                self.assertEqual(str(cur.fetchone()[0]), "12.50")
                # ⚠️ Con una categoria sola a catalogo la non-scrittura non si
                #    distingue: si dichiara, non si fa passare a vuoto.
                if altra_categoria is None:
                    raise unittest.SkipTest("una sola categoria cliente a catalogo")
                cur.execute(
                    "SELECT categoria_cliente_id FROM anagrafiche.billing_account WHERE id = %s",
                    [esito["billing_account_id"]],
                )
                self.assertEqual(cur.fetchone()[0], categoria_id)
                raise Annulla
        except Annulla:
            pass

    # 5. Il fornitore e' una riga per soggetto e azienda (D-R-27): il caso si
    #    costruisce con due operatori di due aziende sullo stesso soggetto.
    def test_fornitore_una_riga_per_azienda(self):
        from apps.anagrafiche.services.fornitori_service import FornitoriService

        richiedi_ruolo_soggetto_a_rls("anagrafiche.fornitori")
        svc = FornitoriService()
        try:
            with transaction.atomic(), connection.cursor() as cur:
                # I due operatori PRIMA: il builder richiude i vincoli
                # differiti, e il fornitore qui nasce senza indirizzi.
                operatore_b = apri_operatore_costruito(cur, sigla="SFB")
                apri_operatore_costruito(cur, sigla="SFA")
                cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('Fornitore scrdue')")
                soggetto_id = str(cur.fetchone()[0])
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                di_a = svc.crea_fornitore({"soggetto_id": soggetto_id})
                azienda_a = svc.get_fornitore(di_a["id"])["emittente_ragione_sociale"]
                self.assertTrue(azienda_a)

                with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                    svc.crea_fornitore({"soggetto_id": soggetto_id})
                self.assertEqual(ctx.exception.code, "E_ANAG_DUPLICATO")
                self.assertIn("azienda su cui lavori", ctx.exception.message)

                apri_contesto_su(cur, operatore_b)
                di_b = svc.crea_fornitore({"soggetto_id": soggetto_id})
                self.assertNotEqual(di_b["id"], di_a["id"])
                self.assertEqual(di_b["soggetto_ruolo_id"], di_a["soggetto_ruolo_id"])

                righe, _ = svc.list_fornitori(
                    search="scrdue", order_by="emittente_ragione_sociale", order_dir="asc",
                )
                self.assertEqual([r["id"] for r in righe], [di_b["id"]])
                azienda_b = righe[0]["emittente_ragione_sociale"]
                self.assertNotEqual(azienda_b, azienda_a)
                self.assertEqual(
                    svc.get_fornitore(di_b["id"])["emittente_ragione_sociale"], azienda_b,
                )
                with self.assertRaises(ServiceError) as ctx:
                    svc.get_fornitore(di_a["id"])
                self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")
                raise Annulla
        except Annulla:
            pass

    # 6. Il ruolo e' comune, la riga e' dell'azienda: l'etichetta si mostra a chi
    #    vede la riga, e la nascita sa lo stesso che il ruolo c'e'.
    def test_etichette_e_ruolo_di_un_altra_azienda(self):
        from apps.anagrafiche.db.soggetti_repository import SoggettiRepository
        from apps.anagrafiche.services.fornitori_service import FornitoriService
        from apps.anagrafiche.services.specializzazioni_service import (
            SPEC_RESELLER,
            SPEC_VETTORE,
            SpecializzazioniService,
        )
        from apps.core.db.lookup_repository import LookupRepository

        richiedi_ruolo_soggetto_a_rls("anagrafiche.fornitori")
        richiedi_ruolo_soggetto_a_rls("anagrafiche.resellers")
        repo = SoggettiRepository()

        def etichette(cur, operatore: int) -> set[str]:
            cur.execute("SELECT script.fn_get_emittenti_scope_sr_ids(%s)", [operatore])
            perimetro = cur.fetchone()[0]
            self.assertTrue(perimetro)
            righe, _ = repo.list_soggetti(emittente_ids=perimetro, search="scrper")
            self.assertEqual(len(righe), 1)
            in_lista = {r["codice"] for r in righe[0]["ruoli"]}
            scheda = repo.get_soggetto_ruoli(soggetto_id, perimetro)
            self.assertEqual({r["ruolo_codice_interno"] for r in scheda}, in_lista)
            return in_lista

        try:
            with transaction.atomic(), connection.cursor() as cur:
                operatore_b = apri_operatore_costruito(cur, sigla="SPB")
                operatore_a = apri_operatore_costruito(cur, sigla="SPA")
                cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('Soggetto scrper')")
                soggetto_id = str(cur.fetchone()[0])
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                self.assertFalse(LookupRepository().ruolo_gia_presente("FO", soggetto_id))
                FornitoriService().crea_fornitore({"soggetto_id": soggetto_id})
                for spec in (SPEC_RESELLER, SPEC_VETTORE):
                    SpecializzazioniService(spec).crea(
                        {"soggetto_id": soggetto_id, "descrizione": spec.nome},
                    )
                self.assertEqual(etichette(cur, operatore_a), {"FO", "RE", "VT"})

                apri_contesto_su(cur, operatore_b)
                self.assertEqual(etichette(cur, operatore_b), {"VT"})
                self.assertTrue(LookupRepository().ruolo_gia_presente("FO", soggetto_id))
                self.assertTrue(LookupRepository().ruolo_gia_presente("RE", soggetto_id))
                raise Annulla
        except Annulla:
            pass

    # 7. La proposta segue l'azienda: la valuta si costruisce diversa da quella
    #    del gestore, o il ripiego darebbe lo stesso numero.
    def test_form_defaults_valuta_dell_azienda(self):
        from apps.anagrafiche.services.fornitori_service import FornitoriService

        try:
            with transaction.atomic(), connection.cursor() as cur:
                operatore = apri_operatore_costruito(cur, sigla="SFV")
                cur.execute(
                    "UPDATE anagrafiche.emittenti_fiscali ef"
                    "   SET valuta_id = (SELECT v.id FROM config.valute v"
                    "                     WHERE v.id NOT IN"
                    "                           (SELECT g.valuta_id FROM anagrafiche.gestori g"
                    "                             WHERE g.valuta_id IS NOT NULL)"
                    "                     ORDER BY v.id LIMIT 1)"
                    " WHERE ef.soggetto_ruolo_id = ANY(script.fn_get_emittenti_scope_sr_ids(%s))"
                    " RETURNING ef.valuta_id",
                    [operatore],
                )
                (attesa,) = cur.fetchone()
                self.assertIsNotNone(attesa, "serve una valuta diversa da quella dei gestori")
                proposta = FornitoriService().form_defaults(auth_user_id=operatore)
                self.assertEqual(proposta["valuta_id"], attesa)
                raise Annulla
        except Annulla:
            pass

    # 8. I pgTAP provano `tutte_le_forniture` da proprietario: qui come
    #    l'applicazione, con due aziende che non si vedono.
    def test_altre_forniture_e_indirizzo_per_tutte(self):
        from apps.anagrafiche.services.clienti_service import ClientiService

        richiedi_ruolo_soggetto_a_rls("anagrafiche.clienti")
        svc = ClientiService()

        try:
            with transaction.atomic(), connection.cursor() as cur:
                # Una terza azienda, per prima: su un database senza aziende (la
                # CI) la prima che nasce diventa la predefinita, e se fosse B il
                # super amministratore qui sotto troverebbe la sua fornitura.
                apri_operatore_costruito(cur, sigla="ALP")
                operatore_b = apri_operatore_costruito(cur, sigla="ALB")
                operatore_a = apri_operatore_costruito(cur, sigla="ALA")
                cur.execute("SELECT script.fn_resolve_emittente_for_user(%s)", [operatore_a])
                (azienda_a,) = cur.fetchone()
                cur.execute("SELECT id FROM config.utilities WHERE NOT richiede_pdp ORDER BY id LIMIT 2")
                utilities = [r[0] for r in cur.fetchall()]
                self.assertEqual(len(utilities), 2, "servono due utility senza PDP")
                cur.execute("SELECT id FROM anagrafiche.categorie_clienti ORDER BY id LIMIT 1")
                (categoria_id,) = cur.fetchone()
                cur.execute("SELECT id FROM config.stati WHERE NOT catalogo_comuni_completo ORDER BY id LIMIT 1")
                (stato_id,) = cur.fetchone()
                cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('Cliente altre forniture')")
                soggetto_id = str(cur.fetchone()[0])
                cur.execute("SET CONSTRAINTS ALL DEFERRED")

                def crea(utility_id: int, via: str, **extra) -> dict:
                    return svc.crea_cliente({
                        "soggetto_id": soggetto_id, "utility_id": utility_id,
                        "ba_categoria_cliente_id": categoria_id,
                        "indirizzi": [{
                            "tipo_indirizzo_codice_interno": "FATT", "indirizzo_libero": via,
                            "stato_id": stato_id, "locality": "Prova", "postal_code": "AL1", **extra,
                        }],
                    })

                # L'indirizzo che la fornitura usa: il suo, poi quello del ruolo.
                def via(esito: dict) -> str:
                    cur.execute(
                        "SELECT i.indirizzo_libero FROM anagrafiche.indirizzi i"
                        "  JOIN config.tipi_indirizzi ti ON ti.id = i.tipo_indirizzo_id"
                        " WHERE i.soggetto_ruolo_id = %s AND ti.codice_interno = 'FATT'"
                        "   AND (i.istanza_utility_id = %s OR i.istanza_utility_id IS NULL)"
                        " ORDER BY i.istanza_utility_id NULLS LAST LIMIT 1",
                        [esito["soggetto_ruolo_id"], esito["istanza_utility_id"]],
                    )
                    return cur.fetchone()[0]

                def altre() -> list[int]:
                    return sorted(r["cliente_id"] for r in svc.list_altre_forniture(soggetto_id))

                # Mai cliente: niente da chiedere.
                self.assertEqual(altre(), [])
                a1 = crea(utilities[0], "Via Uno 1")
                self.assertEqual(altre(), [a1["id"]])

                # Un'altra azienda: la fornitura di A non c'e', e resta com'era.
                apri_contesto_su(cur, operatore_b)
                self.assertEqual(altre(), [])
                b1 = crea(utilities[0], "Via Bi 1")
                self.assertEqual(altre(), [b1["id"]])

                # Una chiusa non si nomina e non si cambia: decide lo stato.
                apri_contesto_su(cur, operatore_a)
                # (Periodo passato: nello stesso, la chiave del cliente si ripete.)
                cur.execute(
                    "SELECT c.cliente_id, c.istanza_utility_id, c.soggetto_ruolo_id"
                    "  FROM anagrafiche.fn_crea_cliente("
                    "       p_soggetto_id := %s::uuid, p_utility_id := %s,"
                    "       p_campi := jsonb_build_object("
                    "           'stato_cliente_id', (SELECT id FROM config.stati_cliente WHERE codice_interno = 'CH'),"
                    "           'data_attivazione', script.fn_data_operativa() - 60,"
                    "           'data_chiusura', script.fn_data_operativa() - 30),"
                    "       p_billing_account := jsonb_build_object('categoria_cliente_id', %s::bigint)) c",
                    [soggetto_id, utilities[0], categoria_id],
                )
                chiusa = dict(zip(("id", "istanza_utility_id", "soggetto_ruolo_id"), cur.fetchone(), strict=True))
                self.assertEqual(altre(), [a1["id"]])

                # Il super amministratore in «Tutti gli emittenti» vede le tre
                # forniture, ma nessuna e' dell'azienda della nascita (la
                # predefinita); scelta A, la domanda e' sulle sole di A.
                apri_super_admin_costruito(cur, etichetta="altre-forniture")
                cur.execute("SET CONSTRAINTS ALL DEFERRED")
                cur.execute("SELECT set_config('app.current_emittente_id', '', true)")
                cur.execute(
                    "SELECT count(*) FROM anagrafiche.vw_clienti_lista WHERE soggetto_id = %s::uuid",
                    [soggetto_id],
                )
                self.assertEqual(cur.fetchone()[0], 3)
                self.assertEqual(altre(), [])
                cur.execute("SELECT set_config('app.current_emittente_id', %s, true)", [str(azienda_a)])
                self.assertEqual(altre(), [a1["id"]])
                cur.execute("SELECT set_config('app.current_emittente_id', '', true)")
                apri_contesto_su(cur, operatore_a)

                # «Solo per questa», il predefinito: le altre restano. La
                # seconda utility si riusa sotto: il passo si annulla.
                with self.assertRaises(Annulla), transaction.atomic():
                    a2 = crea(utilities[1], "Via Due 2")
                    self.assertEqual((via(a1), via(a2)), ("Via Uno 1", "Via Due 2"))
                    raise Annulla

                # «Per tutte»: la nuova e quella aperta, non la chiusa.
                a2 = crea(utilities[1], "Via Tre 3", tutte_le_forniture=True)
                self.assertEqual(
                    (via(a1), via(a2), via(chiusa)), ("Via Tre 3", "Via Tre 3", "Via Uno 1"),
                )
                apri_contesto_su(cur, operatore_b)
                self.assertEqual(via(b1), "Via Bi 1")
                cur.execute("SET CONSTRAINTS ALL IMMEDIATE")
                raise Annulla
        except Annulla:
            pass
