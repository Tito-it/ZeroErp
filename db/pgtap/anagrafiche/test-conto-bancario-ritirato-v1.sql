-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il conto bancario chiuso si ritira (anagrafiche.conti_bancari.obsoleto_dal)
--
-- Elenco test (plan 17):
--   1) conti_bancari.obsoleto_dal e' date, nullable
--   2) il guard generico e' montato sui due legami, verso conti_bancari.obsoleto_dal
--   3) il guard a due passi e' montato su mandati e canali d'incasso, con la colonna del legame
--   4) prima del ritiro il predefinito del ruolo e' il conto che si ritirera' (controprova)
--   5) un legame del soggetto nuovo su un conto ritirato oggi -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
--   6) un legame del ruolo nuovo su un conto ritirato oggi -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
--   7) un ritiro programmato (data futura) lascia nascere il legame
--   8) il legame che esiste si modifica anche dopo il ritiro (D-RC-3)
--   9) un mandato nuovo su un legame esistente del conto ritirato -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
--  10) il mandato che esiste avanza anche dopo il ritiro
--  11) un canale d'incasso nuovo su un legame esistente del conto ritirato -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
--  12) il canale che esiste si modifica anche dopo il ritiro
--  13) un canale che esiste non si sposta su un legame del conto ritirato
--  14) la vista non propone il conto ritirato, nemmeno dal legame predefinito in corso
--  15) il predefinito ritirato non e' la risposta: vince l'altro conto del ruolo
--  16) il conto ritirato e nominato non si spegne: «si ritira» (E_ATTIVO_BLOCK_SI_RITIRA)
--  17) tolta la data, il conto torna in uso: il legame nuovo nasce
--
-- Scopo:
--   collaudare il ritiro del conto (brief-db-ritiro-conto-bancario, D-RC-1 …
--   D-RC-4). Ogni caso si COSTRUISCE: filiale, conti, legami, mandato e canale
--   nascono nel test. Si gira come l'applicazione: il ritiro e' un UPDATE della
--   data, col privilegio con cui l'app modifica il conto (D-RC-4).
--   ⭐ Il ritiro e' a data operativa compresa: obsoleto_dal = oggi e' ritirato
--   (5, 6, 9, 11); una data futura no (7). Il bordo lo dice script.fn_e_obsoleto.
--   ⭐ I test 8, 10 e 12 presidiano che il guard scatti alla nascita e al cambio
--   del legame o del conto, e non di piu': la storia non si blocca.
--   ⭐ Il 15 presidia la scelta: senza il filtro nella vista il legame
--   predefinito del conto ritirato vincerebbe la cascata.
--   ⚠️ Il canale d'incasso sta sotto RLS: il suo legame e' sul ruolo
--   dell'emittente dell'operatore, come in pagamenti/test-enti-incasso-conto-incasso.
--
-- Brief: brief-db-ritiro-conto-bancario §4
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(17);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('conto ritirato A') c;

CREATE TEMP TABLE _fil AS
SELECT f.* FROM dbops.fn_pgtap_crea_filiale_bancaria('conto ritirato') f;

-- I riferimenti, letti in un'istruzione separata da quelle dei builder.
CREATE TEMP TABLE _r AS
SELECT (SELECT bank_branch_id     FROM _fil) AS fil,
       (SELECT soggetto_ruolo_id  FROM _cli) AS sr_a,
       (SELECT soggetto_id        FROM _cli) AS sogg_a,
       (SELECT billing_account_id FROM _cli) AS ba_a,
       -- il ruolo dell'emittente dell'operatore: il canale d'incasso sta sotto RLS
       (SELECT ef.soggetto_ruolo_id
          FROM config.user_emittenti_fiscali uef
          JOIN anagrafiche.emittenti_fiscali ef ON ef.id = uef.emittente_fiscale_id
         WHERE script.fn_has_identita_attiva(uef.auth_user_id, 'OPERATORE'::config.ruolo_applicativo)
           AND NOT script.fn_is_super_admin(uef.auth_user_id)
         ORDER BY uef.auth_user_id
         LIMIT 1) AS sr_ef;

-- Cinque conti: quello che si ritira, l'alternativa, il ritiro programmato,
-- quello d'incasso che si ritira, quello d'incasso che resta.
CREATE TEMP TABLE _iban AS
SELECT v.ruolo, dbops.fn_pgtap_iban(r.fil, v.etichetta) AS iban
  FROM _r r
  CROSS JOIN (VALUES ('chiuso', 'RITIRO CHIUSO'), ('altro', 'RITIRO ALTRO'), ('prog', 'RITIRO PROG'),
                     ('inc', 'RITIRO INC'), ('inc_ok', 'RITIRO INC OK')) AS v(ruolo, etichetta);

INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id)
SELECT i.iban, r.fil FROM _iban i, _r r;

-- Il conto si ritrova per l'IBAN salvato (normalizzato dal trigger a01).
CREATE TEMP TABLE _c AS
SELECT max(c.id) FILTER (WHERE i.ruolo = 'chiuso') AS chiuso,
       max(c.id) FILTER (WHERE i.ruolo = 'altro')  AS altro,
       max(c.id) FILTER (WHERE i.ruolo = 'prog')   AS prog,
       max(c.id) FILTER (WHERE i.ruolo = 'inc')    AS inc,
       max(c.id) FILTER (WHERE i.ruolo = 'inc_ok') AS inc_ok
  FROM _iban i
  JOIN anagrafiche.conti_bancari c ON c.iban = script.fn_normalizza_codice_bancario(i.iban);

-- I legami che esistono PRIMA del ritiro: il predefinito sul conto che si
-- ritira, l'alternativa non predefinita, i due d'incasso dell'emittente.
CREATE TEMP TABLE _l AS
WITH ins AS (
    INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
        (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, bloccato)
    SELECT v.sr, v.conto, v.uso, v.pred, false
      FROM (SELECT r.sr_a AS sr, c.chiuso AS conto, 'PAGAMENTO'::varchar AS uso, true  AS pred FROM _r r, _c c
            UNION ALL
            SELECT r.sr_a,        c.altro,           'PAGAMENTO',                  false        FROM _r r, _c c
            UNION ALL
            SELECT r.sr_ef,       c.inc,             'INCASSO',                    false        FROM _r r, _c c
            UNION ALL
            SELECT r.sr_ef,       c.inc_ok,          'INCASSO',                    false        FROM _r r, _c c) v
    RETURNING id, conto_bancario_id
)
SELECT (SELECT i.id FROM ins i, _c c WHERE i.conto_bancario_id = c.chiuso) AS pag_chiuso,
       (SELECT i.id FROM ins i, _c c WHERE i.conto_bancario_id = c.altro)  AS pag_altro,
       (SELECT i.id FROM ins i, _c c WHERE i.conto_bancario_id = c.inc)    AS inc,
       (SELECT i.id FROM ins i, _c c WHERE i.conto_bancario_id = c.inc_ok) AS inc_ok;

-- Il mandato e i due canali che esistono prima del ritiro.
-- Il mandato lo scrive la fixture: l'app legge soltanto sepa_mandati.
SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.sepa_mandati',
           jsonb_build_object('soggetto_ruolo_conto_id', l.pag_chiuso, 'billing_account_id', r.ba_a,
                              'umr', 'PGTAP-RITIRO-UMR-1', 'schema', 'CORE', 'stato', 'IN_VALIDAZIONE'))
  FROM _l l, _r r;

-- Anche i canali li scrive la fixture: l'app legge soltanto enti_incasso.
CREATE FUNCTION pg_temp.canale(p_codice text, p_legame bigint) RETURNS jsonb LANGUAGE sql AS $fx$
    SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.enti_incasso',
               jsonb_build_object('codice', p_codice, 'descrizione', 'canale pgTAP del conto ritirato',
                                  'tipo', 'ALTRO', 'attivo', true,
                                  'centro_riscossione_id', (SELECT c.id FROM pagamenti.centri_riscossione c
                                                             WHERE c.codice_interno = 'BANCA'),
                                  'soggetto_ruolo_conto_bancario_id', p_legame))
$fx$;
SELECT pg_temp.canale('PGTAP_RITIRO_CANALE_1', l.inc) FROM _l l;
SELECT pg_temp.canale('PGTAP_RITIRO_CANALE_2', l.inc_ok) FROM _l l;

-- ============================================================
-- 1-3. La struttura
-- ============================================================
SELECT is(
    (SELECT format_type(a.atttypid, a.atttypmod) || CASE WHEN a.attnotnull THEN ' not null' ELSE '' END
       FROM pg_attribute a
      WHERE a.attrelid = 'anagrafiche.conti_bancari'::regclass
        AND a.attname = 'obsoleto_dal' AND a.attnum > 0 AND NOT a.attisdropped),
    'date',
    '1) conti_bancari.obsoleto_dal e'' date, nullable');

-- Per funzione e argomenti, non per nome (linee guida trigger, «63 caratteri»).
-- ⛔ Le tabelle si confrontano per OID: regclass::text dipende dal search_path
--    (nel runner anagrafiche e' nel path ed esce senza schema).
SELECT is(
    (SELECT array_agg(t.tgrelid ORDER BY t.tgrelid)
       FROM pg_trigger t
      WHERE t.tgfoid = 'dbops.trgfn_child_requires_non_obsolete_parent'::regproc
        AND t.tgrelid IN ('anagrafiche.soggetti_conti_bancari'::regclass,
                          'anagrafiche.soggetti_ruoli_conti_bancari'::regclass)
        AND (SELECT array_agg(a ORDER BY o)
               FROM unnest(string_to_array(regexp_replace(encode(t.tgargs, 'escape'), '\\000$', ''), '\000'))
                    WITH ORDINALITY AS x(a, o))
            = ARRAY['anagrafiche', 'conti_bancari', 'obsoleto_dal', 'conto_bancario_id', 'id']),
    (SELECT array_agg(o ORDER BY o)
       FROM unnest(ARRAY['anagrafiche.soggetti_conti_bancari'::regclass::oid,
                         'anagrafiche.soggetti_ruoli_conti_bancari'::regclass::oid]) AS u(o)),
    '2) il guard generico e'' montato sui due legami, verso conti_bancari.obsoleto_dal');

-- Dal 2026-11-29 il guard a due passi e' il BB dbops.trgfn_child_requires_non_obsolete_via_ponte
-- (brief-db-revisione-anagrafiche §27.6 D2): il ponte e' il legame del ruolo, il padre il conto.
SELECT is(
    (SELECT array_agg(t.tgrelid::text || ':' || a.fk_col ORDER BY t.tgrelid)
       FROM pg_trigger t
       CROSS JOIN LATERAL dbops.fn_trigger_ponte_argomenti(dbops.fn_trigger_argomenti(t.tgargs)) a
      WHERE t.tgfoid = 'dbops.trgfn_child_requires_non_obsolete_via_ponte'::regproc
        AND a.ponte_schema = 'anagrafiche' AND a.ponte_tabella = 'soggetti_ruoli_conti_bancari'
        AND a.padre_tabella = 'conti_bancari' AND a.stato_col = 'obsoleto_dal'),
    (SELECT array_agg(m.o::text || ':' || m.col ORDER BY m.o)
       FROM (VALUES ('pagamenti.enti_incasso'::regclass::oid, 'soggetto_ruolo_conto_bancario_id'),
                    ('pagamenti.sepa_mandati'::regclass::oid, 'soggetto_ruolo_conto_id')) AS m(o, col)),
    '3) il guard a due passi e'' montato su mandati e canali d''incasso, con la colonna del legame');

-- ============================================================
-- 4. La controprova, prima del ritiro
-- ============================================================
SELECT is(
    (SELECT (f).conto_bancario_id
       FROM (SELECT script.fn_get_conto_bancario_predefinito(r.sr_a, 'PAGAMENTO') AS f FROM _r r) x),
    (SELECT chiuso FROM _c),
    '4) prima del ritiro il predefinito del ruolo e'' il conto che si ritirera'' (controprova)');

-- ============================================================
-- Il ritiro: due conti oggi, uno fra trenta giorni. Come l'applicazione.
-- ============================================================
UPDATE anagrafiche.conti_bancari c
   SET obsoleto_dal = script.fn_data_operativa()
  FROM _c x
 WHERE c.id IN (x.chiuso, x.inc);

UPDATE anagrafiche.conti_bancari c
   SET obsoleto_dal = script.fn_data_operativa() + 30
  FROM _c x
 WHERE c.id = x.prog;

-- ============================================================
-- 5-8. I legami
-- ============================================================
SELECT throws_like(
    $$INSERT INTO anagrafiche.soggetti_conti_bancari
          (soggetto_id, conto_bancario_id, uso, predefinito, bloccato)
      SELECT r.sogg_a, c.chiuso, 'RIMBORSO', false, false FROM _r r, _c c$$,
    '%ritirata%',
    '5) un legame del soggetto nuovo su un conto ritirato oggi -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA');

SELECT throws_like(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
          (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, bloccato)
      SELECT r.sr_a, c.chiuso, 'RIMBORSO', false, false FROM _r r, _c c$$,
    '%ritirata%',
    '6) un legame del ruolo nuovo su un conto ritirato oggi -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA');

SELECT lives_ok(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
          (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, bloccato)
      SELECT r.sr_a, c.prog, 'RIMBORSO', false, false FROM _r r, _c c$$,
    '7) un ritiro programmato (data futura) lascia nascere il legame');

SELECT lives_ok(
    $$UPDATE anagrafiche.soggetti_ruoli_conti_bancari s
         SET valido_al = script.fn_data_operativa() + 10
        FROM _l l
       WHERE s.id = l.pag_chiuso$$,
    '8) il legame che esiste si modifica anche dopo il ritiro (D-RC-3)');

-- ============================================================
-- 9-13. Mandati e canali: il passo in piu', legame -> conto
-- ============================================================
SELECT throws_like(
    $$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.sepa_mandati',
                 jsonb_build_object('soggetto_ruolo_conto_id', l.pag_chiuso, 'billing_account_id', r.ba_a,
                                    'umr', 'PGTAP-RITIRO-UMR-2', 'schema', 'CORE', 'stato', 'IN_VALIDAZIONE'))
        FROM _l l, _r r$$,
    '%ritirata%',
    '9) un mandato nuovo su un legame esistente del conto ritirato -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA');

SELECT lives_ok(
    $$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.sepa_mandati',
                 jsonb_build_object('stato', 'ATTIVO', 'data_attivazione', script.fn_data_operativa()),
                 '{"umr": "PGTAP-RITIRO-UMR-1"}'::jsonb)$$,
    '10) il mandato che esiste avanza anche dopo il ritiro');

SELECT throws_like(
    $$SELECT pg_temp.canale('PGTAP_RITIRO_CANALE_3', l.inc) FROM _l l$$,
    '%ritirata%',
    '11) un canale d''incasso nuovo su un legame esistente del conto ritirato -> E_CATALOGO_OBSOLETO_NUOVA_ISTANZA');

SELECT lives_ok(
    $$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.enti_incasso',
                 '{"descrizione": "Canale sul conto ritirato, ancora in uso"}'::jsonb,
                 '{"codice": "PGTAP_RITIRO_CANALE_1"}'::jsonb)$$,
    '12) il canale che esiste si modifica anche dopo il ritiro');

SELECT throws_like(
    $$SELECT dbops.fn_pgtap_scrivi_pagamenti('pagamenti.enti_incasso',
                 jsonb_build_object('soggetto_ruolo_conto_bancario_id', l.inc),
                 '{"codice": "PGTAP_RITIRO_CANALE_2"}'::jsonb)
        FROM _l l$$,
    '%ritirata%',
    '13) un canale che esiste non si sposta su un legame del conto ritirato');

-- ============================================================
-- 14-15. La scelta del conto
-- ============================================================
SELECT is(
    (SELECT count(*)::int
       FROM anagrafiche.vw_conti_bancari_per_ruolo v, _r r, _c c
      WHERE v.soggetto_ruolo_id = r.sr_a AND v.conto_bancario_id = c.chiuso),
    0,
    '14) la vista non propone il conto ritirato, nemmeno dal legame predefinito in corso');

SELECT is(
    (SELECT (f).conto_bancario_id
       FROM (SELECT script.fn_get_conto_bancario_predefinito(r.sr_a, 'PAGAMENTO') AS f FROM _r r) x),
    (SELECT altro FROM _c),
    '15) il predefinito ritirato non e'' la risposta: vince l''altro conto del ruolo');

-- ============================================================
-- 16-17. Spegnere e riaprire
-- ============================================================
SELECT throws_like(
    $$UPDATE anagrafiche.conti_bancari c SET attivo = false FROM _c x WHERE c.id = x.chiuso$$,
    '%si ritira con una data di ritiro%',
    '16) il conto ritirato e nominato non si spegne: «si ritira» (E_ATTIVO_BLOCK_SI_RITIRA)');

UPDATE anagrafiche.conti_bancari c SET obsoleto_dal = NULL FROM _c x WHERE c.id = x.chiuso;

SELECT lives_ok(
    $$INSERT INTO anagrafiche.soggetti_conti_bancari
          (soggetto_id, conto_bancario_id, uso, predefinito, bloccato)
      SELECT r.sogg_a, c.chiuso, 'RIMBORSO', false, false FROM _r r, _c c$$,
    '17) tolta la data, il conto torna in uso: il legame nuovo nasce');

SELECT * FROM finish();
ROLLBACK;
