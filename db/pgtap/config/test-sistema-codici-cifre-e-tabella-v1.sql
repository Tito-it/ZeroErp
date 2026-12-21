-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test crea due tabelle di prova e ci fa montare il
--   generatore: la riga di config.sistema_codici scrive una funzione, un trigger
--   e una sequenza, DDL che l'applicazione non puo' fare.
-- pgTAP test per Zero ERP
--
-- Test: il generatore dei codici si ferma quando finisce le cifre, e una
--   tabella ne ha uno solo.
--   script.fn_generate_codice (20261221-20), uq_sistema_codici_schema_tabella_nome_tabella
--   (20261221-19), script.trgfn_config_sistema_codici_sync_gen_codice (20261221-18).
--   Brief: brief-db-revisione-script §4.2 (G-3, G-4, Q-S-12).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - fino all'ultimo numero che sta nelle cifre il codice si compone;
--   - il numero dopo si rifiuta: tagliarlo ripeterebbe un codice gia' dato;
--   - due righe sulla stessa tabella non convivono: funzione e trigger
--     generati portano il nome della tabella;
--   - le righe senza tabella non si contendono niente;
--   - spegnere un generatore toglie il suo trigger, e nessun altro.
--
-- Elenco test (plan 7):
--   1) l'ultimo numero che sta nelle cifre: PGC-99
--   2) il numero dopo: E_CODICE_CIFRE_ESAURITE, con generatore, numero e cifre
--   3) il codice e' a catalogo, TECNICO
--   4) una seconda riga sulla stessa tabella: 23505
--   5) due righe senza tabella convivono
--   6) spento il generatore, il suo trigger non c'e' piu'
--   7) ... e quello di un'altra tabella c'e' ancora, anche se si chiama come il
--      residuo che la sincronia toglieva sempre (vendite.attivita_fatturabili_lotti)
-- ------------------------------------------------------------

BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

CREATE TABLE config.pgtap_cifre (id integer, codice text);
-- L'altra tabella porta il nome che la sincronia aveva scritto nel corpo: con
-- quel residuo, spegnere un generatore qualunque le toglieva il trigger.
CREATE TABLE vendite.attivita_fatturabili_lotti (id integer, codice text);

INSERT INTO config.sistema_codici
       (codice_interno, prefisso, separatore, lunghezza_numero, usa_sequenza, schema_tabella, nome_tabella, nome_colonna)
VALUES ('pgtap_cifre', 'PGC', '-', 2, true, 'config', 'pgtap_cifre', 'codice');
INSERT INTO config.sistema_codici
       (codice_interno, prefisso, separatore, lunghezza_numero, usa_sequenza, schema_tabella, nome_tabella, nome_colonna)
VALUES ('pgtap_altra', 'PGA', '-', 2, true, 'vendite', 'attivita_fatturabili_lotti', 'codice');

SELECT setval('config.pgtap_cifre_codice_seq', 98);

INSERT INTO config.pgtap_cifre (id) VALUES (1);
SELECT is((SELECT codice FROM config.pgtap_cifre WHERE id = 1), 'PGC-99',
    '1) l''ultimo numero che sta nelle due cifre compone il codice');

SELECT throws_ok(
    $$ INSERT INTO config.pgtap_cifre (id) VALUES (2) $$,
    'P0001',
    'Il generatore di codici pgtap_cifre ha finito le cifre: il numero 100 non sta in 2 cifre.',
    '2) il numero dopo si rifiuta: tagliato sarebbe PGC-10, un codice gia'' dato');

SELECT is((SELECT classe FROM config.codici_errore WHERE codice = 'E_CODICE_CIFRE_ESAURITE'), 'TECNICO',
    '3) E_CODICE_CIFRE_ESAURITE e'' a catalogo, TECNICO');

SELECT throws_ok(
    $$ INSERT INTO config.sistema_codici
              (codice_interno, prefisso, usa_sequenza, schema_tabella, nome_tabella, nome_colonna)
       VALUES ('pgtap_doppia', 'PGD', true, 'config', 'pgtap_cifre', 'codice') $$,
    '23505', NULL,
    '4) una tabella ha un generatore solo: la seconda riga si rifiuta');

SELECT lives_ok(
    $$ INSERT INTO config.sistema_codici (codice_interno, prefisso, usa_sequenza)
       VALUES ('pgtap_senza_1', 'PG1', false), ('pgtap_senza_2', 'PG2', false) $$,
    '5) due righe senza tabella convivono');

UPDATE config.sistema_codici SET usa_sequenza = false WHERE codice_interno = 'pgtap_cifre';

SELECT hasnt_trigger('config', 'pgtap_cifre', 'trg_pgtap_cifre_a10_gen_codice_ins_upd',
    '6) spento il generatore, il suo trigger non c''e'' piu''');
SELECT has_trigger('vendite', 'attivita_fatturabili_lotti', 'trg_attivita_fatturabili_lotti_a10_gen_codice_ins_upd',
    '7) ... e quello di un''altra tabella c''e'' ancora');

SELECT * FROM finish();
ROLLBACK;
