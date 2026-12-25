-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: lo storico continuo di indirizzi, civici e vie
--   anagrafiche.indirizzi · anagrafiche.indirizzi_dettaglio · config.stradario
--   script.trgfn_storico_generic · config.storico_set_storicizza
-- ChangeSet: 20261123-38, -39, -40, -41; 20261129-14 (la colonna esce)
-- Brief: brief-db-revisione-anagrafiche §18 (Q7 riaperta, strada (b), giro 1)
--
-- Elenco test (plan 17):
--  1-3)  ⭐ le tre tabelle non hanno la colonna storicizza: nessun flag spegne
--        lo storico (rev 2026-11-30, blocco 2b di brief-db-storico-scrivibile-dall-app;
--        prima: DEFAULT true)
--  4)    ⭐ le tre tabelle sono nel registro dello storico, classe C: e' il
--        registro, e solo lui, a dire che si storicizzano
--  -- la via (config.stradario) --
--  5)    fixture: la via nuova c'e'
--  5b)   ⭐ un salvataggio che non cambia niente non lascia versioni (R-6)
--  6)    ⭐ due modifiche lasciano la versione di partenza e due versioni
--  6b)   ⭐ un altro salvataggio identico non ne aggiunge
--  7)    ⭐ la cancellazione lascia la sua versione
--  -- il civico (anagrafiche.indirizzi_dettaglio) --
--  8)    fixture: il civico fabbricato dal building block del dominio c'e'
--  9)    ⭐ due modifiche: partenza e due versioni
--  9b)   ⭐ un salvataggio identico non ne aggiunge
--  10)   ⭐ la cancellazione dopo le modifiche lascia la sua versione
--  -- l'indirizzo di ruolo (anagrafiche.indirizzi) --
--  11)   fixture: il ruolo ha un indirizzo (dal builder o dalla madre)
--  12)   ⭐ due modifiche: partenza e due versioni
--  12b)  ⭐ un salvataggio identico non ne aggiunge
--  13)   ⭐ una scrittura che prova a spegnere lo storico (SET storicizza = false)
--        e' rifiutata: la colonna non c'e' (D-S-4: l'eccezione la concede solo
--        il proprietario, col trigger sospeso)
--  Ritirati col blocco 2b: «nasce acceso» e «dopo le modifiche il flag e'
--  ancora acceso» (via, civico, indirizzo): non c'e' piu' un flag.
--
-- ⚠️ Le modifiche cambiano davvero un valore: lo storico non scrive una
--   versione per un UPDATE che riscrive la riga identica (R-6, blocco A2 di
--   brief-db-storico-continuo-versioni-e-tabelle; prima questo test usava
--   proprio quegli UPDATE). Si cambiano colonne che i guard di forma
--   dell'indirizzo lasciano passare: meta della via, piano del civico (nella
--   chiave, con un valore che non collide), sublocality dell'indirizzo.
-- ⚠️ La cancellazione dell'indirizzo di ruolo non si prova: se il tipo e'
--   obbligatorio per il ruolo, il guard degli obbligatori la rifiuta, e la
--   fixture non sceglie il tipo. Il meccanismo e' lo stesso trigger provato
--   sulla via e sul civico (8, 11).
-- ⚠️ La fixture si FABBRICA: via, civico, soggetto, ruolo e indirizzo nascono
--   qui. Dal seed si prendono solo comune, stradario generale e codice
--   postale di una via qualunque, come ancora.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- Rev 2026-12-26 (20261226-17): da SUPER_ADMIN. La storia degli indirizzi e' RISERVATA (D-VS-12): un
--   indirizzo di ruolo puo' essere di piu' aziende, e la legge solo chi non ha restrizioni.
DO $sa$ BEGIN
    PERFORM dbops.fn_pgtap_entra_come_super_admin('storico-indirizzi');
    PERFORM set_config('app.current_emittente_id', '', true);
END $sa$;
-- I builder del soggetto e del ruolo aprono e richiudono da se' la finestra
-- dei differiti.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(17);

-- ============================================================
-- 1-4. La struttura: nessuna colonna, il registro
-- ============================================================
SELECT hasnt_column('anagrafiche', 'indirizzi', 'storicizza',
    '1) anagrafiche.indirizzi non ha la colonna storicizza');
SELECT hasnt_column('anagrafiche', 'indirizzi_dettaglio', 'storicizza',
    '2) anagrafiche.indirizzi_dettaglio non ha la colonna storicizza');
SELECT hasnt_column('config', 'stradario', 'storicizza',
    '3) config.stradario non ha la colonna storicizza');

SELECT is(
    (SELECT count(*)::integer
       FROM config.storico_set_storicizza
      WHERE table_name IN ('anagrafiche.indirizzi', 'anagrafiche.indirizzi_dettaglio', 'config.stradario')
        AND classe = 'C'),
    3,
    '4) le tre tabelle sono nel registro dello storico, classe C (continuo)');

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _f ON COMMIT DROP AS
SELECT NULL::integer AS via_id,
       NULL::bigint  AS civico_id,
       NULL::uuid    AS soggetto_id,
       NULL::bigint  AS ruolo_id,
       NULL::bigint  AS indirizzo_id;

-- La via: su uno stradario generale nuovo (comune, via generale e CAP sono
-- una chiave unica).
-- Toponimo e via generale come in maintenance/test-bump-toponomastica-v1.
ALTER TABLE _f ADD COLUMN topo_id integer, ADD COLUMN sg_id integer;

WITH ins AS (
    INSERT INTO config.toponomastica (descrizione, stato_id, attivo)
    VALUES ('PGTAP STORICO ' || to_char(clock_timestamp(), 'YYYYMMDDHH24MISSUS'),
            (SELECT id FROM config.stati ORDER BY id LIMIT 1), true)
    RETURNING id
)
UPDATE _f SET topo_id = (SELECT id FROM ins);

WITH ins AS (
    INSERT INTO config.stradario_generale (toponomastica_id, descrizione, descrizione_breve)
    SELECT f.topo_id, 'PGTAP STRADA STORICO', 'PGTAPSTOR'
      FROM _f f
    RETURNING id
)
UPDATE _f SET sg_id = (SELECT id FROM ins);

WITH ancora AS (
    SELECT s.comune_id, s.codice_postale_id
      FROM config.stradario s
     ORDER BY s.id
     LIMIT 1
), ins AS (
    INSERT INTO config.stradario (comune_id, stradario_generale_id, codice_postale_id)
    SELECT a.comune_id, f.sg_id, a.codice_postale_id
      FROM ancora a CROSS JOIN _f f
    RETURNING id
)
UPDATE _f SET via_id = (SELECT id FROM ins);

-- Il civico: dal building block del dominio, come un indirizzo vero.
UPDATE _f SET civico_id = dbops.fn_pgtap_crea_indirizzo_dettaglio('pgTAPstor');

-- Il soggetto e il ruolo cliente, coi loro indirizzi obbligatori.
UPDATE _f SET soggetto_id = dbops.fn_pgtap_crea_soggetto_pg('pgTAP storico indirizzi', 3,
                                                           script.fn_stato_id_da_iso2('IT'));
UPDATE _f SET ruolo_id = dbops.fn_pgtap_crea_soggetto_ruolo(soggetto_id, 'CL',
                                                            script.fn_stato_id_da_iso2('IT'));

-- L'indirizzo del ruolo: quello che il builder ha scritto, se il ruolo ne
-- pretende; altrimenti uno nuovo dalla madre, del primo tipo che il picker
-- del ruolo propone, nella forma libera che il guard pretende per l'Italia.
DO $fx$
DECLARE
    v_ruolo  bigint;
    v_tipo   integer;
    v_it     integer := script.fn_stato_id_da_iso2('IT');
    f        record;
BEGIN
    SELECT ruolo_id INTO v_ruolo FROM _f;

    IF NOT EXISTS (SELECT 1 FROM anagrafiche.indirizzi i WHERE i.soggetto_ruolo_id = v_ruolo) THEN
        SELECT p.tipo_indirizzo_id INTO v_tipo
          FROM anagrafiche.fn_tipi_indirizzo_proponibili_ruolo(v_ruolo, NULL) p
         WHERE p.ammesso
         ORDER BY p.tipo_indirizzo_id
         LIMIT 1;
        SELECT * INTO f FROM dbops.fn_pgtap_indirizzo_libero_forma(v_it);
        IF v_tipo IS NOT NULL THEN
            PERFORM anagrafiche.fn_crea_indirizzi_ruolo(
                v_ruolo,
                jsonb_build_array(jsonb_strip_nulls(jsonb_build_object(
                    'tipo_indirizzo_id', v_tipo,
                    'indirizzo_libero',  'Via pgTAP storico 1',
                    'stato_id',          v_it,
                    'comune_id',         f.comune_id,
                    'codice_postale_id', f.codice_postale_id,
                    'locality',          f.locality,
                    'postal_code',       f.postal_code))));
        END IF;
    END IF;

    UPDATE _f SET indirizzo_id = (SELECT i.id
                                    FROM anagrafiche.indirizzi i
                                   WHERE i.soggetto_ruolo_id = v_ruolo
                                   ORDER BY i.id
                                   LIMIT 1);
END
$fx$;

-- Le versioni di una riga si leggono nell'ordine in cui sono nate:
-- 1 partenza, 2 modifica, 3 cancellazione.

-- ============================================================
-- 5-7. La via
-- ============================================================
SELECT ok((SELECT via_id IS NOT NULL FROM _f),
    '5) fixture: la via nuova c''e''');

UPDATE config.stradario SET meta = meta WHERE id = (SELECT via_id FROM _f);

SELECT is(
    (SELECT count(*)::integer
       FROM storico.stradario h JOIN _f ON _f.via_id = h.stradario_id
      WHERE h.origine_schema = 'config'),
    0,
    '5b) un salvataggio che non cambia niente non lascia versioni, nemmeno quella di partenza');

UPDATE config.stradario SET meta = COALESCE(meta, '{}'::jsonb) || '{"pgtap": 1}'::jsonb
 WHERE id = (SELECT via_id FROM _f);
UPDATE config.stradario SET meta = meta || '{"pgtap": 2}'::jsonb
 WHERE id = (SELECT via_id FROM _f);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.stradario h JOIN _f ON _f.via_id = h.stradario_id
      WHERE h.origine_schema = 'config'),
    '1,2,2',
    '6) due modifiche della via: la versione di partenza e due versioni');

UPDATE config.stradario SET meta = meta WHERE id = (SELECT via_id FROM _f);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.stradario h JOIN _f ON _f.via_id = h.stradario_id
      WHERE h.origine_schema = 'config'),
    '1,2,2',
    '6b) un altro salvataggio identico della via non aggiunge versioni');

DELETE FROM config.stradario WHERE id = (SELECT via_id FROM _f);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.stradario h JOIN _f ON _f.via_id = h.stradario_id
      WHERE h.origine_schema = 'config'),
    '1,2,2,3',
    '7) la cancellazione della via lascia la sua versione');

-- ============================================================
-- 8-10. Il civico
-- ============================================================
SELECT ok((SELECT civico_id IS NOT NULL FROM _f),
    '8) fixture: il civico fabbricato dal building block c''e''');

UPDATE anagrafiche.indirizzi_dettaglio SET piano = '91' WHERE id = (SELECT civico_id FROM _f);
UPDATE anagrafiche.indirizzi_dettaglio SET piano = '92' WHERE id = (SELECT civico_id FROM _f);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.indirizzi_dettaglio h JOIN _f ON _f.civico_id = h.indirizzi_dettaglio_id
      WHERE h.origine_schema = 'anagrafiche'),
    '1,2,2',
    '9) due modifiche del civico: la versione di partenza e due versioni');

UPDATE anagrafiche.indirizzi_dettaglio SET civico = civico WHERE id = (SELECT civico_id FROM _f);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.indirizzi_dettaglio h JOIN _f ON _f.civico_id = h.indirizzi_dettaglio_id
      WHERE h.origine_schema = 'anagrafiche'),
    '1,2,2',
    '9b) un salvataggio identico del civico non aggiunge versioni');

DELETE FROM anagrafiche.indirizzi_dettaglio WHERE id = (SELECT civico_id FROM _f);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.indirizzi_dettaglio h JOIN _f ON _f.civico_id = h.indirizzi_dettaglio_id
      WHERE h.origine_schema = 'anagrafiche'),
    '1,2,2,3',
    '10) la cancellazione del civico dopo le modifiche lascia la sua versione');

-- ============================================================
-- 11-13. L'indirizzo di ruolo
-- ============================================================
SELECT ok((SELECT indirizzo_id IS NOT NULL FROM _f),
    '11) fixture: il ruolo cliente ha un indirizzo');

UPDATE anagrafiche.indirizzi SET sublocality = 'PGTAP 1' WHERE id = (SELECT indirizzo_id FROM _f);
UPDATE anagrafiche.indirizzi SET sublocality = 'PGTAP 2' WHERE id = (SELECT indirizzo_id FROM _f);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.indirizzi h JOIN _f ON _f.indirizzo_id = h.indirizzi_id
      WHERE h.origine_schema = 'anagrafiche'),
    '1,2,2',
    '12) due modifiche dell''indirizzo di ruolo: la versione di partenza e due versioni');

UPDATE anagrafiche.indirizzi SET tipo_indirizzo_id = tipo_indirizzo_id WHERE id = (SELECT indirizzo_id FROM _f);

SELECT is(
    (SELECT string_agg(h.tipo_operazione::text, ',' ORDER BY h.id)
       FROM storico.indirizzi h JOIN _f ON _f.indirizzo_id = h.indirizzi_id
      WHERE h.origine_schema = 'anagrafiche'),
    '1,2,2',
    '12b) un salvataggio identico dell''indirizzo non aggiunge versioni');

SELECT throws_ok(
    format('UPDATE anagrafiche.indirizzi SET storicizza = false WHERE id = %s', (SELECT indirizzo_id FROM _f)),
    '42703', NULL,
    '13) una scrittura che prova a spegnere lo storico e'' rifiutata: la colonna storicizza non c''e''');

SELECT * FROM finish();

-- Il ROLLBACK e' la garanzia: questo file non lascia niente dietro di se'.
ROLLBACK;
