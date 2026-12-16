-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: la postura dell'applicazione su pagamenti — fatti, vocabolario e distinta in
--       sola lettura, i building block della nascita riservati, i verbi senza PUBLIC
-- ChangeSet: 90_end/20261212-16 e 90_end/20261213-18 (i forward), le liste
--            v_tabelle_sola_lettura_app e v_fn_riservate del loop
--            90_end/ci_apply/20260205-41, il blocco «PAGAMENTI, FATTI E VOCABOLARIO DAI
--            VERBI» e l'elenco delle funzioni riservate di scripts/sql/provision_zeroerp.sql;
--            20_code/script/20261212-15 (il ritiro del building block senza chiamanti)
-- Brief: brief-db-revisione-pagamenti §13 (giro 1), §14.2 (giro 2a), §14.9 (giro 2b)
--
-- rev 2026-12-14 (giro 2b): il nucleo della registrazione e' un building block
--   riservato (3); i verbi sono nove, col ripensamento e la chiusura della
--   scartata al posto della correzione (4); la vista degli incassi da risolvere si
--   legge soltanto (13); la tardiva e la correzione non ci sono piu' (14).
--   Sedi: 90_end/20261214-23, il loop e il provisioning come sopra.
--   Con D-G2b-1 (a) nel 13 entra la superficie delle azioni per riga
--   (pagamenti.vw_vendite_contabili_righe_azioni, 20_code/pagamenti/20261214-26).
--
-- rev 2026-12-15 (giro 3, §15): le righe della distinta entrano fra le tabelle in sola
--   lettura (1, 2, 15), i tre building block dei loro verbi fra i riservati (3), i cinque
--   verbi fra quelli eseguibili (4). Sede: 90_end/20261214-88, il loop e il provisioning.
--
-- rev 2026-12-16 (giro 5, §20): i canali d'incasso entrano fra le tabelle in sola lettura
--   (1, 2, 16) e i loro due verbi fra quelli eseguibili (4). Sede: 90_end/20261216-47, il
--   loop e il provisioning.
--
-- ⭐ È il presidio delle TRE sedi (linee-guida-sql §11.8): sul database ricostruito
--   da zero il provisioning gira per ultimo, e senza la sua riga riaprirebbe
--   INSERT, UPDATE e DELETE in silenzio.
-- Gira come l'applicazione (runner di default): 5 … 9, 11, 12, 15 e 16 provano il rifiuto vero.
--   Da proprietario passerebbero la scrittura: sono rossi per costruzione con
--   PGTAP_RUNNER=owner.
--
-- Elenco test (plan 16):
--    1) l'app legge le dodici tabelle chiuse
--    2) l'app non inserisce, non aggiorna e non cancella nessuna delle dodici, nemmeno una colonna
--    3) i sette building block riservati (la nascita della distinta, il nucleo della
--       registrazione, i tre dei verbi delle righe): non eseguibili dall'app ne' da PUBLIC
--    4) i diciassette verbi e la lettura della capienza: eseguibili dall'app, non da PUBLIC
--    5) un INSERT diretto di un movimento: permesso negato (42501)
--    6) un UPDATE diretto di un atto di sistemazione: permesso negato (42501)
--    7) un DELETE diretto di una riga della matrice: permesso negato (42501)
--    8) un DELETE diretto di una distinta: permesso negato (42501)
--    9) un UPDATE diretto di un centro: permesso negato (42501)
--   10) il building block senza chiamanti non c'e' piu'
--   11) un UPDATE diretto di una distinta: permesso negato (42501)
--   12) un INSERT diretto di un legame fra distinta e lotto: permesso negato (42501)
--   13) le viste degli incassi da risolvere e delle azioni per riga: l'app le legge soltanto, PUBLIC niente
--   14) la registrazione tardiva e la distinta di correzione non ci sono piu'
--   15) un UPDATE diretto di una riga della distinta: permesso negato (42501)
--   16) un UPDATE diretto di un canale d'incasso: permesso negato (42501)
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(16);

-- Esegue un'istruzione e ne restituisce lo SQLSTATE, 'ok' se passa.
CREATE OR REPLACE FUNCTION pg_temp.sqlstate(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLSTATE;
END $$;

CREATE TEMP TABLE tmp_chiuse (nome text);
INSERT INTO tmp_chiuse VALUES
    ('pagamenti.vendite_movimenti'), ('pagamenti.sistemazioni'),
    ('pagamenti.transizioni_stati_contabile'), ('pagamenti.transizioni_stati_contabile_riga'),
    ('pagamenti.vendite_contabili_stati'), ('pagamenti.vendite_contabili_righe_stati'),
    ('pagamenti.centri_riscossione'), ('pagamenti.sepa_mandati'),
    ('pagamenti.vendite_contabili'), ('pagamenti.vendite_contabili_lotti'),
    ('pagamenti.vendite_contabili_righe'), ('pagamenti.enti_incasso');

SELECT is(
    (SELECT array_agg(nome ORDER BY nome) FROM tmp_chiuse
      WHERE NOT has_table_privilege('zeroerp_app', nome, 'SELECT')),
    NULL,
    '1) l''app legge le dodici tabelle chiuse');

SELECT is(
    (SELECT array_agg(nome ORDER BY nome) FROM tmp_chiuse
      WHERE has_table_privilege('zeroerp_app', nome, 'INSERT')
         OR has_table_privilege('zeroerp_app', nome, 'UPDATE')
         OR has_table_privilege('zeroerp_app', nome, 'DELETE')
         OR has_any_column_privilege('zeroerp_app', nome, 'INSERT')
         OR has_any_column_privilege('zeroerp_app', nome, 'UPDATE')),
    NULL,
    '2) l''app non inserisce, non aggiorna e non cancella nessuna delle dodici, nemmeno una colonna');

-- has_function_privilege conta anche PUBLIC: falso vuol dire «ne' l'app ne' PUBLIC».
SELECT is(
    (SELECT array_agg(p.proname ORDER BY p.proname)
       FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
      WHERE (n.nspname, p.proname) IN (
                ('pagamenti', 'fn_get_or_create_vendite_contabile'),
                ('pagamenti', 'fn_get_emittente_distinta'),
                ('pagamenti', 'fn_registra_distinta_interna'),
                ('pagamenti', 'fn_prendi_riga_contabile'),
                ('pagamenti', 'fn_get_cliente_fattura_da_abbinare'),
                ('pagamenti', 'fn_prendi_lucchetti_fatture'),
                ('vendite', 'fn_riallinea_figlia_fondo'))
        AND has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')),
    NULL,
    '3) i sette building block riservati: non eseguibili dall''app ne'' da PUBLIC');

-- PUBLIC non ha un has_function_privilege: si legge l'ACL (voce con grantee 0).
SELECT is(
    (SELECT array_agg(p.proname ORDER BY p.proname)
       FROM pg_catalog.pg_proc p
      WHERE p.oid IN ('pagamenti.fn_posta_contabile'::regproc,
                      'pagamenti.fn_conferma_sistemazione'::regproc,
                      'pagamenti.fn_crea_sistemazione'::regproc,
                      'pagamenti.fn_apri_distinta'::regproc,
                      'pagamenti.fn_modifica_distinta'::regproc,
                      'pagamenti.fn_cambia_stato_distinta'::regproc,
                      'pagamenti.fn_ripensa_righe'::regproc,
                      'pagamenti.fn_crea_riga_contabile'::regproc,
                      'pagamenti.fn_modifica_riga_contabile'::regproc,
                      'pagamenti.fn_abbina_riga_contabile'::regproc,
                      'pagamenti.fn_cambia_stato_riga_contabile'::regproc,
                      'pagamenti.fn_elimina_riga_contabile'::regproc,
                      'pagamenti.fn_get_ripensamento_fuori_capienza'::regproc,
                      'pagamenti.fn_chiudi_scartata'::regproc,
                      'pagamenti.fn_prenota_fatture_distinta'::regproc,
                      'pagamenti.fn_crea_ente_incasso'::regproc,
                      'pagamenti.fn_modifica_ente_incasso'::regproc,
                      'vendite.fn_sync_contabili_fondo_fattura'::regproc)
        AND (NOT has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')
             OR p.proacl IS NULL
             OR EXISTS (SELECT 1 FROM aclexplode(p.proacl) a
                         WHERE a.grantee = 0 AND a.privilege_type = 'EXECUTE'))),
    NULL,
    '4) i diciassette verbi e la lettura della capienza: eseguibili dall''app, non da PUBLIC');

SELECT is(
    pg_temp.sqlstate('INSERT INTO pagamenti.vendite_movimenti (contabile_riga_id) SELECT 1 WHERE false'),
    '42501',
    '5) un INSERT diretto di un movimento: permesso negato');

SELECT is(
    pg_temp.sqlstate('UPDATE pagamenti.sistemazioni SET motivo = motivo WHERE false'),
    '42501',
    '6) un UPDATE diretto di un atto di sistemazione: permesso negato');

SELECT is(
    pg_temp.sqlstate('DELETE FROM pagamenti.transizioni_stati_contabile_riga WHERE false'),
    '42501',
    '7) un DELETE diretto di una riga della matrice: permesso negato');

SELECT is(
    pg_temp.sqlstate('DELETE FROM pagamenti.vendite_contabili WHERE false'),
    '42501',
    '8) un DELETE diretto di una distinta: permesso negato');

SELECT is(
    pg_temp.sqlstate('UPDATE pagamenti.centri_riscossione SET descrizione = descrizione WHERE false'),
    '42501',
    '9) un UPDATE diretto di un centro: permesso negato');

SELECT is(
    to_regprocedure('script.fn_scope_ef_whitelist_via_contabile(integer, bigint)')::text,
    NULL,
    '10) il building block senza chiamanti non c''e'' piu''');

SELECT is(
    pg_temp.sqlstate('UPDATE pagamenti.vendite_contabili SET importo_dichiarato = importo_dichiarato WHERE false'),
    '42501',
    '11) un UPDATE diretto di una distinta: permesso negato');

SELECT is(
    pg_temp.sqlstate('INSERT INTO pagamenti.vendite_contabili_lotti (contabile_id, lotto_id) SELECT 1, 1 WHERE false'),
    '42501',
    '12) un INSERT diretto di un legame fra distinta e lotto: permesso negato');

-- Le viste sono security_invoker: leggono come l'app, e l'app le legge soltanto.
SELECT is(
    (SELECT string_agg(concat_ws('|',
                has_table_privilege('zeroerp_app', v.nome, 'SELECT'),
                has_table_privilege('zeroerp_app', v.nome, 'INSERT, UPDATE, DELETE'),
                (SELECT EXISTS (SELECT 1 FROM pg_catalog.pg_class c, aclexplode(c.relacl) a
                                 WHERE c.oid = to_regclass(v.nome)
                                   AND a.grantee = 0))), ',' ORDER BY v.nome)
       FROM (VALUES ('pagamenti.vw_incassi_da_risolvere'),
                    ('pagamenti.vw_vendite_contabili_righe_azioni')) v(nome)),
    -- I booleani si rendono come t/f.
    't|f|f,t|f|f',
    '13) le viste degli incassi da risolvere e delle azioni per riga: l''app le legge soltanto, PUBLIC niente');

SELECT is(
    concat_ws('|', to_regproc('pagamenti.fn_posta_riga_tardiva')::text,
                   to_regproc('pagamenti.fn_crea_distinta_correzione')::text),
    '',
    '14) la registrazione tardiva e la distinta di correzione non ci sono piu''');

SELECT is(
    pg_temp.sqlstate('UPDATE pagamenti.vendite_contabili_righe SET forzata = forzata WHERE false'),
    '42501',
    '15) un UPDATE diretto di una riga della distinta: permesso negato');

SELECT is(
    pg_temp.sqlstate('UPDATE pagamenti.enti_incasso SET descrizione = descrizione WHERE false'),
    '42501',
    '16) un UPDATE diretto di un canale d''incasso: permesso negato');

SELECT * FROM finish();
ROLLBACK;
