-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il freno sulla bolla per chi compra dal negozio. L'ordine passa sempre;
--   la bolla si ferma se il cliente e' sospeso e la vendita non e' confermata, e
--   se il soggetto e' da verificare. Vale per ogni bolla, con l'ordine o senza.
-- Oggetti: script.fn_check_ddt_emittibile (i due motivi),
--   anagrafiche.fn_cliente_sospeso_del_billing_account, vendite.fn_ddt_vendita_confermata,
--   vendite.fn_ordine_conferma_vendita, vendite.fn_ddt_conferma_vendita, le loro
--   due funzioni di controllo, vendite.vw_ordini_vendita_azioni,
--   vendite.vw_ddt_vendita_azioni.
-- ChangeSet: 20_code/vendite/20261229-30, 20261230-05; 20_code/shop/20261229-35.
-- Brief: brief-negozio-area-clienti §3.8, caso 10; §3.4; il contratto e' al §4.5.
--
-- Gira come l'applicazione (runner di default). Il negozio lo costruisce
-- dbops.fn_pgtap_crea_mondo_negozio. Le bolle sono due, in bozza, sul conto del
-- cliente: una nata da un ordine confermato dell'operatore, una senza ordine.
-- Nascono col cliente attivo: la sospensione arriva dopo (chi viene sospeso
-- dopo l'ordine si ferma lo stesso).
-- ⭐ Dei motivi della bolla si guardano i due del negozio: gli altri (magazzino,
--   righe, date) non sono di questo test.
--
-- Elenco test (plan 19):
--   Il cliente attivo
--    1) nessuna delle due bolle ha i due motivi
--   Il cliente sospeso (Q-10-bis)
--    2) sospeso dopo l'ordine: le due bolle hanno E_DDT_VENDITA_DA_CONFERMARE
--    3) e l'emissione si ferma con quel codice, per tutte e due
--    4) la vista delle azioni dice che il cliente e' sospeso, e che la
--       conferma si puo' fare
--    5) confermare la vendita senza l'azione emetti_ordine: E_PERMESSO_NEGATO,
--       sull'ordine e sulla bolla
--    6) un ordine e una bolla che non ci sono: E_ORD_NOT_FOUND, E_DDT_NOT_FOUND
--    7) la bolla nata da un ordine non si conferma da se':
--       E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE, e la vista lo dice prima
--    8) l'operatore conferma la vendita sull'ordine: chi e quando
--    9) la bolla di quell'ordine non ha piu' il motivo; quella senza ordine si'
--   10) confermare due volte: E_ORDINE_VENDITA_GIA_CONFERMATA, e la vista lo dice
--   11) l'operatore conferma la vendita sulla bolla senza ordine: chi e quando
--   12) nessuna delle due bolle ha piu' il motivo
--   13) confermare due volte la bolla: E_ORDINE_VENDITA_GIA_CONFERMATA
--   Il soggetto da verificare (D-N6)
--   14) le due bolle hanno E_DDT_SOGGETTO_DA_VERIFICARE
--   15) e l'emissione si ferma con quel codice, per tutte e due
--   16) la conferma della vendita non lo toglie
--   L'ordine passa
--   17) il cliente sospeso, di un soggetto da verificare, conferma il carrello
--   18) e l'ordine nato dal negozio non ha la vendita confermata
--   19) la sua azione di conferma e' libera
--   Dove la conferma non sblocca niente
--   20) l'ordine annullato: E_ORDINE_VENDITA_ORDINE_ANNULLATO, e la vista lo dice prima
--   21) la bolla emessa prima della sospensione: E_DDT_VENDITA_NON_IN_BOZZA, e la vista lo dice
--   22) la bolla annullata: lo stesso
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE t_senza_permessi AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona => true);
CREATE TEMP TABLE t_mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_negozio('negozio freno');
GRANT SELECT ON t_mondo, t_senza_permessi TO PUBLIC;

CREATE OR REPLACE FUNCTION pg_temp.operatore() RETURNS void LANGUAGE plpgsql AS $$
BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT operatore_auth_user_id FROM t_mondo)); END $$;

CREATE OR REPLACE FUNCTION pg_temp.cliente() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', false);
    PERFORM set_config('app.current_user_id', (SELECT cliente_auth_user_id::text FROM t_mondo), false);
    PERFORM set_config('app.current_identita_id', (SELECT cliente_identita_id::text FROM t_mondo), false);
END $$;

-- Il codice di dominio di un'istruzione, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.codice(p_sql text) RETURNS text
LANGUAGE sql AS $$ SELECT coalesce(dbops.fn_pgtap_codice_errore(p_sql), 'ok') $$;

SELECT pg_temp.operatore();

-- Un articolo non gestito a magazzino: la bolla non dipende dalle giacenze.
CREATE TEMP TABLE t_articolo AS
SELECT dbops.fn_pgtap_crea_articolo(('PGTAP_NEG_NG_' || m.cliente_id)::varchar, false) AS articolo_id FROM t_mondo m;

CREATE TEMP TABLE t_ordine AS
SELECT o.* FROM t_mondo m, t_articolo a,
       dbops.fn_pgtap_crea_ordine_con_righe('negozio freno', 'CONFERMATO', m.billing_account_id, 1, 10, a.articolo_id) o;

CREATE TEMP TABLE t_bolla (quale text PRIMARY KEY, ddt_id bigint);
GRANT SELECT ON t_ordine, t_bolla TO PUBLIC;
INSERT INTO t_bolla
SELECT 'da_ordine', d.ddt_id
  FROM t_ordine o,
       dbops.fn_pgtap_crea_ddt_da_ordine('negozio freno', 'DRAFT', p_ordine_id => o.ordine_id) d;
INSERT INTO t_bolla
SELECT 'senza_ordine', d.ddt_id
  FROM t_mondo m, t_articolo a,
       dbops.fn_pgtap_crea_ddt_senza_ordine('negozio freno', 'DRAFT', m.billing_account_id, 1, 10, a.articolo_id) d;

-- I due motivi del negozio fra quelli che fermano una bolla ('-' se nessuno).
CREATE OR REPLACE FUNCTION pg_temp.motivi(p_quale text) RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(x.m->>'codice', ',' ORDER BY x.m->>'codice'), '-')
      FROM t_bolla b
      JOIN vendite.ddt d ON d.id = b.ddt_id
     CROSS JOIN LATERAL jsonb_array_elements(script.fn_check_ddt_emittibile(d)) x(m)
     WHERE b.quale = p_quale
       AND x.m->>'codice' IN ('E_DDT_VENDITA_DA_CONFERMARE', 'E_DDT_SOGGETTO_DA_VERIFICARE')
$$;

-- L'emissione di una bolla: il codice.
CREATE OR REPLACE FUNCTION pg_temp.emetti(p_quale text) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format($q$SELECT dbops.fn_pgtap_porta_a_stato('vendite.ddt'::regclass, %s, 'EMESSO')$q$, b.ddt_id))
      FROM t_bolla b WHERE b.quale = p_quale
$$;

-- ============================================================
-- Il cliente attivo
-- ============================================================
SELECT is(pg_temp.motivi('da_ordine') || '|' || pg_temp.motivi('senza_ordine'), '-|-',
          '1) cliente attivo: nessuna delle due bolle ha i due motivi');

-- Un ordine annullato e due bolle fuori dalla bozza, dal tempo in cui il cliente
-- era attivo (casi 20, 21 e 22).
CREATE TEMP TABLE t_annullato AS
SELECT o.* FROM t_mondo m, t_articolo a,
       dbops.fn_pgtap_crea_ordine_con_righe('negozio freno annullato', 'CONFERMATO', m.billing_account_id, 1, 10, a.articolo_id) o;
GRANT SELECT ON t_annullato TO PUBLIC;
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.ordini'::regclass, (SELECT ordine_id FROM t_annullato), 'ANNULLATO');
END $fx$;
INSERT INTO t_bolla
SELECT x.quale, d.ddt_id
  FROM t_mondo m, t_articolo a, (VALUES ('emessa'), ('annullata')) x(quale),
       LATERAL dbops.fn_pgtap_crea_ddt_senza_ordine('negozio freno ' || x.quale, 'DRAFT', m.billing_account_id, 1, 10, a.articolo_id) d;
DO $fx$ BEGIN
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.ddt'::regclass, (SELECT ddt_id FROM t_bolla WHERE quale = 'emessa'), 'EMESSO');
    PERFORM dbops.fn_pgtap_porta_a_stato('vendite.ddt'::regclass, (SELECT ddt_id FROM t_bolla WHERE quale = 'annullata'), 'ANNULLATO');
END $fx$;

-- ============================================================
-- Il cliente sospeso
-- ============================================================
UPDATE anagrafiche.clienti
   SET stato_cliente_id = (SELECT id FROM config.stati_cliente WHERE codice_interno = 'SC'),
       data_sospensione = script.fn_data_operativa()
 WHERE id = (SELECT cliente_id FROM t_mondo);

SELECT is(pg_temp.motivi('da_ordine') || '|' || pg_temp.motivi('senza_ordine'),
          'E_DDT_VENDITA_DA_CONFERMARE|E_DDT_VENDITA_DA_CONFERMARE',
          '2) sospeso dopo l''ordine: le due bolle hanno E_DDT_VENDITA_DA_CONFERMARE');

SELECT is(pg_temp.emetti('da_ordine') || '|' || pg_temp.emetti('senza_ordine'),
          'E_DDT_VENDITA_DA_CONFERMARE|E_DDT_VENDITA_DA_CONFERMARE',
          '3) e l''emissione si ferma con quel codice, per tutte e due');

SELECT is(
    (SELECT format('%s|%s', v.cliente_sospeso, coalesce(v.vendita_conferma_blocco_reason, '-'))
       FROM vendite.vw_ordini_vendita_azioni v WHERE v.ordine_id = (SELECT ordine_id FROM t_ordine))
    || ' ' ||
    (SELECT format('%s|%s', v.cliente_sospeso, coalesce(v.vendita_conferma_blocco_reason, '-'))
       FROM vendite.vw_ddt_vendita_azioni v WHERE v.ddt_id = (SELECT ddt_id FROM t_bolla WHERE quale = 'senza_ordine')),
    't|- t|-',
    '4) la vista delle azioni dice che il cliente e'' sospeso, e che la conferma si puo'' fare');

-- Un operatore senza permessi: l'azione emetti_ordine non ce l'ha. Quello del
-- negozio si', perche' ha il livello di scrittura sull'area vendite.
SELECT script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_senza_permessi));
SELECT is(
    pg_temp.codice(format('SELECT vendite.fn_ordine_conferma_vendita(%s)', (SELECT ordine_id FROM t_ordine)))
    || '|' || pg_temp.codice(format('SELECT vendite.fn_ddt_conferma_vendita(%s)',
                                    (SELECT ddt_id FROM t_bolla WHERE quale = 'senza_ordine'))),
    'E_PERMESSO_NEGATO|E_PERMESSO_NEGATO',
    '5) confermare la vendita senza l''azione emetti_ordine: E_PERMESSO_NEGATO, sull''ordine e sulla bolla');
SELECT pg_temp.operatore();

SELECT is(
    pg_temp.codice('SELECT vendite.fn_ordine_conferma_vendita(-1)')
    || '|' || pg_temp.codice('SELECT vendite.fn_ddt_conferma_vendita(-1)'),
    'E_ORD_NOT_FOUND|E_DDT_NOT_FOUND',
    '6) un ordine e una bolla che non ci sono: E_ORD_NOT_FOUND, E_DDT_NOT_FOUND');

SELECT is(
    pg_temp.codice(format('SELECT vendite.fn_ddt_conferma_vendita(%s)', (SELECT ddt_id FROM t_bolla WHERE quale = 'da_ordine')))
    || '|' || (SELECT v.vendita_conferma_blocco_reason FROM vendite.vw_ddt_vendita_azioni v
                WHERE v.ddt_id = (SELECT ddt_id FROM t_bolla WHERE quale = 'da_ordine')),
    'E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE|SI_CONFERMA_SULL_ORDINE',
    '7) la bolla nata da un ordine non si conferma da se'', e la vista lo dice prima');

DO $fx$ BEGIN PERFORM vendite.fn_ordine_conferma_vendita((SELECT ordine_id FROM t_ordine)); END $fx$;

SELECT is(
    (SELECT format('%s|%s', o.vendita_confermata_at IS NOT NULL,
                   o.vendita_confermata_da_auth_user_id = (SELECT operatore_auth_user_id FROM t_mondo))
       FROM vendite.ordini o WHERE o.id = (SELECT ordine_id FROM t_ordine)),
    't|t', '8) l''operatore conferma la vendita sull''ordine: chi e quando');

SELECT is(pg_temp.motivi('da_ordine') || '|' || pg_temp.motivi('senza_ordine'),
          '-|E_DDT_VENDITA_DA_CONFERMARE',
          '9) la bolla di quell''ordine non ha piu'' il motivo; quella senza ordine si''');

SELECT is(
    pg_temp.codice(format('SELECT vendite.fn_ordine_conferma_vendita(%s)', (SELECT ordine_id FROM t_ordine)))
    || '|' || (SELECT format('%s|%s', v.vendita_conferma_blocco_reason, v.vendita_conferma_blocco_reason_key)
                 FROM vendite.vw_ordini_vendita_azioni v WHERE v.ordine_id = (SELECT ordine_id FROM t_ordine)),
    'E_ORDINE_VENDITA_GIA_CONFERMATA|VENDITA_GIA_CONFERMATA|vendite.ordini.azione_reason.vendita_gia_confermata',
    '10) confermare due volte: E_ORDINE_VENDITA_GIA_CONFERMATA, e la vista lo dice');

DO $fx$ BEGIN
    PERFORM vendite.fn_ddt_conferma_vendita((SELECT ddt_id FROM t_bolla WHERE quale = 'senza_ordine'));
END $fx$;

SELECT is(
    (SELECT format('%s|%s', d.vendita_confermata_at IS NOT NULL,
                   d.vendita_confermata_da_auth_user_id = (SELECT operatore_auth_user_id FROM t_mondo))
       FROM vendite.ddt d WHERE d.id = (SELECT ddt_id FROM t_bolla WHERE quale = 'senza_ordine')),
    't|t', '11) l''operatore conferma la vendita sulla bolla senza ordine: chi e quando');

SELECT is(pg_temp.motivi('da_ordine') || '|' || pg_temp.motivi('senza_ordine'), '-|-',
          '12) nessuna delle due bolle ha piu'' il motivo');

SELECT is(pg_temp.codice(format('SELECT vendite.fn_ddt_conferma_vendita(%s)',
                                (SELECT ddt_id FROM t_bolla WHERE quale = 'senza_ordine'))),
          'E_ORDINE_VENDITA_GIA_CONFERMATA', '13) confermare due volte la bolla: E_ORDINE_VENDITA_GIA_CONFERMATA');

-- ============================================================
-- Il soggetto da verificare
-- ============================================================
DO $fx$ BEGIN PERFORM dbops.fn_pgtap_segna_da_verificare((SELECT cliente_soggetto_id FROM t_mondo)); END $fx$;

SELECT is(pg_temp.motivi('da_ordine') || '|' || pg_temp.motivi('senza_ordine'),
          'E_DDT_SOGGETTO_DA_VERIFICARE|E_DDT_SOGGETTO_DA_VERIFICARE',
          '14) soggetto da verificare: le due bolle hanno E_DDT_SOGGETTO_DA_VERIFICARE');

SELECT is(pg_temp.emetti('da_ordine') || '|' || pg_temp.emetti('senza_ordine'),
          'E_DDT_SOGGETTO_DA_VERIFICARE|E_DDT_SOGGETTO_DA_VERIFICARE',
          '15) e l''emissione si ferma con quel codice, per tutte e due');

SELECT is(
    (SELECT format('%s|%s', v.vendita_confermata, pg_temp.motivi('senza_ordine'))
       FROM vendite.vw_ddt_vendita_azioni v WHERE v.ddt_id = (SELECT ddt_id FROM t_bolla WHERE quale = 'senza_ordine')),
    't|E_DDT_SOGGETTO_DA_VERIFICARE',
    '16) la conferma della vendita non lo toglie');

-- ============================================================
-- L'ordine passa
-- ============================================================
SELECT pg_temp.cliente();
CREATE TEMP TABLE t_carrello AS
SELECT x.k
  FROM t_mondo m,
       LATERAL (SELECT shop.fn_carrello_metti(m.cliente_id, m.articolo_s_id, NULL, 1)) y,
       LATERAL (SELECT shop.fn_carrello_consegna(m.cliente_id, i.origine, i.indirizzo_id) AS k
                  FROM shop.fn_indirizzi_consegna(m.cliente_id) i ORDER BY i.indirizzo_id LIMIT 1) x;
CREATE TEMP TABLE t_negozio AS
SELECT shop.fn_carrello_conferma(m.cliente_id, (c.k->>'carrello_id')::bigint, (c.k->>'versione')::integer,
                                 (c.k->>'totale_con_iva')::numeric) AS o
  FROM t_mondo m, t_carrello c;
GRANT SELECT ON t_negozio TO PUBLIC;

SELECT is((SELECT o->>'stato' FROM t_negozio), 'CONFERMATO',
          '17) il cliente sospeso, di un soggetto da verificare, conferma il carrello');

SELECT pg_temp.operatore();
SELECT is(
    (SELECT o.vendita_confermata_at IS NULL FROM vendite.ordini o
      WHERE o.id = (SELECT (n.o->>'ordine_id')::bigint FROM t_negozio n)),
    true, '18) e l''ordine nato dal negozio non ha la vendita confermata');

SELECT is(
    (SELECT format('%s|%s', v.cliente_sospeso, coalesce(v.vendita_conferma_blocco_reason, '-'))
       FROM vendite.vw_ordini_vendita_azioni v
      WHERE v.ordine_id = (SELECT (n.o->>'ordine_id')::bigint FROM t_negozio n)),
    't|-', '19) la sua azione di conferma e'' libera');

-- ============================================================
-- Dove la conferma non sblocca niente
-- ============================================================
SELECT is(
    pg_temp.codice(format('SELECT vendite.fn_ordine_conferma_vendita(%s)', (SELECT ordine_id FROM t_annullato)))
    || '|' || (SELECT format('%s|%s', v.vendita_conferma_blocco_reason, v.vendita_conferma_blocco_reason_key)
                 FROM vendite.vw_ordini_vendita_azioni v
                WHERE v.ordine_id = (SELECT ordine_id FROM t_annullato)),
    'E_ORDINE_VENDITA_ORDINE_ANNULLATO|ORDINE_ANNULLATO|vendite.ordini.azione_reason.ordine_annullato',
    '20) l''ordine annullato: non si conferma, e la vista lo dice prima');

CREATE OR REPLACE FUNCTION pg_temp.fuori_bozza(p_quale text) RETURNS text
LANGUAGE sql AS $$
    SELECT pg_temp.codice(format('SELECT vendite.fn_ddt_conferma_vendita(%s)', b.ddt_id))
           || '|' || v.vendita_conferma_blocco_reason || '|' || v.vendita_conferma_blocco_reason_key
      FROM t_bolla b JOIN vendite.vw_ddt_vendita_azioni v ON v.ddt_id = b.ddt_id
     WHERE b.quale = p_quale
$$;
SELECT is(pg_temp.fuori_bozza('emessa'),
          'E_DDT_VENDITA_NON_IN_BOZZA|DDT_NON_IN_BOZZA|vendite.ddt.azione_reason.ddt_non_in_bozza',
          '21) la bolla emessa prima della sospensione: non si conferma, e la vista lo dice prima');
SELECT is(pg_temp.fuori_bozza('annullata'),
          'E_DDT_VENDITA_NON_IN_BOZZA|DDT_NON_IN_BOZZA|vendite.ddt.azione_reason.ddt_non_in_bozza',
          '22) la bolla annullata: lo stesso');

SELECT * FROM finish();
ROLLBACK;
