-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il ruolo acceso e il ruolo che si sceglie per il nuovo
--       (anagrafiche.vw_soggetti_ruoli_stato), e il legame col conto che
--       nasce su un ruolo acceso (anagrafiche.trgfn_conti_legami_guard_ruolo_acceso).
-- Oggetti: anagrafiche.vw_soggetti_ruoli_stato,
--   anagrafiche.trgfn_conti_legami_guard_ruolo_acceso,
--   anagrafiche.soggetti_ruoli_conti_bancari (20261128-34, -35).
-- Riferimento: brief-db-revisione-anagrafiche §28 (Q-BE-1, D-T12-6, D-QBE1-1 … -4).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - una riga per ogni ruolo;
--   - ogni specializzazione con una riga per ruolo (guard di ruolo e vincolo
--     unico sul solo soggetto_ruolo_id) e' nella vista;
--   - acceso = il tipo non ha specializzazione, oppure la sua riga c'e' ed e'
--     accesa; il gestore, senza interruttore, e' acceso se la riga c'e';
--   - ritirato = la specializzazione ha una data di ritiro raggiunta (oggi il
--     solo emittente); utilizzabile = acceso e non ritirato;
--   - un legame del ruolo col conto nasce su un ruolo acceso
--     (E_CONTO_LEGAME_RUOLO_SPENTO), anche ritirato; un ruolo spento dopo resta
--     sui suoi legami.
--
-- Elenco test (plan 22):
--    1) la vista c'e'
--    2) ... con security_invoker
--    3) le specializzazioni con una riga per ruolo esistono (controprova di 4)
--    4) ... e la vista le legge tutte
--    5) ogni ruolo ha una e una sola riga nella vista
--    6) un ruolo senza specializzazione (VE) e' acceso e si sceglie
--    7) il ruolo cliente (piu' righe per ruolo) non ha specializzazione: acceso
--    8) un ruolo VT senza la riga del vettore non e' acceso
--    9) un vettore acceso: acceso e utilizzabile
--   10) un vettore spento: ne' acceso ne' utilizzabile
--   11) il gestore e' acceso (la riga c'e')
--   12) un'azienda ritirata oggi: accesa, ritirata, non utilizzabile
--   13) un'azienda col ritiro futuro: accesa e utilizzabile
--   14) il guard e' montato BEFORE INSERT, e solo INSERT
--   15) il legame su un vettore spento -> E_CONTO_LEGAME_RUOLO_SPENTO
--   16) il legame su un ruolo VT senza vettore -> E_CONTO_LEGAME_RUOLO_SPENTO
--   17) il legame su un vettore acceso nasce
--   18) il legame su un ruolo senza specializzazione nasce
--   19) il legame su un'azienda ritirata nasce: conta l'acceso, non il ritiro
--   20) il vettore col legame si spegne: nessun verso opposto
--   21) ... e il legame resta modificabile
--   22) il ruolo spento con il legame: la vista lo dice spento
--
-- ⚠️ Prova in transazione (scripts/prova_changeset.py): i CSV di 80_data non
--   si caricano, e 15-16 (la frase del codice nuovo) sono rossi per
--   costruzione. Verdi dopo l'apply.
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre dbops.fn_pgtap_crea_mondo_cliente
--   (azienda e operatore propri).
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(22);

-- ============================================================
-- 1-5) La forma
-- ============================================================
SELECT has_view('anagrafiche', 'vw_soggetti_ruoli_stato',
    '1) anagrafiche.vw_soggetti_ruoli_stato c''e''');

SELECT ok(
    COALESCE((SELECT 'security_invoker=true' = ANY (c.reloptions)
                FROM pg_class c
               WHERE c.oid = 'anagrafiche.vw_soggetti_ruoli_stato'::regclass), false),
    '2) ... con security_invoker');

-- Le specializzazioni con una riga per ruolo: una tabella con un guard di ruolo
-- (la sua trigger function delega a script.fn_guard_soggetto_ruolo) e un
-- vincolo unico sul solo soggetto_ruolo_id, senza predicato. Per OID, mai per nome.
CREATE TEMP TABLE _spec AS
SELECT DISTINCT t.tgrelid AS rel
  FROM pg_trigger t
  JOIN pg_proc p ON p.oid = t.tgfoid
 WHERE NOT t.tgisinternal
   AND p.prosrc ~ 'script\.fn_guard_soggetto_ruolo'
   AND EXISTS (SELECT 1
                 FROM pg_index i
                 JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = i.indkey[0]
                WHERE i.indrelid = t.tgrelid
                  AND i.indisunique
                  AND i.indnkeyatts = 1
                  AND i.indpred IS NULL
                  AND a.attname = 'soggetto_ruolo_id');

SELECT ok(
    (SELECT count(*) FROM _spec) > 0,
    '3) le specializzazioni con una riga per ruolo esistono (controprova di 4)');

SELECT is_empty(
    $$SELECT s.rel FROM _spec s
      EXCEPT
      SELECT d.refobjid
        FROM pg_rewrite r
        JOIN pg_depend d ON d.classid = 'pg_rewrite'::regclass AND d.objid = r.oid
       WHERE r.ev_class   = 'anagrafiche.vw_soggetti_ruoli_stato'::regclass
         AND d.refclassid = 'pg_class'::regclass$$,
    '4) la vista legge ogni specializzazione con una riga per ruolo');

SELECT is_empty(
    $$SELECT sr.id
        FROM anagrafiche.soggetti_ruoli sr
        LEFT JOIN anagrafiche.vw_soggetti_ruoli_stato v ON v.soggetto_ruolo_id = sr.id
       GROUP BY sr.id
      HAVING count(v.soggetto_ruolo_id) <> 1$$,
    '5) ogni ruolo ha una e una sola riga nella vista');

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE _m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('ruolo acceso Q-BE-1');

CREATE TEMP TABLE _s AS
SELECT dbops.fn_pgtap_crea_soggetto_ruolo(
           dbops.fn_pgtap_crea_soggetto_pg('Venditore pgTAP QBE1'), 'VE')      AS ve_sr,
       dbops.fn_pgtap_crea_soggetto_ruolo(
           dbops.fn_pgtap_crea_soggetto_pg('Vettore nudo pgTAP QBE1'), 'VT')   AS vt_nudo_sr,
       dbops.fn_pgtap_crea_soggetto_ruolo(
           dbops.fn_pgtap_crea_soggetto_pg('Vettore acceso pgTAP QBE1'), 'VT') AS vt_on_sr,
       dbops.fn_pgtap_crea_soggetto_ruolo(
           dbops.fn_pgtap_crea_soggetto_pg('Vettore spento pgTAP QBE1'), 'VT') AS vt_off_sr;

INSERT INTO anagrafiche.vettori (soggetto_ruolo_id, descrizione)
SELECT vt_on_sr, 'Vettore acceso pgTAP QBE1' FROM _s
UNION ALL
SELECT vt_off_sr, 'Vettore spento pgTAP QBE1' FROM _s;

UPDATE anagrafiche.vettori SET attivo = false
 WHERE soggetto_ruolo_id = (SELECT vt_off_sr FROM _s);

CREATE TEMP TABLE _g AS
SELECT * FROM dbops.fn_pgtap_crea_gestore('ruolo acceso Q-BE-1');

-- Due aziende senza operatore: una ritirata oggi, una col ritiro fra 30 giorni.
CREATE TEMP TABLE _ritirata AS SELECT * FROM dbops.fn_pgtap_crea_emittente();
CREATE TEMP TABLE _futura   AS SELECT * FROM dbops.fn_pgtap_crea_emittente();

UPDATE anagrafiche.emittenti_fiscali e SET obsoleto_dal = script.fn_data_operativa()
  FROM _ritirata r WHERE e.id = r.emittente_fiscale_id;
UPDATE anagrafiche.emittenti_fiscali e SET obsoleto_dal = script.fn_data_operativa() + 30
  FROM _futura f WHERE e.id = f.emittente_fiscale_id;

-- Un conto per ogni legame del test (uso PAGAMENTO).
CREATE TEMP TABLE _banca AS
SELECT * FROM dbops.fn_pgtap_crea_filiale_bancaria('ruolo acceso Q-BE-1');

CREATE TEMP TABLE _conti AS
WITH c AS (
  INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id, attivo, storicizza)
  SELECT dbops.fn_pgtap_iban(b.bank_branch_id, 'QBE1CONTO' || n), b.bank_branch_id, true, false
    FROM _banca b CROSS JOIN generate_series(1, 6) n
  RETURNING id
)
SELECT id, row_number() OVER (ORDER BY id) AS n FROM c;

-- ============================================================
-- 6-13) La vista sui ruoli costruiti
-- ============================================================
SELECT is(
    (SELECT row(v.specializzazione, v.attivo, v.acceso, v.ritirato, v.utilizzabile)::text
       FROM anagrafiche.vw_soggetti_ruoli_stato v WHERE v.soggetto_ruolo_id = (SELECT ve_sr FROM _s)),
    row(NULL::text, NULL::boolean, true, false, true)::text,
    '6) un ruolo senza specializzazione (VE) e'' acceso e si sceglie');

SELECT is(
    (SELECT row(v.specializzazione, v.acceso)::text
       FROM anagrafiche.vw_soggetti_ruoli_stato v
      WHERE v.soggetto_ruolo_id = (SELECT cliente_soggetto_ruolo_id FROM _m)),
    row(NULL::text, true)::text,
    '7) il ruolo cliente non ha una specializzazione con una riga per ruolo: acceso');

SELECT is(
    (SELECT row(v.specializzazione, v.attivo, v.acceso, v.utilizzabile)::text
       FROM anagrafiche.vw_soggetti_ruoli_stato v WHERE v.soggetto_ruolo_id = (SELECT vt_nudo_sr FROM _s)),
    row('anagrafiche.vettori'::text, NULL::boolean, false, false)::text,
    '8) un ruolo VT senza la riga del vettore non e'' acceso');

SELECT is(
    (SELECT row(v.attivo, v.acceso, v.utilizzabile)::text
       FROM anagrafiche.vw_soggetti_ruoli_stato v WHERE v.soggetto_ruolo_id = (SELECT vt_on_sr FROM _s)),
    row(true, true, true)::text,
    '9) un vettore acceso: acceso e utilizzabile');

SELECT is(
    (SELECT row(v.attivo, v.acceso, v.utilizzabile)::text
       FROM anagrafiche.vw_soggetti_ruoli_stato v WHERE v.soggetto_ruolo_id = (SELECT vt_off_sr FROM _s)),
    row(false, false, false)::text,
    '10) un vettore spento: ne'' acceso ne'' utilizzabile');

SELECT is(
    (SELECT row(v.specializzazione, v.attivo, v.acceso)::text
       FROM anagrafiche.vw_soggetti_ruoli_stato v
       JOIN anagrafiche.gestori g ON g.soggetto_ruolo_id = v.soggetto_ruolo_id
      WHERE g.id = (SELECT gestore_id FROM _g)),
    row('anagrafiche.gestori'::text, true, true)::text,
    '11) il gestore e'' acceso: non ha interruttore, la riga c''e''');

SELECT is(
    (SELECT row(v.acceso, v.ritirato, v.utilizzabile)::text
       FROM anagrafiche.vw_soggetti_ruoli_stato v
      WHERE v.soggetto_ruolo_id = (SELECT soggetto_ruolo_id FROM _ritirata)),
    row(true, true, false)::text,
    '12) un''azienda ritirata oggi: accesa, ritirata, non si sceglie per il nuovo');

SELECT is(
    (SELECT row(v.acceso, v.ritirato, v.utilizzabile)::text
       FROM anagrafiche.vw_soggetti_ruoli_stato v
      WHERE v.soggetto_ruolo_id = (SELECT soggetto_ruolo_id FROM _futura)),
    row(true, false, true)::text,
    '13) un''azienda col ritiro futuro: accesa e utilizzabile fino a quel giorno');

-- ============================================================
-- 14-22) Il legame del ruolo col conto
-- ============================================================
-- tgtype: bit 1 ROW, bit 2 BEFORE, bit 4 INSERT, bit 16 UPDATE.
SELECT is(
    (SELECT row(t.tgtype & 2 > 0, t.tgtype & 4 > 0, t.tgtype & 16 > 0)::text
       FROM pg_trigger t
      WHERE t.tgrelid = 'anagrafiche.soggetti_ruoli_conti_bancari'::regclass
        AND t.tgfoid  = 'anagrafiche.trgfn_conti_legami_guard_ruolo_acceso'::regproc),
    row(true, true, false)::text,
    '14) il guard e'' montato BEFORE INSERT, e solo INSERT: il ruolo del legame non si cambia');

SELECT throws_like(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
          (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, storicizza)
      SELECT s.vt_off_sr, c.id, 'PAGAMENTO', false, false FROM _s s, _conti c WHERE c.n = 1$$,
    '%spento: un conto si lega solo a un ruolo acceso%',
    '15) il legame su un vettore spento -> E_CONTO_LEGAME_RUOLO_SPENTO');

SELECT throws_like(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
          (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, storicizza)
      SELECT s.vt_nudo_sr, c.id, 'PAGAMENTO', false, false FROM _s s, _conti c WHERE c.n = 2$$,
    '%spento: un conto si lega solo a un ruolo acceso%',
    '16) il legame su un ruolo VT senza vettore -> E_CONTO_LEGAME_RUOLO_SPENTO');

SELECT lives_ok(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
          (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, storicizza)
      SELECT s.vt_on_sr, c.id, 'PAGAMENTO', false, false FROM _s s, _conti c WHERE c.n = 3$$,
    '17) il legame su un vettore acceso nasce');

SELECT lives_ok(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
          (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, storicizza)
      SELECT s.ve_sr, c.id, 'PAGAMENTO', false, false FROM _s s, _conti c WHERE c.n = 4$$,
    '18) il legame su un ruolo senza specializzazione nasce');

SELECT lives_ok(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
          (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, storicizza)
      SELECT r.soggetto_ruolo_id, c.id, 'PAGAMENTO', false, false FROM _ritirata r, _conti c WHERE c.n = 5$$,
    '19) il legame su un''azienda ritirata nasce: conta l''acceso, non il ritiro');

SELECT lives_ok(
    $$UPDATE anagrafiche.vettori SET attivo = false
       WHERE soggetto_ruolo_id = (SELECT vt_on_sr FROM _s)$$,
    '20) il vettore col legame si spegne: nessun verso opposto');

SELECT lives_ok(
    $$UPDATE anagrafiche.soggetti_ruoli_conti_bancari l SET bloccato = true
        FROM _s s WHERE l.soggetto_ruolo_id = s.vt_on_sr$$,
    '21) ... e il legame del ruolo spento resta modificabile');

SELECT is(
    (SELECT v.acceso FROM anagrafiche.vw_soggetti_ruoli_stato v
      WHERE v.soggetto_ruolo_id = (SELECT vt_on_sr FROM _s)),
    false,
    '22) il ruolo spento col legame: la vista lo dice spento');

SELECT * FROM finish();
ROLLBACK;
