-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- rev 2026-10-20 (brief-db-grammatica-unica-documenti §13.5-ter, 2d): l'ambito dei tipi d'indirizzo ammessi e' il codice della sorgente (FATTURE -> FATTURA).
-- pgTAP test per Zero ERP
-- Test: vendite.fn_snapshot_indirizzi_fattura (Fase 2.1)
--       + catena script.fn_resolve_indirizzo_documento (2.0-b)
--       + seed del task snapshot_indirizzi_lotto (2.3)
-- Piano: piano-db-satelliti-fattura.md Fase 2.4
-- ------------------------------------------------------------
-- Indice test (1..18):
--  1) Riferimenti minimi presenti (i tre tipi d'indirizzo, lo stato)
--  2) La fattura del builder e' in bozza e il cliente e' senza indirizzi
--  3) Lo slot FATT della fattura dichiara il ripiego DOMFISC
--  4) Ne' FATT ne' DOMFISC -> E_INDIRIZZO_FATTURA_MANCANTE
--  5) Solo DOMFISC: e' un cliente valido, e la fattura ha il suo indirizzo
--  6) Il ripiego sta nello slot FATT, agganciato all'indirizzo d'origine
--  7) Aggiunto il FATT generico -> updated_rows = 1
--  8) Il tipo dello slot vince sul ripiego
--  9) Shape canonico: le chiavi previste ci sono
-- 10) Layer RUOLO: origine_indirizzo_id valorizzato
-- 11) Aggiunto il FATT per istanza -> rerun aggiorna (updated_rows = 1)
-- 12) Precedenza per istanza: lo snapshot passa all'indirizzo dell'istanza
-- 13) Idempotenza: a dati invariati -> (0, 0)
-- 14) Una sola riga FATT per fattura
-- 15) Whitelist: il DOMFISC non ha una riga sua sulla fattura
-- 16) Layer SOGGETTO: CON risolto dal soggetto, origine_indirizzo_id NULL
-- 17) Seed: registry 19 + impl 19 + policy 17/18 presenti e attivi
-- 18) Posizione nello step DRAFT (skip finche' il task non e' armato)
-- ------------------------------------------------------------
-- Rev 2026-12-25 (brief-db-revisione-script, Q-S-6): la fattura la costruisce
--   dbops.fn_pgtap_crea_fattura. Prima il file cercava un billing account senza
--   indirizzi: dove non c'era (un database ricostruito) saltava tredici
--   asserzioni su sedici. Entra il ripiego DOMFISC (5, 6, 8).
--
-- PERCHE' UN SOLO BA E NON DUE ISTANZE. La precedenza per istanza si prova
-- partendo dal solo indirizzo generico e aggiungendo quello dell'istanza: se
-- l'ordine della catena fosse sbagliato, lo snapshot non cambierebbe e il 12
-- fallirebbe.
--
-- ⚠️ TRAPPOLE DI FIXTURE:
--   (a) CON non e' inseribile sul ruolo cliente: il 16 lo mette sul SOGGETTO;
--   (b) un indirizzo non normalizzato deve avere la forma che lo stato vuole
--       (guard anagrafiche.trgfn_indirizzi_guard_forma_libera): la da'
--       dbops.fn_pgtap_indirizzo_libero_forma.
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

SELECT plan(18);

-- ============================================================
-- Riferimenti e fixture
-- ============================================================
CREATE TEMP TABLE tmp_ti_sif AS
SELECT
  (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'FATT')    AS fatt_id,
  (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'CON')     AS con_id,
  (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'DOMFISC') AS domfisc_id,
  (SELECT id FROM config.tipi_indirizzi WHERE codice_interno = 'SEDELEG') AS sedeleg_id;

CREATE TEMP TABLE tmp_fattura_sif AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('snapshot indirizzi');

CREATE TEMP TABLE tmp_refs_sif AS
SELECT f.cliente_soggetto_ruolo_id AS soggetto_ruolo_id,
       f.istanza_utility_id,
       sr.soggetto_id,
       (SELECT st.id FROM config.stati st WHERE st.codice_iso2 = 'IT') AS stato_id
  FROM tmp_fattura_sif f
  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = f.cliente_soggetto_ruolo_id;

SELECT ok(
  (SELECT ti.fatt_id IS NOT NULL AND ti.con_id IS NOT NULL AND ti.domfisc_id IS NOT NULL
      AND r.istanza_utility_id IS NOT NULL AND r.stato_id IS NOT NULL
     FROM tmp_ti_sif ti CROSS JOIN tmp_refs_sif r),
  '1) riferimenti minimi risolti (tipi d''indirizzo, istanza, stato)'
);

-- ⚠️ Il cliente si spoglia di tutti gli indirizzi: i conteggi dei giri
--   dipendono solo da cio' che inserisce il test. Senza obbligatori
--   l'anagrafica non e' valida: la finestra dei differiti si apre qui e si
--   richiude al 5), dove il cliente torna valido col solo ripiego.
SET CONSTRAINTS ALL DEFERRED;
DELETE FROM anagrafiche.indirizzi i USING tmp_refs_sif r
 WHERE i.soggetto_ruolo_id = r.soggetto_ruolo_id;
DELETE FROM anagrafiche.indirizzi_soggetti i USING tmp_refs_sif r
 WHERE i.soggetto_id = r.soggetto_id;

SELECT is(
  (SELECT (f.stato_doc_fiscale_id = script.fn_doc_stato_iniziale_id('vendite.fatture'::regclass))::text
          || '|' || (SELECT count(*) FROM anagrafiche.indirizzi i WHERE i.soggetto_ruolo_id = r.soggetto_ruolo_id)
          || '|' || (SELECT count(*) FROM anagrafiche.indirizzi_soggetti i WHERE i.soggetto_id = r.soggetto_id)
     FROM vendite.fatture f
     JOIN tmp_fattura_sif t ON t.fattura_id = f.id
    CROSS JOIN tmp_refs_sif r),
  'true|0|0',
  '2) fattura in bozza, cliente senza indirizzi'
);

SELECT is(
  (SELECT a.ripiego_tipo_indirizzo_id
     FROM config.tipi_indirizzi_allowed a, tmp_ti_sif ti
    WHERE a.ambito = 'FATTURA' AND a.tipo_indirizzo_id = ti.fatt_id),
  (SELECT domfisc_id FROM tmp_ti_sif),
  '3) seme: lo slot FATT della fattura ripiega sul DOMFISC'
);

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    'SELECT * FROM vendite.fn_snapshot_indirizzi_fattura(%s)',
    (SELECT fattura_id FROM tmp_fattura_sif))),
  'E_INDIRIZZO_FATTURA_MANCANTE',
  '4) ne'' FATT ne'' DOMFISC -> E_INDIRIZZO_FATTURA_MANCANTE'
);

-- ============================================================
-- 5-6) Il solo domicilio fiscale: l'anagrafica lo accetta al posto della
--   fatturazione, e la fattura anche.
-- ============================================================
INSERT INTO anagrafiche.indirizzi (
  soggetto_ruolo_id, tipo_indirizzo_id, istanza_utility_id,
  indirizzo_libero, stato_id, comune_id, codice_postale_id, locality, postal_code
)
SELECT r.soggetto_ruolo_id, ti.domfisc_id, NULL,
       'Via Domicilio pgTAP 3', r.stato_id, (dbops.fn_pgtap_indirizzo_libero_forma(r.stato_id)).*
  FROM tmp_refs_sif r CROSS JOIN tmp_ti_sif ti;

-- Il ruolo ha di nuovo un obbligatorio, il ripiego; il soggetto, una societa',
-- riprende la sua sede legale. I guard degli obbligatori giudicano qui.
INSERT INTO anagrafiche.indirizzi_soggetti (
  soggetto_id, tipo_indirizzo_id,
  indirizzo_libero, stato_id, comune_id, codice_postale_id, locality, postal_code
)
SELECT r.soggetto_id, ti.sedeleg_id,
       'Via Sede pgTAP 5', r.stato_id, (dbops.fn_pgtap_indirizzo_libero_forma(r.stato_id)).*
  FROM tmp_refs_sif r CROSS JOIN tmp_ti_sif ti;
SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE tmp_run1_sif AS
SELECT s.inserted_rows || '/' || s.updated_rows AS esito
  FROM tmp_fattura_sif f
 CROSS JOIN LATERAL vendite.fn_snapshot_indirizzi_fattura(f.fattura_id) s;

SELECT is((SELECT esito FROM tmp_run1_sif), '1/0',
          '5) solo DOMFISC: cliente valido, 1 riga inserita');

SELECT is(
    (SELECT (fi.snapshot ->> 'via') || '|' || (o.tipo_indirizzo_id = ti.domfisc_id)::text
       FROM vendite.fatture_indirizzi fi
       JOIN anagrafiche.indirizzi o ON o.id = fi.origine_indirizzo_id,
            tmp_fattura_sif f, tmp_ti_sif ti
      WHERE fi.fattura_id = f.fattura_id AND fi.tipo_indirizzo_id = ti.fatt_id),
    'Via Domicilio pgTAP 3|true',
    '6) il ripiego e'' scritto nello slot FATT, con la sua origine');

-- ============================================================
-- 7-10) Indirizzo FATT GENERICO: il tipo dello slot vince sul ripiego.
-- ============================================================
INSERT INTO anagrafiche.indirizzi (
  soggetto_ruolo_id, tipo_indirizzo_id, istanza_utility_id,
  indirizzo_libero, stato_id, comune_id, codice_postale_id, locality, postal_code
)
SELECT r.soggetto_ruolo_id, ti.fatt_id, NULL,
       'Via Generica pgTAP 1', r.stato_id, (dbops.fn_pgtap_indirizzo_libero_forma(r.stato_id)).*
  FROM tmp_refs_sif r CROSS JOIN tmp_ti_sif ti;

CREATE TEMP TABLE tmp_run2_sif AS
SELECT s.inserted_rows || '/' || s.updated_rows AS esito
  FROM tmp_fattura_sif f
 CROSS JOIN LATERAL vendite.fn_snapshot_indirizzi_fattura(f.fattura_id) s;

SELECT is((SELECT esito FROM tmp_run2_sif), '0/1',
          '7) secondo giro: 1 riga aggiornata');

SELECT is(
    (SELECT fi.snapshot ->> 'via'
       FROM vendite.fatture_indirizzi fi, tmp_fattura_sif f, tmp_ti_sif ti
      WHERE fi.fattura_id = f.fattura_id AND fi.tipo_indirizzo_id = ti.fatt_id),
    'Via Generica pgTAP 1',
    '8) il tipo dello slot vince sul ripiego');

SELECT ok(
    (SELECT fi.snapshot ?& ARRAY['intestazione','via','display']
       FROM vendite.fatture_indirizzi fi, tmp_fattura_sif f, tmp_ti_sif ti
      WHERE fi.fattura_id = f.fattura_id AND fi.tipo_indirizzo_id = ti.fatt_id),
    '9) shape canonico: intestazione + via + display presenti');

SELECT ok(
    (SELECT fi.origine_indirizzo_id IS NOT NULL
        AND fi.origine_soggetto_ruolo_id IS NOT NULL
       FROM vendite.fatture_indirizzi fi, tmp_fattura_sif f, tmp_ti_sif ti
      WHERE fi.fattura_id = f.fattura_id AND fi.tipo_indirizzo_id = ti.fatt_id),
    '10) layer RUOLO: origine_indirizzo_id valorizzato');

-- ============================================================
-- 11-12) Indirizzo FATT DELL'ISTANZA del BA: deve scavalcare il generico.
-- ============================================================
INSERT INTO anagrafiche.indirizzi (
  soggetto_ruolo_id, tipo_indirizzo_id, istanza_utility_id,
  indirizzo_libero, stato_id, comune_id, codice_postale_id, locality, postal_code
)
SELECT r.soggetto_ruolo_id, ti.fatt_id, r.istanza_utility_id,
       'Via Istanza pgTAP 2', r.stato_id, (dbops.fn_pgtap_indirizzo_libero_forma(r.stato_id)).*
  FROM tmp_refs_sif r CROSS JOIN tmp_ti_sif ti;

CREATE TEMP TABLE tmp_run3_sif AS
SELECT s.inserted_rows || '/' || s.updated_rows AS esito
  FROM tmp_fattura_sif f
 CROSS JOIN LATERAL vendite.fn_snapshot_indirizzi_fattura(f.fattura_id) s;

SELECT is((SELECT esito FROM tmp_run3_sif), '0/1',
          '11) terzo giro: nessun inserimento, 1 aggiornamento');

SELECT is(
    (SELECT fi.snapshot ->> 'via'
       FROM vendite.fatture_indirizzi fi, tmp_fattura_sif f, tmp_ti_sif ti
      WHERE fi.fattura_id = f.fattura_id AND fi.tipo_indirizzo_id = ti.fatt_id),
    'Via Istanza pgTAP 2',
    '12) precedenza per istanza: vince l''indirizzo dell''istanza del BA');

-- ============================================================
-- 13-14) Idempotenza: a dati invariati non tocca nulla.
-- ============================================================
CREATE TEMP TABLE tmp_run4_sif AS
SELECT s.inserted_rows || '/' || s.updated_rows AS esito
  FROM tmp_fattura_sif f
 CROSS JOIN LATERAL vendite.fn_snapshot_indirizzi_fattura(f.fattura_id) s;

SELECT is((SELECT esito FROM tmp_run4_sif), '0/0',
          '13) idempotenza: a dati invariati -> (0,0)');

SELECT is(
    (SELECT count(*)::int
       FROM vendite.fatture_indirizzi fi, tmp_fattura_sif f, tmp_ti_sif ti
      WHERE fi.fattura_id = f.fattura_id AND fi.tipo_indirizzo_id = ti.fatt_id),
    1,
    '14) una sola riga FATT per fattura');

-- ============================================================
-- 15) Whitelist: il DOMFISC sta sul ruolo dal 5), ma non e' uno slot
--     della fattura.
-- 16) Layer SOGGETTO: CON non puo' stare sul ruolo cliente, quindi arriva
--     dal soggetto. origine_indirizzo_id NULL con origine_soggetto_ruolo_id
--     valorizzato distingue «derivato dal soggetto» da un digitato a mano.
-- ============================================================
INSERT INTO anagrafiche.indirizzi_soggetti (
  soggetto_id, tipo_indirizzo_id,
  indirizzo_libero, stato_id, comune_id, codice_postale_id, locality, postal_code
)
SELECT r.soggetto_id, ti.con_id,
       'Via Consegna Soggetto pgTAP 4', r.stato_id, (dbops.fn_pgtap_indirizzo_libero_forma(r.stato_id)).*
  FROM tmp_refs_sif r CROSS JOIN tmp_ti_sif ti;

CREATE TEMP TABLE tmp_run5_sif AS
SELECT s.inserted_rows || '/' || s.updated_rows AS esito
  FROM tmp_fattura_sif f
 CROSS JOIN LATERAL vendite.fn_snapshot_indirizzi_fattura(f.fattura_id) s;

SELECT is(
    (SELECT count(*)::int
       FROM vendite.fatture_indirizzi fi, tmp_fattura_sif f, tmp_ti_sif ti
      WHERE fi.fattura_id = f.fattura_id AND fi.tipo_indirizzo_id = ti.domfisc_id),
    0,
    '15) whitelist: DOMFISC non ha una riga sua sulla fattura');

SELECT is(
    (SELECT (fi.snapshot ->> 'via') || '|' ||
            (fi.origine_indirizzo_id IS NULL)::text || '|' ||
            (fi.origine_soggetto_ruolo_id IS NOT NULL)::text
       FROM vendite.fatture_indirizzi fi, tmp_fattura_sif f, tmp_ti_sif ti
      WHERE fi.fattura_id = f.fattura_id AND fi.tipo_indirizzo_id = ti.con_id),
    'Via Consegna Soggetto pgTAP 4|true|true',
    '16) layer SOGGETTO: snapshot scritto, origine_indirizzo_id NULL');

-- ============================================================
-- 17) Seed del task (2.3, parte inerte).
-- ============================================================
SELECT is(
  (SELECT count(*)::int
     FROM dbops.pipeline_task_registry r
     JOIN dbops.pipeline_task_registry_impl i ON i.task_registry_id = r.id
    WHERE r.task_code = 'snapshot_indirizzi_lotto'
      AND r.attivo IS TRUE AND i.attivo IS TRUE
      AND i.handler_code = 'snapshot_indirizzi_lotto_default')
  +
  (SELECT count(*)::int
     FROM vendite.fatturazione_pipeline_task_policy p
    WHERE p.task_code = 'snapshot_indirizzi_lotto'
      AND p.pipeline_id IN (1, 8) AND p.attivo IS TRUE),
  3,
  '17) seed: registry+impl (1) e policy sulle due corsie DRAFT (2)'
);

-- ============================================================
-- 18) Posizione nello step DRAFT. L'armamento e' deliberatamente rinviato
--     (dipende dalla registrazione del task lato BE): finche' il task non e'
--     nei processi, il test si salta invece di fallire. Si accende da solo.
-- ============================================================
SELECT CASE WHEN NOT EXISTS (
         SELECT 1 FROM vendite.fatturazione_pipeline p
          WHERE p.id IN (1, 8)
            AND p.processi @> '[{"task":"snapshot_indirizzi_lotto"}]'::jsonb)
  THEN skip('task non ancora armato nei processi dello step DRAFT (2.3 parte 2)', 1)
  ELSE is(
    (SELECT count(*)::int FROM vendite.fatturazione_pipeline p
      WHERE p.id IN (1, 8)
        AND (SELECT ord FROM jsonb_array_elements(p.processi)
                          WITH ORDINALITY t(el, ord)
              WHERE el ->> 'task' = 'snapshot_indirizzi_lotto')
          > (SELECT ord FROM jsonb_array_elements(p.processi)
                          WITH ORDINALITY t(el, ord)
              WHERE el ->> 'task' = 'generate_fatture_righe')),
    2,
    '18) posizione: snapshot_indirizzi_lotto dopo generate_fatture_righe su entrambe le corsie')
END;

SELECT * FROM finish();
ROLLBACK;
