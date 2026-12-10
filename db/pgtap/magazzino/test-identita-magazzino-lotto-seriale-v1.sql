-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-runner: owner
-- pgtap-runner-motivo: il soggetto sono le reti sulle colonne che l'app non scrive
--   mai a mano: l'azienda di un magazzino, l'articolo e l'azienda di un lotto e di un
--   seriale, e magazzino.eventi_assets, chiusa all'applicazione. Le fa scattare solo
--   uno scrittore privilegiato (forma 3).
--
-- Test: l'identita' delle anagrafiche di magazzino.
--   - la matricola si salva normalizzata, ed e' unica per azienda e articolo
--     (magazzino.trgfn_assets_seriale_normalizzato, uq_mag_assets_emittente_articolo_seriale,
--     chk_mag_assets_seriale_non_vuoto);
--   - azienda del magazzino, articolo e azienda di lotto e seriale sono fermi
--     dalla nascita (dbops.automation_lock_columns);
--   - un evento del seriale sta nei magazzini della sua azienda e nomina stati del
--     catalogo (i guard e le FK di magazzino.eventi_assets).
--
-- ⭐ I casi si COSTRUISCONO: due aziende col loro operatore, e i builder che passano
--   dai verbi. Il contesto resta quello di A: il guard di scope lo legge.
--
-- Elenco test (plan 17):
--   la matricola
--    1) « sn-1 » nasce SN-1
--    2) stesso articolo, scritta in altro modo: uq_mag_assets_emittente_articolo_seriale
--    3) un altro articolo della stessa azienda: passa
--    4) lo stesso articolo in un'altra azienda: passa
--    5) di soli spazi: chk_mag_assets_seriale_non_vuoto
--    6) corretta dopo la nascita: si normalizza
--   i lucchetti
--    7) l'azienda di un magazzino  8) l'articolo di un lotto  9) l'azienda di un lotto
--   10) l'articolo di un seriale  11) l'azienda di un seriale
--   12) riscrivere lo stesso valore non e' un cambio
--   l'evento
--   13) nei magazzini dell'azienda del seriale: passa
--   14) magazzino di partenza di un'altra azienda: E_RIFERIMENTO_DI_ALTRO_EMITTENTE
--   15) magazzino d'arrivo di un'altra azienda: lo stesso codice
--   16) uno stato che non c'e': E_PADRE_INESISTENTE (la FK, detta prima del 23503)
--   17) un magazzino ritirato: E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(17);

CREATE TEMP TABLE _a AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
CREATE TEMP TABLE _b AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- I due articoli, e il mondo di B nel suo contesto.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _b)); END $ctx$;
CREATE TEMP TABLE _art AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-IML-S1', true, false, true) AS s1,
       dbops.fn_pgtap_crea_articolo('PGT-IML-S2', true, false, true) AS s2,
       dbops.fn_pgtap_crea_articolo('PGT-IML-L1', true, true, false) AS l1,
       dbops.fn_pgtap_crea_articolo('PGT-IML-L2', true, true, false) AS l2;
CREATE TEMP TABLE _fb AS
SELECT dbops.fn_pgtap_crea_magazzino('PGT-IML-B', false) AS mag,
       dbops.fn_pgtap_crea_asset(s1, 'SN-1') AS asset
  FROM _art;

-- Il mondo di A, che e' chi agisce da qui in poi.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _a)); END $ctx$;
CREATE TEMP TABLE _fa AS
SELECT dbops.fn_pgtap_crea_magazzino('PGT-IML-A', false) AS mag,
       dbops.fn_pgtap_crea_magazzino('PGT-IML-V', false) AS mag_v,
       dbops.fn_pgtap_crea_asset(s1, ' sn-1 ')           AS asset,
       dbops.fn_pgtap_crea_lotto_di_magazzino(l1, 'PGT-IML-LOTTO', script.fn_data_operativa()) AS lotto
  FROM _art;

-- ============================================================
-- 1-6 La matricola
-- ============================================================
SELECT is((SELECT x.seriale::text FROM magazzino.assets x WHERE x.id = (SELECT asset FROM _fa)), 'SN-1',
          '1) la matricola nasce in maiuscolo e senza spazi ai lati');
SELECT is(dbops.fn_pgtap_codice_errore('SELECT dbops.fn_pgtap_crea_asset((SELECT s1 FROM _art), ''Sn-1'')'),
          'uq_mag_assets_emittente_articolo_seriale', '2) stesso articolo, scritta in altro modo: e'' la stessa');
SELECT is(dbops.fn_pgtap_codice_errore('SELECT dbops.fn_pgtap_crea_asset((SELECT s2 FROM _art), ''SN-1'')'),
          NULL, '3) la stessa matricola su un altro articolo');
SELECT is((SELECT count(*) FROM magazzino.assets x
            WHERE x.id IN ((SELECT asset FROM _fa), (SELECT asset FROM _fb)) AND x.seriale = 'SN-1'),
          2::bigint, '4) la stessa matricola, sullo stesso articolo, in due aziende');
SELECT is(dbops.fn_pgtap_codice_errore('SELECT dbops.fn_pgtap_crea_asset((SELECT s1 FROM _art), ''   '')'),
          'chk_mag_assets_seriale_non_vuoto', '5) una matricola di soli spazi');
UPDATE magazzino.assets SET seriale = ' sn-9' WHERE id = (SELECT asset FROM _fa);
SELECT is((SELECT x.seriale::text FROM magazzino.assets x WHERE x.id = (SELECT asset FROM _fa)), 'SN-9',
          '6) corretta dopo la nascita, si normalizza');

-- ============================================================
-- 7-12 I lucchetti
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(format(x.sql, VARIADIC ARRAY[fa.mag, fa.lotto, fa.asset, b.emittente_fiscale_id]::text[])),
          x.atteso, x.frase)
  FROM _fa fa, _b b,
       (VALUES
        (1, 'UPDATE magazzino.magazzini SET emittente_fiscale_id = %4$s WHERE id = %1$s',      'E_MAG_MAGAZZINO_EMITTENTE_IMMUTABILE', '7) l''azienda di un magazzino'),
        (2, 'UPDATE magazzino.lotti SET articolo_id = (SELECT l2 FROM _art) WHERE id = %2$s',  'E_MAG_LOTTO_ARTICOLO_IMMUTABILE',      '8) l''articolo di un lotto'),
        (3, 'UPDATE magazzino.lotti SET emittente_fiscale_id = %4$s WHERE id = %2$s',          'E_MAG_LOTTO_EMITTENTE_IMMUTABILE',     '9) l''azienda di un lotto'),
        (4, 'UPDATE magazzino.assets SET articolo_id = (SELECT s2 FROM _art) WHERE id = %3$s', 'E_MAG_ASSET_ARTICOLO_IMMUTABILE',      '10) l''articolo di un seriale'),
        (5, 'UPDATE magazzino.assets SET emittente_fiscale_id = %4$s WHERE id = %3$s',         'E_MAG_ASSET_EMITTENTE_IMMUTABILE',     '11) l''azienda di un seriale'),
        (6, 'UPDATE magazzino.assets SET articolo_id = articolo_id WHERE id = %3$s',           NULL,                                   '12) riscrivere lo stesso valore non e'' un cambio')
       ) AS x(ord, sql, atteso, frase)
 ORDER BY x.ord;

-- ============================================================
-- 13-17 L'evento del seriale
-- ============================================================
-- Il codice con cui un evento del seriale di A e' rifiutato (NULL = scritto).
CREATE FUNCTION pg_temp.evento(p_da bigint, p_a bigint, p_stato_a bigint DEFAULT NULL) RETURNS text
LANGUAGE sql AS $$
    SELECT dbops.fn_pgtap_codice_errore(format(
        'INSERT INTO magazzino.eventi_assets (asset_id, tipo_evento_id, magazzino_id_from, magazzino_id_to, stato_a_id)
         VALUES (%s, %s, %L, %L, %L)',
        (SELECT asset FROM _fa),
        (SELECT e.id FROM config.tipi_evento_assets e WHERE e.attivo ORDER BY e.id LIMIT 1),
        p_da, p_a, p_stato_a))
$$;
SELECT is(pg_temp.evento(a.mag, a.mag_v), NULL, '13) nei magazzini dell''azienda del seriale') FROM _fa a;
SELECT is(pg_temp.evento(b.mag, a.mag), 'E_RIFERIMENTO_DI_ALTRO_EMITTENTE', '14) partenza da un magazzino di un''altra azienda') FROM _fa a, _fb b;
SELECT is(pg_temp.evento(a.mag, b.mag), 'E_RIFERIMENTO_DI_ALTRO_EMITTENTE', '15) arrivo in un magazzino di un''altra azienda') FROM _fa a, _fb b;
SELECT is(pg_temp.evento(a.mag, NULL, -1), 'E_PADRE_INESISTENTE', '16) uno stato che non c''e''') FROM _fa a;
UPDATE magazzino.magazzini SET obsoleto_dal = script.fn_data_operativa() WHERE id = (SELECT mag_v FROM _fa);
SELECT is(pg_temp.evento(a.mag, a.mag_v), 'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '17) un magazzino ritirato') FROM _fa a;

SELECT * FROM finish();
ROLLBACK;
