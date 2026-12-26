-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- La chiave d'idempotenza del push verso la commessa ha UN costruttore:
--   script.fn_segment_key scrive tutti i pezzi della grammatica
--   <sorgente>:<uid>[:R:<riga>][:A:<articolo>][:D:<AAAA-MM-DD>], e le tre
--   lettrici (fn_segment_key_sorgente, _uid, _riga) rileggono cio' che scrive.
--   Brief: brief-db-revisione-script §4.4 (EH-2; D-SU-3, D-SU-4).
--   ChangeSet: 20261223-06 (il parametro p_articolo), -07 (chi lo passa).
--
-- La chiave della quota fissa di un contratto, sul caso costruito, la
--   asseriscono vendite/test-push-contratto-canoni-v1 e
--   vendite/test-listino-kit-e-periodicita-v1 (…:A:<articolo>:D:<giorno>).
--
-- Elenco test (plan 12):
--   1) una firma sola, a cinque parametri, e nessun costruttore di passaggio
--   2) sorgente e uid
--   3) con la riga
--   4) con il giorno: AAAA-MM-DD
--   5) con l'articolo: sta prima del giorno, anche se in firma viene dopo
--   6) tutti i pezzi, nell'ordine della grammatica
--   7) i parametri per nome
--   8) le lettrici sulla chiave intera: sorgente, uid, riga
--   9) le lettrici sulla chiave della quota fissa: la riga non c'e'
--  10) il prefisso senza giorno e' il prefisso della chiave col giorno (chi
--        cerca i pezzi gia' addebitati di una quota li trova per prefisso)
--  11) ⭐ nessun'altra funzione scrive un pezzo della chiave a mano
--        (':R:' ||, ':A:' ||, ':D:' ||): presidio sulla FORMA del corpo
--  12) ⭐ nessuna vista lo fa
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(12);

CREATE TEMP TABLE _k ON COMMIT DROP AS
SELECT '0b9f3c1e-7a52-4d0e-9c11-2f4a6b8d0e13'::uuid AS uid,
       '5d2e8a40-1c3b-4f6a-8e97-a1b2c3d4e5f6'::uuid AS art;

-- 1
SELECT is(
    (SELECT array_agg(p.pronargs::int ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.pronamespace = 'script'::regnamespace
        AND (p.proname = 'fn_segment_key' OR p.proname LIKE 'fn_segment_key_ritirat%')),
    ARRAY[5],
    'script.fn_segment_key ha una firma sola, a cinque parametri');

-- 2
SELECT is(script.fn_segment_key('ORDINE_VENDITA', k.uid::text)::text,
          'ORDINE_VENDITA:' || k.uid, 'sorgente e uid')
  FROM _k k;

-- 3
SELECT is(script.fn_segment_key('DDT_VENDITA', k.uid::text, 42)::text,
          'DDT_VENDITA:' || k.uid || ':R:42', 'con la riga')
  FROM _k k;

-- 4
SELECT is(script.fn_segment_key('CONTRATTO', k.uid::text, 42, DATE '2026-03-05')::text,
          'CONTRATTO:' || k.uid || ':R:42:D:2026-03-05', 'con la riga e il giorno')
  FROM _k k;

-- 5
SELECT is(script.fn_segment_key('CONTRATTO', k.uid::text, NULL, DATE '2026-03-05', k.art)::text,
          'CONTRATTO:' || k.uid || ':A:' || k.art || ':D:2026-03-05',
          'la quota fissa: l''articolo sta prima del giorno')
  FROM _k k;

-- 6
SELECT is(script.fn_segment_key('CONTRATTO', k.uid::text, 42, DATE '2026-03-05', k.art)::text,
          'CONTRATTO:' || k.uid || ':R:42:A:' || k.art || ':D:2026-03-05',
          'tutti i pezzi, nell''ordine della grammatica')
  FROM _k k;

-- 7
SELECT is(script.fn_segment_key(p_sorgente := 'CONTRATTO', p_uid := k.uid::text, p_articolo := k.art)::text,
          'CONTRATTO:' || k.uid || ':A:' || k.art,
          'i parametri per nome: solo l''articolo')
  FROM _k k;

-- 8
SELECT is(
    ARRAY[script.fn_segment_key_sorgente(c.chiave)::text,
          script.fn_segment_key_uid(c.chiave)::text,
          script.fn_segment_key_riga(c.chiave)::text],
    ARRAY['CONTRATTO', k.uid::text, '42'],
    'le lettrici rileggono sorgente, uid e riga dalla chiave intera')
  FROM _k k
 CROSS JOIN LATERAL (SELECT script.fn_segment_key('CONTRATTO', k.uid::text, 42, DATE '2026-03-05', k.art)) c(chiave);

-- 9
SELECT is(
    ARRAY[script.fn_segment_key_sorgente(c.chiave)::text,
          script.fn_segment_key_uid(c.chiave)::text,
          coalesce(script.fn_segment_key_riga(c.chiave)::text, '(nessuna)')],
    ARRAY['CONTRATTO', k.uid::text, '(nessuna)'],
    'le lettrici sulla chiave della quota fissa: l''uid si legge, la riga non c''e''')
  FROM _k k
 CROSS JOIN LATERAL (SELECT script.fn_segment_key('CONTRATTO', k.uid::text, NULL, DATE '2026-03-05', k.art)) c(chiave);

-- 10
SELECT ok(
    starts_with(script.fn_segment_key('CONTRATTO', k.uid::text, NULL, DATE '2026-03-05', k.art)::text,
                script.fn_segment_key('CONTRATTO', k.uid::text, NULL, NULL, k.art)::text || ':D:'),
    'la chiave senza giorno e'' il prefisso di quella col giorno')
  FROM _k k;

-- 11
SELECT is(
    (SELECT coalesce(string_agg(format('%I.%I', n.nspname, p.proname), ', ' ORDER BY n.nspname, p.proname), '')
       FROM pg_proc p
       JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
        AND p.oid <> 'script.fn_segment_key'::regproc
        AND coalesce(p.prosrc, '') || coalesce(pg_get_function_sqlbody(p.oid), '')
            ~ $re$':[RAD]:'(::text)?\s*\|\|$re$),
    '',
    'nessun''altra funzione scrive a mano un pezzo della chiave');

-- 12
SELECT is(
    (SELECT coalesce(string_agg(format('%I.%I', n.nspname, c.relname), ', ' ORDER BY n.nspname, c.relname), '')
       FROM pg_class c
       JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE c.relkind IN ('v', 'm')
        AND n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
        AND pg_get_viewdef(c.oid) ~ $re$':[RAD]:'(::text)?\s*\|\|$re$),
    '',
    'nessuna vista scrive a mano un pezzo della chiave');

SELECT * FROM finish();
ROLLBACK;
