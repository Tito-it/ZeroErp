-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: l'azienda che ha lavorato si ritira (anagrafiche.emittenti_fiscali.obsoleto_dal)
--
-- Elenco test (plan 27):
--   1) emittenti_fiscali.obsoleto_dal e' date, nullable
--   2) emittenti_fiscali_utilities non ha piu' attivo (D-U-14)
--   3) le undici FK dell'azienda puntano a emittenti_fiscali(soggetto_ruolo_id), coi nomi di prima (D-T12-0)
--   4) l'automazione ATTIVO le lega tutte, tranne vendite.event_log (eccezione «e' storia»)
--   5) il guard del ritiro e' montato sulle radici, verso emittenti_fiscali.obsoleto_dal
--      (dal 2026-12-19 anche anagrafiche.resellers: un reseller e' di un'azienda, 20261219-06;
--      dal 2026-12-27 anche anagrafiche.fornitori, 20261227-23)
--   6) la bolla lo ha con l'esenzione della sorgente
--   7) il guard a due passi e' montato su clienti, mandati e canali; la copia del conto non c'e' piu'
--   8) controprova: prima del ritiro l'ordine nasce
--   9) ritirata oggi: un billing account nuovo non si collega all'azienda
--  10) ... un cliente nuovo su un billing account che c'e' gia' non nasce (due passi)
--  11) ... un ordine nuovo non nasce, nemmeno per un cliente che c'e' gia'
--  12) ... un contratto nuovo non nasce
--  13) ... un'offerta nuova non nasce
--  14) ... un magazzino nuovo non nasce
--  15) ... una bolla senza ordine non nasce
--  16) ... la bolla dell'ordine in corso nasce (conseguenza, D-T12-2)
--  17) ... la fattura sul billing account che c'e' nasce (conseguenza, D-T12-2)
--  18) ... l'ordine che c'e' si riscrive (UPDATE della sua azienda a valore uguale)
--  19) il contratto attivo non allunga la scadenza (D-T12-2b, E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA)
--  20) ... e la accorcia (la cessazione resta possibile)
--  21) l'azienda ritirata e usata non si spegne: «si ritira» (E_ATTIVO_BLOCK_SI_RITIRA)
--  22) data futura: fino a quel giorno l'ordine nasce
--  23) tolta la data, l'azienda torna in uso: l'ordine nasce
--  24) l'azienda col gestore globale non riceve una data, nemmeno futura (D-T12-4)
--  25) l'azienda con le sole utility (senza attivo), spenta: «si ritira», perche' il padre ha il ritiro
--  26) la grammatica del guard a due passi: otto argomenti non sono un montaggio
--  27) ... e nemmeno nove con uno vuoto
--
-- Scopo:
--   collaudare il ritiro dell'azienda (brief-db-revisione-anagrafiche §27,
--   D-T12-0 … -6, D-U-14). Ogni caso si COSTRUISCE: l'azienda del test, il suo
--   operatore, i clienti, i documenti nascono qui. Si gira come l'applicazione:
--   il ritiro e' un UPDATE della data, col privilegio con cui l'app modifica
--   l'azienda.
--   ⭐ La regola: il ritiro ferma le RADICI (8-15) e lascia passare le
--   CONSEGUENZE di cio' che esiste (16-18). Il bordo della data lo dice
--   script.fn_e_obsoleto: oggi e' ritirata, una data futura no (21).
--   ⭐ 10 e' il caso dei due passi: il collegamento del BA c'e' gia', e solo il
--   guard via ponte lo vede. 9 e' il caso del collegamento nuovo.
--   ⚠️ 4 presidia la struttura e non il comportamento: BLOCK e REQUIRE delle
--   undici FK li genera l'automazione ATTIVO (ci_apply, o la corsa notturna),
--   e una prova in transazione non la esegue. Si asserisce che il motore le
--   lega (dbops.fn_attivo_fk_esclusa), non che il trigger ci sia gia'.
--   ⚠️ 23 sceglie l'azienda col gestore globale: c'e' sempre, appena esiste
--   un'azienda (bootstrap e guard al COMMIT); il test non la crea.
--   ⚠️ 25 costruisce un'azienda senza operatore e senza documenti: le sole
--   righe delle utility gestite (dbops.fn_pgtap_crea_emittente), che dal
--   2026-11-29 non hanno attivo. Il codice del BLOCK lo sceglie il padre prima
--   della figlia: con obsoleto_dal sull'azienda e' sempre «si ritira».
--   ⚠️ Prova in transazione (scripts/prova_changeset.py): i CSV di 80_data non
--   si caricano, e 4 (l'eccezione di event_log), 19 e 24 (le frasi dei codici
--   nuovi) sono rossi per costruzione. Verdi dopo l'apply.
--
-- Brief: brief-db-revisione-anagrafiche §27.6 A1
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(27);

-- ============================================================
-- Fixture: l'azienda del test e il suo operatore
-- ============================================================
CREATE TEMP TABLE _b AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $b$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _b)); END $b$;

-- Un cliente completo (BA, istanza, riga cliente) e un BA senza la riga
-- cliente: su quello si prova il cliente nuovo dopo il ritiro (10).
CREATE TEMP TABLE _cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente('emittente ritirato A', NULL, (SELECT soggetto_ruolo_id FROM _b)) c;

-- L'utility senza PDP, come dbops.fn_pgtap_crea_cliente: la madre del cliente
-- chiederebbe il PDP prima di arrivare al guard.
CREATE TEMP TABLE _ba2 AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('emittente ritirato B',
                                               (SELECT u.id FROM config.utilities u
                                                 WHERE NOT u.richiede_pdp ORDER BY u.id LIMIT 1),
                                               (SELECT soggetto_ruolo_id FROM _b)) c;

-- I documenti che esistono PRIMA del ritiro: un ordine confermato (la sua
-- bolla nasce dopo), un ordine in bozza (si riscrive dopo), un contratto attivo.
CREATE TEMP TABLE _ord AS
SELECT o.* FROM dbops.fn_pgtap_crea_ordine_con_righe('emittente ritirato ordine',
                                                     p_billing_account_id := (SELECT billing_account_id FROM _cli)) o;

CREATE TEMP TABLE _ord_bozza AS
SELECT o.* FROM dbops.fn_pgtap_crea_ordine('emittente ritirato bozza', 'DRAFT',
                                           (SELECT billing_account_id FROM _cli)) o;

CREATE TEMP TABLE _ctr AS
SELECT c.* FROM dbops.fn_pgtap_crea_contratto('emittente ritirato contratto', 'ATTIVO',
                                              (SELECT billing_account_id FROM _cli),
                                              p_valido_al := script.fn_data_operativa() + 60) c;

-- ============================================================
-- 1-7. La struttura
-- ============================================================
SELECT is(
    (SELECT format_type(a.atttypid, a.atttypmod) || CASE WHEN a.attnotnull THEN ' not null' ELSE '' END
       FROM pg_attribute a
      WHERE a.attrelid = 'anagrafiche.emittenti_fiscali'::regclass
        AND a.attname = 'obsoleto_dal' AND a.attnum > 0 AND NOT a.attisdropped),
    'date',
    '1) emittenti_fiscali.obsoleto_dal e'' date, nullable');

SELECT is(
    (SELECT count(*)::int FROM pg_attribute a
      WHERE a.attrelid = 'anagrafiche.emittenti_fiscali_utilities'::regclass
        AND a.attname = 'attivo' AND a.attnum > 0 AND NOT a.attisdropped),
    0,
    '2) emittenti_fiscali_utilities non ha piu'' attivo (D-U-14)');

-- ⛔ Per OID: regclass::text dipende dal search_path del runner.
CREATE TEMP TABLE _fk (tabella oid, nome name);
INSERT INTO _fk VALUES
    ('vendite.registri_fatturazione'::regclass,         'fk_registri_fatturazione_emitt'),
    ('vendite.fatture'::regclass,                       'fk_fatture_emittente'),
    ('vendite.fatturazione_lotti'::regclass,            'fk_fatturazione_lotti_emittente_sr'),
    ('vendite.fatture_arrotondamenti_scope'::regclass,  'fk_fatture_arrotondamenti_scope_emittente'),
    ('vendite.fatture_fondi_fattura_source'::regclass,  'fk_fondi_source_emittente'),
    ('vendite.listini'::regclass,                       'fk_listini_emittente_soggetto_ruolo'),
    ('vendite.commesse'::regclass,                      'fk_commesse_emittente'),
    ('vendite.event_log'::regclass,                     'fk_event_log_emittente'),
    ('pagamenti.vendite_contabili'::regclass,           'fk_vendite_contabili_emittente_sr'),
    ('pagamenti.sistemazioni'::regclass,                'fk_sistemazioni_emittente'),
    ('anagrafiche.categorie_clienti_listini'::regclass, 'fk_categ_cli_listini_emittente');

SELECT is(
    (SELECT count(*)::int
       FROM _fk f
       JOIN pg_constraint c ON c.conrelid = f.tabella AND c.conname = f.nome AND c.contype = 'f'
      WHERE c.confrelid = 'anagrafiche.emittenti_fiscali'::regclass
        AND c.confkey = ARRAY[(SELECT a.attnum FROM pg_attribute a
                                WHERE a.attrelid = 'anagrafiche.emittenti_fiscali'::regclass
                                  AND a.attname = 'soggetto_ruolo_id')]
        AND c.convalidated),
    11,
    '3) le undici FK dell''azienda puntano a emittenti_fiscali(soggetto_ruolo_id), coi nomi di prima, convalidate');

SELECT is(
    (SELECT array_agg(n.nspname || '.' || r.relname ORDER BY n.nspname, r.relname)
       FROM _fk f
       JOIN pg_class r     ON r.oid = f.tabella
       JOIN pg_namespace n ON n.oid = r.relnamespace
      WHERE dbops.fn_attivo_fk_esclusa(n.nspname, r.relname, 'emittente_soggetto_ruolo_id') IS NOT NULL),
    ARRAY['vendite.event_log']::text[],
    '4) l''automazione ATTIVO le lega tutte, tranne vendite.event_log (eccezione «e'' storia»)');

-- Le radici del ritiro: tabella e colonna dell'azienda, dagli argomenti del montaggio.
SELECT is(
    (SELECT array_agg(t.tgrelid::text || ':' || a.fk_col || ':' || a.ref_col ORDER BY t.tgrelid)
       FROM pg_trigger t
       CROSS JOIN LATERAL dbops.fn_trigger_attivo_argomenti(
                'trgfn_child_requires_non_obsolete_parent', dbops.fn_trigger_argomenti(t.tgargs)) a
      WHERE t.tgfoid = 'dbops.trgfn_child_requires_non_obsolete_parent'::regproc
        AND a.padre_schema = 'anagrafiche' AND a.padre_tabella = 'emittenti_fiscali'
        AND a.stato_col = 'obsoleto_dal'),
    (SELECT array_agg(m.o::text || ':' || m.fk || ':' || m.rc ORDER BY m.o)
       FROM (VALUES ('anagrafiche.emittenti_fiscali_billing_account'::regclass::oid, 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id'),
                    ('anagrafiche.emittenti_fiscali_utilities'::regclass::oid,       'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id'),
                    ('anagrafiche.categorie_clienti_listini'::regclass::oid,         'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id'),
                    ('vendite.preventivi'::regclass::oid,                            'emittente_fiscale_id',        'id'),
                    ('vendite.offerte_commerciali'::regclass::oid,                   'emittente_fiscale_id',        'id'),
                    ('vendite.contratti'::regclass::oid,                             'emittente_fiscale_id',        'id'),
                    ('vendite.ordini'::regclass::oid,                                'emittente_fiscale_id',        'id'),
                    ('vendite.listini'::regclass::oid,                               'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id'),
                    ('vendite.ddt'::regclass::oid,                                   'emittente_fiscale_id',        'id'),
                    ('magazzino.magazzini'::regclass::oid,                           'emittente_fiscale_id',        'id'),
                    -- 2026-12-20: il reseller per azienda (brief-db-reseller §7.6, 20261219-06).
                    --   Il giro 2 lo ha montato senza dirlo qui: rosso nella corsa del 2026-12-20.
                    ('anagrafiche.resellers'::regclass::oid,                         'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id'),
                    -- 2026-12-27: il fornitore per azienda (brief-db-fornitore-per-azienda §7.2, 20261227-23).
                    ('anagrafiche.fornitori'::regclass::oid,                         'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')) AS m(o, fk, rc)),
    '5) il guard del ritiro e'' montato sulle radici, verso emittenti_fiscali.obsoleto_dal');

SELECT is(
    (SELECT a.esenzione_col
       FROM pg_trigger t
       CROSS JOIN LATERAL dbops.fn_trigger_attivo_argomenti(
                'trgfn_child_requires_non_obsolete_parent', dbops.fn_trigger_argomenti(t.tgargs)) a
      WHERE t.tgfoid = 'dbops.trgfn_child_requires_non_obsolete_parent'::regproc
        AND t.tgrelid = 'vendite.ddt'::regclass
        AND a.padre_tabella = 'emittenti_fiscali'),
    'sorgente_tipo_id'::name,
    '6) la bolla lo ha con l''esenzione della sorgente');

SELECT is(
    (SELECT array_agg(t.tgrelid::text || ':' || a.fk_col || '>' || a.ponte_tabella || '>' || a.padre_tabella
                      ORDER BY t.tgrelid)
       FROM pg_trigger t
       CROSS JOIN LATERAL dbops.fn_trigger_ponte_argomenti(dbops.fn_trigger_argomenti(t.tgargs)) a
      WHERE t.tgfoid = 'dbops.trgfn_child_requires_non_obsolete_via_ponte'::regproc)
    || ARRAY[(SELECT count(*)::text FROM pg_proc p
               WHERE p.proname = 'trgfn_legame_ruolo_conto_guard_non_ritirato')],
    (SELECT array_agg(m.o::text || ':' || m.v ORDER BY m.o)
       FROM (VALUES ('anagrafiche.clienti'::regclass::oid,
                     'billing_account_id>emittenti_fiscali_billing_account>emittenti_fiscali'),
                    ('pagamenti.enti_incasso'::regclass::oid,
                     'soggetto_ruolo_conto_bancario_id>soggetti_ruoli_conti_bancari>conti_bancari'),
                    ('pagamenti.sepa_mandati'::regclass::oid,
                     'soggetto_ruolo_conto_id>soggetti_ruoli_conti_bancari>conti_bancari')) AS m(o, v))
    || ARRAY['0'],
    '7) il guard a due passi e'' montato su clienti, mandati e canali; la copia del conto non c''e'' piu''');

-- ============================================================
-- 8. La controprova, prima del ritiro
-- ============================================================
SELECT lives_ok(
    $$SELECT * FROM dbops.fn_pgtap_crea_ordine('emittente ritirato prima', 'DRAFT',
                                               (SELECT billing_account_id FROM _cli))$$,
    '8) controprova: prima del ritiro l''ordine nasce');

-- ============================================================
-- Il ritiro, oggi. Come l'applicazione.
-- ============================================================
UPDATE anagrafiche.emittenti_fiscali e
   SET obsoleto_dal = script.fn_data_operativa()
  FROM _b b
 WHERE e.id = b.emittente_fiscale_id;

-- ============================================================
-- 9-15. Le radici
-- ============================================================
SELECT throws_like(
    $$SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('emittente ritirato C', NULL, (SELECT soggetto_ruolo_id FROM _b))$$,
    '%ritirata%',
    '9) ritirata oggi: un billing account nuovo non si collega all''azienda');

SELECT throws_like(
    $$SELECT * FROM anagrafiche.fn_crea_cliente(
          p_soggetto_id        := (SELECT soggetto_id FROM _ba2),
          p_campi              := jsonb_build_object(
              'stato_cliente_id', (SELECT sc.id FROM config.stati_cliente sc WHERE sc.codice_interno = 'AT'),
              'data_attivazione', script.fn_data_operativa()),
          p_billing_account_id := (SELECT billing_account_id FROM _ba2),
          p_istanza_utility_id := (SELECT istanza_utility_id FROM _ba2))$$,
    '%ritirata%',
    '10) ... un cliente nuovo su un billing account che c''e'' gia'' non nasce (due passi)');

SELECT throws_like(
    $$SELECT * FROM dbops.fn_pgtap_crea_ordine('emittente ritirato dopo', 'DRAFT',
                                               (SELECT billing_account_id FROM _cli))$$,
    '%ritirata%',
    '11) ... un ordine nuovo non nasce, nemmeno per un cliente che c''e'' gia''');

SELECT throws_like(
    $$SELECT * FROM dbops.fn_pgtap_crea_contratto('emittente ritirato contratto 2', 'DRAFT',
                                                  (SELECT billing_account_id FROM _cli))$$,
    '%ritirata%',
    '12) ... un contratto nuovo non nasce');

SELECT throws_like(
    $$SELECT * FROM dbops.fn_pgtap_crea_offerta('emittente ritirato offerta', 'BOZZA',
                                                (SELECT billing_account_id FROM _cli))$$,
    '%ritirata%',
    '13) ... un''offerta nuova non nasce');

SELECT throws_like(
    $$SELECT dbops.fn_pgtap_crea_magazzino('PGTRIT' || (SELECT emittente_codice FROM _b))$$,
    '%ritirata%',
    '14) ... un magazzino nuovo non nasce');

SELECT throws_like(
    $$SELECT * FROM dbops.fn_pgtap_crea_ddt_senza_ordine('emittente ritirato bolla libera', 'DRAFT',
                                                         (SELECT billing_account_id FROM _cli))$$,
    '%ritirata%',
    '15) ... una bolla senza ordine non nasce');

-- ============================================================
-- 16-18. Le conseguenze
-- ============================================================
SELECT lives_ok(
    $$SELECT * FROM dbops.fn_pgtap_crea_ddt_da_ordine('emittente ritirato bolla dell''ordine', 'DRAFT',
                                                      p_ordine_id := (SELECT ordine_id FROM _ord))$$,
    '16) ... la bolla dell''ordine in corso nasce (conseguenza, D-T12-2)');

SELECT lives_ok(
    $$SELECT * FROM dbops.fn_pgtap_crea_fattura('emittente ritirato fattura', 'DRAFT',
                                                (SELECT billing_account_id FROM _cli))$$,
    '17) ... la fattura sul billing account che c''e'' nasce (conseguenza, D-T12-2)');

SELECT lives_ok(
    $$UPDATE vendite.ordini o
         SET emittente_fiscale_id = o.emittente_fiscale_id
        FROM _ord_bozza b
       WHERE o.id = b.ordine_id$$,
    '18) ... l''ordine che c''e'' si riscrive (UPDATE della sua azienda a valore uguale)');

-- Il contratto attivo e' nato con una scadenza fra sessanta giorni.
SELECT throws_like(
    $$UPDATE vendite.contratti c
         SET valido_al = c.valido_al + 365
        FROM _ctr x
       WHERE c.id = x.contratto_id$$,
    '%non si allunga%',
    '19) il contratto attivo non allunga la scadenza (D-T12-2b, E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA)');

SELECT lives_ok(
    $$UPDATE vendite.contratti c
         SET valido_al = script.fn_data_operativa() + 1
        FROM _ctr x
       WHERE c.id = x.contratto_id$$,
    '20) ... e la accorcia (la cessazione resta possibile)');

-- ============================================================
-- 21-23. Spegnere, la data futura, riaprire
-- ============================================================
SELECT throws_like(
    $$UPDATE anagrafiche.emittenti_fiscali e SET attivo = false FROM _b b WHERE e.id = b.emittente_fiscale_id$$,
    '%si ritira con una data di ritiro%',
    '21) l''azienda ritirata e usata non si spegne: «si ritira» (E_ATTIVO_BLOCK_SI_RITIRA)');

UPDATE anagrafiche.emittenti_fiscali e
   SET obsoleto_dal = script.fn_data_operativa() + 30
  FROM _b b
 WHERE e.id = b.emittente_fiscale_id;

SELECT lives_ok(
    $$SELECT * FROM dbops.fn_pgtap_crea_ordine('emittente ritirato fra trenta giorni', 'DRAFT',
                                               (SELECT billing_account_id FROM _cli))$$,
    '22) data futura: fino a quel giorno l''ordine nasce');

UPDATE anagrafiche.emittenti_fiscali e
   SET obsoleto_dal = NULL
  FROM _b b
 WHERE e.id = b.emittente_fiscale_id;

SELECT lives_ok(
    $$SELECT * FROM dbops.fn_pgtap_crea_ordine('emittente riaperto', 'DRAFT',
                                               (SELECT billing_account_id FROM _cli))$$,
    '23) tolta la data, l''azienda torna in uso: l''ordine nasce');

-- ============================================================
-- 24. Il gestore globale
-- ============================================================
SELECT throws_like(
    $$UPDATE anagrafiche.emittenti_fiscali e
         SET obsoleto_dal = script.fn_data_operativa() + 30
        FROM anagrafiche.emittenti_fiscali_billing_account l
       WHERE l.is_default AND l.emittente_soggetto_ruolo_id = e.soggetto_ruolo_id$$,
    '%gestore globale%',
    '24) l''azienda col gestore globale non riceve una data, nemmeno futura (D-T12-4)');

-- ============================================================
-- 25. D-U-14: l'azienda con le sole utility
-- ============================================================
CREATE TEMP TABLE _vuota AS SELECT * FROM dbops.fn_pgtap_crea_emittente();

SELECT throws_like(
    $$UPDATE anagrafiche.emittenti_fiscali e SET attivo = false FROM _vuota v WHERE e.id = v.emittente_fiscale_id$$,
    '%si ritira con una data di ritiro%',
    '25) l''azienda con le sole utility (senza attivo), spenta: «si ritira», perche'' il padre ha il ritiro');

-- ============================================================
-- 26-27. La grammatica del guard a due passi (dbops.fn_trigger_ponte_argomenti)
-- ============================================================
SELECT is(
    (SELECT row(a.valido, a.dettaglio, a.fk_col)::text
       FROM dbops.fn_trigger_ponte_argomenti(ARRAY['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h']) a),
    row(false, '8 argomenti, attesi 9', NULL::name)::text,
    '26) la grammatica del guard a due passi: otto argomenti non sono un montaggio');

SELECT is(
    (SELECT row(a.valido, a.dettaglio)::text
       FROM dbops.fn_trigger_ponte_argomenti(ARRAY['a', 'b', 'c', 'd', ' ', 'f', 'g', 'h', 'i']) a),
    row(false, 'un argomento e'' vuoto')::text,
    '27) ... e nemmeno nove con uno vuoto');

SELECT * FROM finish();
ROLLBACK;
