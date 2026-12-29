-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: Simmetria L3 guard_pending su vendite.contratti_righe
--       Migrations: 20260518-01, 20260518-02, 20260601-02, 20260601-03
--       (20260601: guard generalizzato in script.trgfn_righe_guard_pending;
--        la funzione dedicata vendite.trgfn_contratti_righe_guard_pending
--        e' stata droppata, il trigger ripuntato al generico.)
--
-- Indice test (plan 12):
--   Struttura:
--   1)  Colonne stato_approvazione_prezzo e pratica_approvazione_prezzo_id
--       presenti su contratti_righe
--   2)  Trigger trg_contratti_righe_a10_guard_pending_upd usa il generico
--       script.trgfn_righe_guard_pending
--   3)  Trigger trg_contratti_righe_a10_guard_pending_upd presente
--
--   Comportamento guard (ogni scrittura ammessa si rilegge: un UPDATE su zero
--   righe sarebbe verde a vuoto):
--   4)  Riga stato=NULL → UPDATE prezzo_unitario OK (guard non attivo)
--   5)  Riga PENDING → UPDATE prezzo_unitario → raise E_RIGA_PREZZO_PENDENTE
--   6)  Riga PENDING → UPDATE stato_approvazione_prezzo PENDING→APPROVED → OK
--   7)  Riga PENDING → UPDATE pratica_approvazione_prezzo_id → OK
--   8)  Riga PENDING → UPDATE meta → OK
--   4b, 5b, 6b, 8b) il valore riletto dopo la scrittura (o il rifiuto)
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»):
--   contratto, articolo e riga nascono dai builder; prima, senza un billing account
--   nel database, i test 4-8 saltavano.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione. IMMEDIATE li riporta a scattare a fine
--   di ogni istruzione. In testa e non in coda: in coda scatterebbero dopo il
--   cleanup, su righe ormai cancellate.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: questo test gira come gira l'applicazione (ruolo
-- OPERATORE + RLS attiva), non come owner. Senza, con FORCE ROW LEVEL
-- SECURITY disattivo l'owner salta la RLS e il test non la esercita mai.
-- Brief: brief-db-pgtap-runner-rls-baseline §8.
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

-- ============================================================
-- Setup fixture
-- ============================================================

-- Una riga AGGIUNTA su un contratto in bozza: prezzo, quantita' ed erogazione sono
--   quelli che la tabella pretende; l'articolo e' del test, non gestito a magazzino.
CREATE TEMP TABLE tmp_pnd_cnt AS
SELECT c.contratto_id FROM dbops.fn_pgtap_crea_contratto('guard pending') c;

CREATE TEMP TABLE tmp_pnd_riga AS
WITH ins AS (
    INSERT INTO vendite.contratti_righe(
        contratto_id, articolo_id, tipo_eccezione, prezzo_unitario, qta_operativa,
        tipo_erogazione)
    SELECT c.contratto_id, dbops.fn_pgtap_crea_articolo('PGTAP-PND-ART', false),
           'AGGIUNTA', 100.00, 1.00, 'UNA_TANTUM'
      FROM tmp_pnd_cnt c
    RETURNING id
)
SELECT id FROM ins;

-- ============================================================
SELECT plan(12);
-- ============================================================

-- ============================================================
-- 1) Colonne stato_approvazione_prezzo e pratica_approvazione_prezzo_id presenti
-- ============================================================
SELECT ok(
    (SELECT COUNT(*) = 2
       FROM information_schema.columns
      WHERE table_schema = 'vendite'
        AND table_name   = 'contratti_righe'
        AND column_name  IN ('stato_approvazione_prezzo', 'pratica_approvazione_prezzo_id')),
    '1) Colonne stato_approvazione_prezzo e pratica_approvazione_prezzo_id presenti'
);

-- ============================================================
-- 2) Trigger guard_pending ripuntato al generico script.trgfn_righe_guard_pending
--    (la funzione dedicata vendite.trgfn_contratti_righe_guard_pending e' droppata)
-- ============================================================
SELECT ok(
    EXISTS (
        SELECT 1
          FROM pg_trigger t
          JOIN pg_class  c ON c.oid = t.tgrelid
          JOIN pg_namespace n ON n.oid = c.relnamespace
          JOIN pg_proc   p ON p.oid = t.tgfoid
          JOIN pg_namespace pn ON pn.oid = p.pronamespace
         WHERE n.nspname  = 'vendite'
           AND c.relname  = 'contratti_righe'
           AND t.tgname   = 'trg_contratti_righe_a10_guard_pending_upd'
           AND pn.nspname = 'script'
           AND p.proname  = 'trgfn_righe_guard_pending'
    ),
    '2) Trigger guard_pending usa il generico script.trgfn_righe_guard_pending'
);

-- ============================================================
-- 3) Trigger trg_contratti_righe_a10_guard_pending_upd presente
-- ============================================================
SELECT ok(
    EXISTS (
        SELECT 1
          FROM pg_trigger t
          JOIN pg_class c ON c.oid = t.tgrelid
          JOIN pg_namespace n ON n.oid = c.relnamespace
         WHERE n.nspname = 'vendite'
           AND c.relname = 'contratti_righe'
           AND t.tgname  = 'trg_contratti_righe_a10_guard_pending_upd'
           AND NOT t.tgisinternal
    ),
    '3) Trigger trg_contratti_righe_a10_guard_pending_upd presente'
);

-- ============================================================
-- 4) Riga stato=NULL → UPDATE prezzo_unitario OK
-- ============================================================
SELECT lives_ok(
    format('UPDATE vendite.contratti_righe SET prezzo_unitario = 200.00 WHERE id = %s',
           (SELECT id FROM tmp_pnd_riga)),
    '4) Riga stato=NULL → UPDATE prezzo_unitario OK (guard non attivo)'
);
SELECT is(
    (SELECT format('%s|%s', r.prezzo_unitario = 200, r.stato_approvazione_prezzo IS NULL)
       FROM vendite.contratti_righe r WHERE r.id = (SELECT id FROM tmp_pnd_riga)),
    't|t',
    '4b) il prezzo e'' cambiato, su una riga senza stato di approvazione'
);

-- ============================================================
-- 5) Riga PENDING → UPDATE prezzo_unitario → E_RIGA_PREZZO_PENDENTE
-- ============================================================
UPDATE vendite.contratti_righe
   SET stato_approvazione_prezzo = 'PENDING'::config.stato_approvazione_prezzo
 WHERE id = (SELECT id FROM tmp_pnd_riga);

SELECT is(
    dbops.fn_pgtap_codice_errore(
        format('UPDATE vendite.contratti_righe SET prezzo_unitario = 999.00 WHERE id = %s',
               (SELECT id FROM tmp_pnd_riga))),
    'E_RIGA_PREZZO_PENDENTE',
    '5) Riga PENDING → UPDATE prezzo_unitario → E_RIGA_PREZZO_PENDENTE'
);
SELECT is(
    (SELECT format('%s|%s', r.prezzo_unitario = 200, r.stato_approvazione_prezzo)
       FROM vendite.contratti_righe r WHERE r.id = (SELECT id FROM tmp_pnd_riga)),
    't|PENDING',
    '5b) la riga e'' in attesa e il prezzo e'' rimasto quello di prima'
);

-- ============================================================
-- 6) Riga PENDING → UPDATE stato PENDING→APPROVED → OK (transizione workflow)
-- ============================================================
SELECT lives_ok(
    format('UPDATE vendite.contratti_righe
               SET stato_approvazione_prezzo = ''APPROVED''::config.stato_approvazione_prezzo
             WHERE id = %s', (SELECT id FROM tmp_pnd_riga)),
    '6) Riga PENDING → UPDATE stato→APPROVED OK (transizione workflow)'
);
SELECT is(
    (SELECT r.stato_approvazione_prezzo::text
       FROM vendite.contratti_righe r WHERE r.id = (SELECT id FROM tmp_pnd_riga)),
    'APPROVED',
    '6b) la riga e'' approvata'
);

-- ============================================================
-- 7) Riga PENDING → UPDATE pratica_approvazione_prezzo_id → OK
--    Dopo il 6 la riga e' APPROVED: torna in attesa.
-- ============================================================
UPDATE vendite.contratti_righe
   SET stato_approvazione_prezzo = 'PENDING'::config.stato_approvazione_prezzo
 WHERE id = (SELECT id FROM tmp_pnd_riga);

SELECT lives_ok(
    format('UPDATE vendite.contratti_righe SET pratica_approvazione_prezzo_id = NULL WHERE id = %s',
           (SELECT id FROM tmp_pnd_riga)),
    '7) Riga PENDING → UPDATE pratica_id OK (allowlist)'
);

-- ============================================================
-- 8) Riga PENDING → UPDATE meta → OK
-- ============================================================
SELECT lives_ok(
    format('UPDATE vendite.contratti_righe SET meta = ''{"note": "test pgtap"}''::jsonb WHERE id = %s',
           (SELECT id FROM tmp_pnd_riga)),
    '8) Riga PENDING → UPDATE meta OK (allowlist)'
);
SELECT is(
    (SELECT format('%s|%s', r.stato_approvazione_prezzo, r.meta ->> 'note')
       FROM vendite.contratti_righe r WHERE r.id = (SELECT id FROM tmp_pnd_riga)),
    'PENDING|test pgtap',
    '8b) la nota e'' scritta e la riga e'' ancora in attesa'
);

SELECT * FROM finish();
ROLLBACK;
