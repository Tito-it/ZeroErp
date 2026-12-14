-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Test: il motivo del fondo fattura lo dice il guard, prima del CHECK
--       vendite.trgfn_fondi_source_guard_motivo, montato BEFORE INSERT OR
--       UPDATE OF origine, stato, motivo su vendite.fatture_fondi_fattura_source.
--       Brief: brief-db-codici-errore-doppioni-e-orfani §6.3 (giro C).
--
-- La regola: origine MANUALE oppure stato ANNULLATO vogliono un motivo, e un
-- motivo di soli spazi non conta. Senza, E_FONDO_MOTIVO_OBBLIGATORIO col campo
-- motivo (P0001), non il 23514 di chk_fondi_source_motivo_obbligatorio, che
-- resta come rete.
--
-- ⚠️ Si asserisce la FRASE e non lo SQLSTATE: su questa tabella altri guard
--    BEFORE (importo, transizione) sollevano P0001, e un throws_ok sul solo
--    codice sarebbe verde anche se parlasse uno di loro.
-- ⚠️ Gli UPDATE cambiano stato e motivo in UN'istruzione sola: due UPDATE
--    separati sarebbero verdi anche con un guard che rilegge la riga.
-- ------------------------------------------------------------
-- Indice test
--  1) Riferimenti minimi presenti
--  2) Montaggio: BEFORE INSERT OR UPDATE OF origine, stato, motivo, per riga
--  3) Ordine: parla dopo il guard di transizione
--  4) Il CHECK chk_fondi_source_motivo_obbligatorio resta, come rete
--  5) INSERT MANUALE senza motivo: E_FONDO_MOTIVO_OBBLIGATORIO
--  6) INSERT MANUALE con motivo di soli spazi: E_FONDO_MOTIVO_OBBLIGATORIO
--  7) Il campo dell'errore e' motivo (canale COLUMN)
--  8) INSERT MANUALE con motivo: passa
--  9) INSERT AUTOMATICA DISPONIBILE senza motivo: passa (la ragione e' la regola)
-- 10) UPDATE a ANNULLATO senza motivo: E_FONDO_MOTIVO_OBBLIGATORIO
-- 11) UPDATE a ANNULLATO col motivo, nella stessa istruzione: passa
-- 12) UPDATE del solo motivo a spazi su un ANNULLATO: E_FONDO_MOTIVO_OBBLIGATORIO
-- 13) Nascita ANNULLATO senza motivo: parla la transizione, non il motivo
-- ------------------------------------------------------------
BEGIN;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

-- Il mondo PRIMA del contesto; poi il test gira come l'applicazione
-- (OPERATORE + RLS attiva), sull'operatore del mondo.
CREATE TEMP TABLE tmp_mondo_fgm AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('fondi_guard_motivo');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM tmp_mondo_fgm)); END $ctx$;

SELECT plan(13);

-- ============================================================
-- 0) Riferimenti
-- ============================================================
CREATE TEMP TABLE tmp_refs_fgm AS
SELECT m.billing_account_id,
  m.utility_id,
  (SELECT id FROM config.tipi_doc_fiscale WHERE attivo IS TRUE ORDER BY id LIMIT 1) AS tipo_doc_fiscale_id,
  (SELECT id FROM config.valute ORDER BY id LIMIT 1) AS valuta_id,
  (SELECT id FROM vendite.tipi_fondi_fattura WHERE attivo IS TRUE AND codice_interno = 'F_F_ADD_ACC' ORDER BY id LIMIT 1) AS tipo_fondo_id,
  m.emittente_soggetto_ruolo_id
FROM tmp_mondo_fgm m;

-- La sorgente: definitiva, a minimo, totale positivo. Il fondo automatico di
-- 10 ne rispetta segno e valore assoluto, cosi' il guard d'importo tace.
CREATE TEMP TABLE tmp_src_fgm AS
SELECT f.fattura_id AS id
  FROM dbops.fn_pgtap_crea_fattura(
         'fondi_guard_motivo', 'DEFINITIVA', (SELECT billing_account_id FROM tmp_refs_fgm),
         false, false, p_minimo => true, p_totale_a_pagare => 100.00) f;

-- Una riga del fondo, con origine, stato e motivo dati: le altre colonne sono
-- quelle del mondo. Restituisce l'istruzione, che i casi eseguono.
CREATE FUNCTION pg_temp.insert_fondo(p_origine text, p_stato text, p_motivo text, p_importo numeric)
RETURNS text LANGUAGE sql STABLE AS $$
    SELECT format($f$
      INSERT INTO vendite.fatture_fondi_fattura_source (
          fattura_sorgente_id, tipo_fondo_fattura_id, importo, stato, origine, motivo,
          billing_account_id, utility_id, tipo_doc_fiscale_id,
          emittente_soggetto_ruolo_id, valuta_id)
      SELECT %s, r.tipo_fondo_id, %s, %L, %L, %L,
             r.billing_account_id, r.utility_id, r.tipo_doc_fiscale_id,
             r.emittente_soggetto_ruolo_id, r.valuta_id
        FROM tmp_refs_fgm r;
    $f$, (SELECT id FROM tmp_src_fgm), p_importo, p_stato, p_origine, p_motivo)
$$;

-- Il campo dell'errore: il canale COLUMN che script.fn_log_and_raise_error
-- valorizza dal contesto. NULL se l'istruzione passa.
CREATE FUNCTION pg_temp.campo_errore(p_sql text)
RETURNS text LANGUAGE plpgsql VOLATILE AS $$
DECLARE
    v_campo text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        RETURN NULL;
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_campo = COLUMN_NAME;
        RETURN v_campo;
    END;
END
$$;

SELECT ok(
    (SELECT billing_account_id IS NOT NULL
        AND utility_id IS NOT NULL
        AND tipo_doc_fiscale_id IS NOT NULL
        AND valuta_id IS NOT NULL
        AND tipo_fondo_id IS NOT NULL
        AND emittente_soggetto_ruolo_id IS NOT NULL
     FROM tmp_refs_fgm)
    AND (SELECT id IS NOT NULL FROM tmp_src_fgm),
    'Riferimenti minimi presenti'
  );

-- ============================================================
-- 2) - 4) La forma
-- ============================================================
-- ⚠️ Il trigger si cerca per FUNZIONE, non per nome.
SELECT is(
    (SELECT string_agg(regexp_replace(pg_get_triggerdef(t.oid), '^CREATE TRIGGER \S+ ', ''), ' | ')
       FROM pg_trigger t
      WHERE t.tgrelid = 'vendite.fatture_fondi_fattura_source'::regclass
        AND t.tgfoid = 'vendite.trgfn_fondi_source_guard_motivo()'::regprocedure
        AND NOT t.tgisinternal),
    'BEFORE INSERT OR UPDATE OF origine, stato, motivo ON vendite.fatture_fondi_fattura_source FOR EACH ROW EXECUTE FUNCTION vendite.trgfn_fondi_source_guard_motivo()',
    'Montato una volta, BEFORE INSERT OR UPDATE OF origine, stato, motivo, per riga'
  );

-- Una transizione non ammessa senza motivo deve dire «non si puo'», non
-- «manca il motivo»: il guard del motivo ordina DOPO quello di transizione.
SELECT ok(
    (SELECT min(t.tgname::text COLLATE "C")
       FROM pg_trigger t
      WHERE t.tgrelid = 'vendite.fatture_fondi_fattura_source'::regclass
        AND t.tgfoid = 'vendite.trgfn_fondi_source_guard_motivo()'::regprocedure)
    >
    (SELECT max(t.tgname::text COLLATE "C")
       FROM pg_trigger t
      WHERE t.tgrelid = 'vendite.fatture_fondi_fattura_source'::regclass
        AND t.tgfoid = 'vendite.trgfn_fondi_source_guard_transizione()'::regprocedure),
    'Il guard del motivo scatta dopo il guard di transizione'
  );

SELECT ok(
    EXISTS (
      SELECT 1
        FROM pg_constraint c
       WHERE c.conrelid = 'vendite.fatture_fondi_fattura_source'::regclass
         AND c.conname = 'chk_fondi_source_motivo_obbligatorio'
         AND c.contype = 'c'),
    'Il CHECK chk_fondi_source_motivo_obbligatorio resta, come rete'
  );

-- ============================================================
-- 5) - 9) La nascita
-- ============================================================
SELECT throws_like(
    pg_temp.insert_fondo('MANUALE', 'DISPONIBILE', NULL, -30.00),
    '%motivo e'' obbligatorio su questo fondo fattura%',
    'INSERT MANUALE senza motivo: E_FONDO_MOTIVO_OBBLIGATORIO'
  );

SELECT throws_like(
    pg_temp.insert_fondo('MANUALE', 'DISPONIBILE', '   ', -30.00),
    '%motivo e'' obbligatorio su questo fondo fattura%',
    'INSERT MANUALE con motivo di soli spazi: E_FONDO_MOTIVO_OBBLIGATORIO'
  );

SELECT is(
    pg_temp.campo_errore(pg_temp.insert_fondo('MANUALE', 'DISPONIBILE', NULL, -30.00)),
    'motivo',
    'Il campo dell''errore e'' motivo'
  );

SELECT lives_ok(
    pg_temp.insert_fondo('MANUALE', 'DISPONIBILE', 'Eccedenza riportata sulla prossima fattura', -30.00),
    'INSERT MANUALE con motivo: passa'
  );

SELECT lives_ok(
    pg_temp.insert_fondo('AUTOMATICA', 'DISPONIBILE', NULL, 10.00),
    'INSERT AUTOMATICA DISPONIBILE senza motivo: passa, la ragione e'' la regola'
  );

-- ============================================================
-- 10) - 12) Le modifiche
-- ============================================================
SELECT throws_like(
    format($$
      UPDATE vendite.fatture_fondi_fattura_source
         SET stato = 'ANNULLATO'
       WHERE fattura_sorgente_id = %s AND origine = 'AUTOMATICA';
    $$, (SELECT id FROM tmp_src_fgm)),
    '%motivo e'' obbligatorio su questo fondo fattura%',
    'UPDATE a ANNULLATO senza motivo: E_FONDO_MOTIVO_OBBLIGATORIO'
  );

SELECT lives_ok(
    format($$
      UPDATE vendite.fatture_fondi_fattura_source
         SET stato = 'ANNULLATO', motivo = 'Annullato dal pgTAP del guard del motivo'
       WHERE fattura_sorgente_id = %s AND origine = 'AUTOMATICA';
    $$, (SELECT id FROM tmp_src_fgm)),
    'UPDATE a ANNULLATO col motivo, nella stessa istruzione: passa'
  );

-- ⭐ Il caso che solo `UPDATE OF motivo` vede: lo stato non cambia, il guard
--    di transizione tace, e il motivo sparisce.
SELECT throws_like(
    format($$
      UPDATE vendite.fatture_fondi_fattura_source
         SET motivo = '  '
       WHERE fattura_sorgente_id = %s AND origine = 'AUTOMATICA';
    $$, (SELECT id FROM tmp_src_fgm)),
    '%motivo e'' obbligatorio su questo fondo fattura%',
    'UPDATE del solo motivo a spazi su un ANNULLATO: E_FONDO_MOTIVO_OBBLIGATORIO'
  );

-- ============================================================
-- 13) Chi parla per primo
-- ============================================================
-- Un atto non nasce ANNULLATO: il rifiuto e' quello, e un motivo scritto
-- dopo non lo farebbe passare.
SELECT throws_like(
    pg_temp.insert_fondo('AUTOMATICA', 'ANNULLATO', NULL, 10.00),
    '%Passaggio di stato del fondo non ammesso%',
    'Nascita ANNULLATO senza motivo: parla la transizione (E_FONDO_STATO_NON_AMMESSO)'
  );

SELECT * FROM finish();
ROLLBACK;
