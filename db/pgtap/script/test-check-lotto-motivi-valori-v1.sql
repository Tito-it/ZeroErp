-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le check del lotto danno i loro motivi con i `valori`, da una sede sola,
--   e il verbo solleva il primo con la frase di sempre; la validita' finita ha
--   la sua sede anche quando la data di riferimento la passa il chiamante.
--   ChangeSet: 20261222-09 … -27 (giro delle check di brief-db-revisione-script,
--   §4.4: C2-8, C2-9, C2-11).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - i motivi sulle fatture del lotto stanno in
--     script.fn_check_lotto_fatture_demolibili; annullabile e riportabile li
--     danno identici, dopo il loro motivo sullo stato del lotto;
--   - ogni motivo porta `valori`, l'array del suo `dettaglio` reso testo: e'
--     cio' che la frase riceveva quando i verbi la componevano a mano;
--   - il verbo solleva il codice del primo motivo con la frase del catalogo
--     riempita, mai col segnaposto grezzo;
--   - script.fn_validita_finita(date, date) dice «la fine c'e' ed e' anteriore
--     alla data passata»; quella a un argomento e' lei alla data operativa.
--
-- ⭐ I CASI SI COSTRUISCONO: fattura e lotti dai builder, la marca
--   congela_fiscale spostata in transazione sul vocabolario. Nessuno skip.
--   ⭐ OGNI MOTIVO HA IL SUO CONTRASTO: la stessa check, prima della marca, da' [].
--
-- Elenco test (plan 15):
--   1) la sede vecchia, fn_check_lotto_fatture_pre_fiscali, non c'e' piu'
--   2) lotto EMESSA vuoto: annullabile da' solo E_LOTTO_NON_ANNULLABILE, coi valori
--   3) contrasto: lo stesso lotto e' riportabile (nessun motivo)
--   4) contrasto: lotto DRAFT con una fattura in bozza, la sede da' []
--   5) ⭐ marca spostata: la sede da' E_LOTTO_FATTURE_NON_PRE_FISCALI, valore 1
--   6) annullabile su quel lotto = la sede
--   7) riportabile su quel lotto = il suo motivo sullo stato, poi la sede
--   8) la fattura del lotto: lotto e fattura oltre il pre-fiscale, valore lo stato
--   9) una fattura d'altri: primo motivo E_FATTURA_NON_COLLEGATA_AL_LOTTO, valore l'id
--  10) ⭐ ogni motivo raccolto dai test 2-9 porta valori = [dettaglio come testo]
--  11) ⭐ il verbo solleva il codice del primo motivo con la frase riempita
--  12) fn_validita_finita(date, date): la tavola dei casi
--  13) con la data di riferimento NULL risponde NULL
--  14) fn_validita_finita(date) = il gemello alla data operativa
--  15) forma: i due job passano la data operativa come sottoquery (presidio
--      sulla FORMA, dichiarato tale: prova come e' scritto, non il piano)
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- L'annullo del lotto e' SECURITY DEFINER e chiede il livello TUTTO sull'area
--   vendite (lo stesso controllo dell'endpoint): chi agisce lo riceve qui.
DO $perm$ BEGIN
  PERFORM dbops.fn_pgtap_concedi_livello_area(current_setting('app.current_user_id')::integer, 'vendite', 'TUTTO');
END $perm$;

SELECT plan(15);

-- I motivi raccolti dai test 2-9, per il test 10.
CREATE TEMP TABLE t_motivi (fonte text, motivo jsonb);

-- ============================================================
-- 1) La sede vecchia si e' ritirata
-- ============================================================
SELECT hasnt_function('script', 'fn_check_lotto_fatture_pre_fiscali', ARRAY['bigint'],
    '1. script.fn_check_lotto_fatture_pre_fiscali e'' ritirata: il suo motivo vive nella sede nuova');

-- ============================================================
-- 2-3) Il motivo sullo stato del lotto, prima di spostare la marca
-- ============================================================
-- ⚠️ La fattura nasce in BOZZA: un lotto vuole le sue fatture nel suo stesso
--   stato a fine istruzione (vendite.fn_guard_lotto_fatture_stato_coerente), e
--   il lotto dei test 4-11 e' in bozza.
CREATE TEMP TABLE t_fattura AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('motivi con valori', 'DRAFT');

CREATE TEMP TABLE t_lotto_emesso AS
SELECT * FROM dbops.fn_pgtap_crea_lotto(
    'motivi con valori, emesso', 'DRAFT',
    (SELECT f.billing_account_id FROM t_fattura f));

SELECT dbops.fn_pgtap_porta_a_stato('vendite.fatturazione_lotti',
                                    (SELECT lotto_id FROM t_lotto_emesso), 'EMESSA');

INSERT INTO t_motivi
SELECT 'annullabile emesso', m
  FROM jsonb_array_elements(script.fn_check_lotto_annullabile((SELECT lotto_id FROM t_lotto_emesso))) m;

SELECT is(
    (SELECT jsonb_agg(jsonb_build_object('codice', motivo ->> 'codice', 'valori', motivo -> 'valori'))
       FROM t_motivi WHERE fonte = 'annullabile emesso'),
    '[{"codice": "E_LOTTO_NON_ANNULLABILE", "valori": ["EMESSA"]}]'::jsonb,
    '2. lotto EMESSA senza fatture: annullabile da'' solo il motivo sullo stato, col valore');

SELECT is(
    script.fn_check_lotto_riportabile_a_draft((SELECT lotto_id FROM t_lotto_emesso)),
    '[]'::jsonb,
    '3. contrasto: lo stesso lotto EMESSA si riporta in bozza');

-- ============================================================
-- 4-7) I motivi sulle fatture, dalla sede
-- ============================================================
CREATE TEMP TABLE t_lotto AS
SELECT * FROM dbops.fn_pgtap_crea_lotto(
    'motivi con valori', 'DRAFT',
    (SELECT f.billing_account_id FROM t_fattura f));

INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id)
SELECT l.lotto_id, f.fattura_id FROM t_lotto l, t_fattura f;

SELECT is(
    script.fn_check_lotto_fatture_demolibili((SELECT lotto_id FROM t_lotto)),
    '[]'::jsonb,
    '4. contrasto: una fattura in bozza nel lotto in bozza non da'' motivi');

-- ⭐ La marca spostata: lo stato iniziale congela. La fattura, e con lei il
--   lotto, e' ora oltre il pre-fiscale (lo stesso gesto di
--   vendite/test-stato-fiscale-dal-vocabolario-v1).
UPDATE config.stati_doc_fiscale SET congela_fiscale = true WHERE iniziale;

INSERT INTO t_motivi
SELECT 'demolibili', m
  FROM jsonb_array_elements(script.fn_check_lotto_fatture_demolibili((SELECT lotto_id FROM t_lotto))) m;

SELECT is(
    (SELECT jsonb_agg(motivo) FROM t_motivi WHERE fonte = 'demolibili'),
    jsonb_build_array(jsonb_build_object(
        'codice',     'E_LOTTO_FATTURE_NON_PRE_FISCALI',
        'reason',     'FATTURE_NON_PRE_FISCALI',
        'reason_key', 'vendite.lotti.azione_reason.fatture_non_pre_fiscali',
        'dettaglio',  1,
        'valori',     jsonb_build_array('1'))),
    '5. la sede: una fattura oltre il pre-fiscale, dettaglio e valore il conteggio');

SELECT is(
    script.fn_check_lotto_annullabile((SELECT lotto_id FROM t_lotto)),
    script.fn_check_lotto_fatture_demolibili((SELECT lotto_id FROM t_lotto)),
    '6. annullabile sul lotto in bozza: esattamente i motivi della sede');

-- Il lotto in bozza ora congela anche lui: riportabile premette il suo motivo
--   sullo stato, e dopo di lui vengono, identici, quelli della sede.
INSERT INTO t_motivi
SELECT 'riportabile', m
  FROM jsonb_array_elements(script.fn_check_lotto_riportabile_a_draft((SELECT lotto_id FROM t_lotto))) m;

SELECT is(
    jsonb_build_object(
        'primo', (SELECT jsonb_build_object('codice', r -> 0 ->> 'codice', 'valori', r -> 0 -> 'valori')),
        'resto', r - 0),
    jsonb_build_object(
        'primo', jsonb_build_object('codice', 'E_LOTTO_NON_RIPORTABILE_A_DRAFT',
                                    'valori', jsonb_build_array('DRAFT')),
        'resto', script.fn_check_lotto_fatture_demolibili((SELECT lotto_id FROM t_lotto))),
    '7. riportabile: il motivo sullo stato del lotto col valore, poi esattamente la sede')
  FROM (SELECT script.fn_check_lotto_riportabile_a_draft((SELECT lotto_id FROM t_lotto)) AS r) x;

-- ============================================================
-- 8-9) La fattura da togliere dal lotto
-- ============================================================
INSERT INTO t_motivi
SELECT 'eliminabile', m
  FROM jsonb_array_elements(script.fn_check_fattura_eliminabile_da_lotto(
           (SELECT lotto_id FROM t_lotto), (SELECT fattura_id FROM t_fattura))) m;

SELECT is(
    (SELECT jsonb_agg(jsonb_build_object('codice', motivo ->> 'codice', 'valori', motivo -> 'valori'))
       FROM t_motivi WHERE fonte = 'eliminabile'),
    '[{"codice": "E_LOTTO_NON_PRE_FISCALE", "valori": ["DRAFT"]},
      {"codice": "E_FATTURA_GIA_FISCALE", "valori": ["DRAFT"]}]'::jsonb,
    '8. la fattura del lotto: lotto e fattura oltre il pre-fiscale, ognuno col suo stato come valore');

CREATE TEMP TABLE t_fattura_altra AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('motivi con valori, altra', 'DRAFT',
    (SELECT f.billing_account_id FROM t_fattura f));

INSERT INTO t_motivi
SELECT 'non collegata', m
  FROM jsonb_array_elements(script.fn_check_fattura_eliminabile_da_lotto(
           (SELECT lotto_id FROM t_lotto), (SELECT fattura_id FROM t_fattura_altra))) m;

SELECT is(
    (SELECT jsonb_build_object('codice', motivo ->> 'codice', 'valori', motivo -> 'valori')
       FROM t_motivi WHERE fonte = 'non collegata'
      ORDER BY motivo ->> 'codice' = 'E_FATTURA_NON_COLLEGATA_AL_LOTTO' DESC LIMIT 1),
    jsonb_build_object('codice', 'E_FATTURA_NON_COLLEGATA_AL_LOTTO',
                       'valori', jsonb_build_array((SELECT fattura_id FROM t_fattura_altra)::text)),
    '9. una fattura che non e'' del lotto: il motivo con il suo id come valore');

-- ============================================================
-- 10) ⭐ L'invariante: ogni motivo porta i suoi valori
-- ============================================================
-- ⚠️ Due meta', e contano tutte e due: nessun motivo senza valori coerenti, e
--   i motivi raccolti non sono zero (un insieme vuoto sarebbe verde a vuoto).
SELECT is(
    (SELECT jsonb_build_object(
                'raccolti', count(*),
                'senza_valori', count(*) FILTER (
                    WHERE motivo -> 'valori' IS DISTINCT FROM jsonb_build_array(motivo ->> 'dettaglio')))
       FROM t_motivi),
    jsonb_build_object('raccolti', (SELECT count(*) FROM t_motivi), 'senza_valori', 0),
    '10. ogni motivo raccolto porta valori = [dettaglio come testo]');

-- ============================================================
-- 11) ⭐ Il verbo solleva il primo motivo con la frase riempita
-- ============================================================
-- Si confronta con la frase del CATALOGO riempita col valore atteso, non con
--   un testo scritto qui: un messaggio si riscrive, il contratto «la frase
--   riceve il valore» no.
CREATE FUNCTION pg_temp.pgtap_errore_annullo(p_lotto_id bigint)
RETURNS jsonb LANGUAGE plpgsql AS $f$
DECLARE
    v_msg  text;
    v_cod  text;
BEGIN
    PERFORM * FROM vendite.fn_annulla_lotto_da_draft(p_lotto_id);
    RETURN jsonb_build_object('esito', 'passato');
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT, v_cod = CONSTRAINT_NAME;
    RETURN jsonb_build_object('codice', v_cod, 'messaggio', v_msg);
END
$f$;

CREATE TEMP TABLE t_errore AS
SELECT pg_temp.pgtap_errore_annullo((SELECT lotto_id FROM t_lotto)) AS e;

SELECT is(
    (SELECT jsonb_build_object(
                'codice',         e ->> 'codice',
                'frase_riempita', position(format(m.messaggio, '1') IN e ->> 'messaggio') > 0,
                'segnaposto',     position('%s' IN e ->> 'messaggio') > 0)
       FROM t_errore, config.messaggi_errore m
      WHERE m.codice = 'E_LOTTO_FATTURE_NON_PRE_FISCALI' AND m.lingua = 'it'),
    jsonb_build_object('codice', 'E_LOTTO_FATTURE_NON_PRE_FISCALI',
                       'frase_riempita', true, 'segnaposto', false),
    '11. l''annullo solleva il primo motivo con la frase del catalogo riempita dal valore');

-- ============================================================
-- 12-14) La validita' finita
-- ============================================================
SELECT is(
    ARRAY[script.fn_validita_finita(NULL::date,          DATE '2026-01-10'),
          script.fn_validita_finita(DATE '2026-01-10',   DATE '2026-01-10'),
          script.fn_validita_finita(DATE '2026-01-09',   DATE '2026-01-10'),
          script.fn_validita_finita(DATE '2026-01-11',   DATE '2026-01-10')],
    ARRAY[false, false, true, false],
    '12. il gemello: aperta no, finisce quel giorno no, finita il giorno prima si'', finisce dopo no');

SELECT is(
    script.fn_validita_finita(DATE '2026-01-09', NULL::date),
    NULL::boolean,
    '13. il gemello senza data di riferimento risponde NULL');

SELECT is(
    ARRAY[script.fn_validita_finita(script.fn_data_operativa() - 1),
          script.fn_validita_finita(script.fn_data_operativa()),
          script.fn_validita_finita(NULL::date)],
    ARRAY[script.fn_validita_finita(script.fn_data_operativa() - 1, script.fn_data_operativa()),
          script.fn_validita_finita(script.fn_data_operativa(),     script.fn_data_operativa()),
          script.fn_validita_finita(NULL::date,                     script.fn_data_operativa())],
    '14. a un argomento e'' il gemello alla data operativa');

-- ============================================================
-- 15) La forma dei due job — presidio sulla FORMA, dichiarato tale
-- ============================================================
-- ⚠️ Prova come sono scritti, non il piano: la data operativa passata come
--   sottoquery non correlata e' cio' che la tiene un InitPlan, calcolato una
--   volta per istruzione (linee-guida-sql §13.2). Il comportamento lo provano
--   i pgTAP delle scadenze.
SELECT is(
    (SELECT count(*)::int
       FROM pg_proc p
      WHERE p.oid IN ('vendite.fn_chiudi_preventivi_scaduti()'::regprocedure,
                      'vendite.fn_cessa_contratti_scaduti()'::regprocedure)
        AND regexp_replace(p.prosrc, '--[^\n]*', '', 'g')
            ~ 'script\.fn_validita_finita\(\s*\w+\.\w+\s*,\s*\(\s*SELECT\s+script\.fn_data_operativa\(\)\s*\)\s*\)'),
    2,
    '15. forma: i due job chiamano il gemello con la data operativa in sottoquery');

SELECT * FROM finish();
ROLLBACK;
