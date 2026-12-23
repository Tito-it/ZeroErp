-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: i legami della fattura — il vocabolario dei tipi, la sua porta e la
--       funzione che li elenca per un gruppo di fatture
-- ChangeSet: 00_schema/vendite/20261223-31 (la tabella), 80_data/20261223-32
--            (il seed), 90_end/20261223-33 con la voce di
--            v_tabelle_sola_lettura_app nel loop 90_end/ci_apply/20260205-41 e
--            il blocco «I TIPI DI LEGAME DELLA FATTURA» di
--            scripts/sql/provision_zeroerp.sql (la porta),
--            20_code/vendite/20261223-34 e -35 (vendite.fn_fatture_legami),
--            20_code/script/20261223-36, -61 e -66
--            (script.fn_check_fatture_legami_fermano_pulizia), -62
--            (script.fn_check_fattura_eliminabile_da_lotto, la chiave al singolare),
--            -65 (script.fn_motivo_fatture_legami_fermano, la sede del motivo generico)
-- Brief: brief-db-fattura-numerata-non-inviata, D-12
--
-- ⭐ A COSA SERVE. Una tabella nuova attaccata alla fattura, o a un suo
--   satellite, senza il suo tipo nel vocabolario rende ROSSO il test 1 e ne fa
--   il nome. Non si aggiunge la riga per far tornare il verde: si decide la
--   famiglia, chi la disfa e come, e si scrive il ramo nella funzione (test 3
--   e 4).
-- Gira come l'applicazione (runner di default): 6 prova il rifiuto vero, e
--   10-14 leggono i legami sotto la RLS di un operatore.
-- ⚠️ I nomi si confrontano per OID (to_regclass), mai sul testo di un regclass.
--
-- Elenco test (plan 21):
--    1) ogni chiave esterna verso la fattura o un suo satellite ha il suo tipo
--    2) ogni sede del vocabolario e' viva (tabella, colonna, tramite)
--    3) ogni tipo ha il suo ramo: la funzione legge la colonna della sede
--    4) ogni tipo ha il suo ramo: la funzione ne scrive il codice
--    5) la porta: all'app e a PUBLIC solo la lettura
--    6) ⛔ l'app legge il vocabolario; INSERT, UPDATE e DELETE: permesso negato
--    7) la funzione: STABLE, SECURITY INVOKER, BEGIN ATOMIC, eseguibile dall'app
--    8) chi disfa «CONTROPARTE» o «NESSUNO» e' sempre un legame con altro
--    9) gruppo nullo, vuoto o di soli NULL: nessuna riga
--   10) fixture: la riga della nota rettifica la riga della fattura
--   11) la fattura da sola: i suoi pezzi e l'attivita' fatturata non fermano
--   12) ⭐ la nota FUORI dal gruppo: il legame dice la nota e il suo stato, e
--       ferma la pulizia e il recupero
--   13) ⭐ la nota NEL gruppo: lo stesso legame non ferma
--   14) ogni riga appartiene a una fattura chiesta, e la nota da sola non ha
--       il legame di rettifica (lo porta la fattura rettificata)
--   15) ⭐ la check: la nota FUORI dal gruppo da' il motivo delle righe
--       rettificate, e conta la riga di fattura
--   16) ⭐ la check: la nota NEL gruppo non da' motivi (fattura e nota si
--       disfano insieme)
--   17) ⭐ il motivo generico: un incasso sulla fattura ferma anche con la
--       nota nel gruppo; quante fatture e il tipo di legame nella frase
--   18) ⭐ `legami`: un elemento per tipo, con «come si disfa» del vocabolario
--   19) l'ordine: prima le righe rettificate, poi il motivo generico
--   20) la porta della fattura singola: stesso motivo, chiave al singolare
--   21) ⛔ il motivo generico sollevato: errore di dominio con la sua frase
-- ------------------------------------------------------------
BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che chiude in ROLLBACK non scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- Il mondo si costruisce: azienda, operatore, cliente; il builder apre da se' il
-- contesto su quell'operatore (OPERATORE + RLS attiva, come l'applicazione).
CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP legami fattura');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(21);

-- Esegue un'istruzione e ne restituisce lo SQLSTATE, 'ok' se passa.
CREATE FUNCTION pg_temp.sqlstate(p_sql text) RETURNS text
LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLSTATE;
END $$;

-- ============================================================
-- 1-4 Il vocabolario contro il catalogo e contro la funzione
-- ============================================================
-- I satelliti: la fattura e ogni tabella nominata in «tramite».
SELECT is(
    (WITH sat AS (
         SELECT 'vendite.fatture'::regclass::oid AS t
         UNION
         SELECT to_regclass(v.tramite)::oid FROM vendite.tipi_legami_fattura v WHERE v.tramite IS NOT NULL)
     SELECT string_agg(nf.nspname || '.' || cf.relname || '.' || k.conname, ', '
                       ORDER BY nf.nspname, cf.relname, k.conname)
       FROM pg_constraint k
       JOIN sat ON sat.t = k.confrelid
       JOIN pg_class cf ON cf.oid = k.conrelid
       JOIN pg_namespace nf ON nf.oid = cf.relnamespace
      WHERE k.contype = 'f'
        AND NOT EXISTS (
            SELECT 1
              FROM vendite.tipi_legami_fattura v
              JOIN pg_attribute a ON a.attrelid = k.conrelid
                                 AND a.attnum = ANY (k.conkey)
                                 AND a.attname = v.colonna
             WHERE to_regclass(v.tabella)::oid = k.conrelid
               AND COALESCE(to_regclass(v.tramite)::oid, 'vendite.fatture'::regclass::oid) = k.confrelid)),
    NULL,
    '1) ogni chiave esterna verso la fattura o un suo satellite ha il suo tipo di legame');

SELECT is(
    (SELECT string_agg(v.codice_interno, ', ' ORDER BY v.codice_interno)
       FROM vendite.tipi_legami_fattura v
      WHERE to_regclass(v.tabella) IS NULL
         OR (v.tramite IS NOT NULL AND to_regclass(v.tramite) IS NULL)
         OR NOT EXISTS (SELECT 1 FROM pg_attribute a
                         WHERE a.attrelid = to_regclass(v.tabella)
                           AND a.attname = v.colonna
                           AND a.attnum > 0 AND NOT a.attisdropped)),
    NULL,
    '2) ogni sede del vocabolario e'' viva: tabella, colonna e tramite esistono');

-- Una BEGIN ATOMIC dichiara in pg_depend le colonne che legge.
SELECT is(
    (SELECT count(*) || '|' || COALESCE(string_agg(v.codice_interno, ', ' ORDER BY v.codice_interno)
                                         FILTER (WHERE NOT EXISTS (
                                             SELECT 1
                                               FROM pg_depend d
                                               JOIN pg_attribute a ON a.attrelid = d.refobjid
                                                                  AND a.attnum = d.refobjsubid
                                              WHERE d.classid = 'pg_proc'::regclass
                                                AND d.objid = 'vendite.fn_fatture_legami(bigint[])'::regprocedure
                                                AND d.refclassid = 'pg_class'::regclass
                                                AND d.refobjid = to_regclass(v.tabella)
                                                AND a.attname = v.colonna)), '')
       FROM vendite.tipi_legami_fattura v),
    (SELECT count(*) || '|' FROM vendite.tipi_legami_fattura),
    '3) ogni tipo ha il suo ramo: la funzione legge la colonna della sua sede');

-- Il codice e' un letterale senza schema: il testo ricostruito lo riporta uguale
-- per ogni search_path.
SELECT is(
    (SELECT count(*) || '|' || COALESCE(string_agg(v.codice_interno, ', ' ORDER BY v.codice_interno)
                                         FILTER (WHERE position('''' || v.codice_interno || ''''
                                                                IN pg_get_function_sqlbody(
                                                                       'vendite.fn_fatture_legami(bigint[])'::regprocedure)) = 0), '')
       FROM vendite.tipi_legami_fattura v),
    (SELECT count(*) || '|' FROM vendite.tipi_legami_fattura),
    '4) ogni tipo ha il suo ramo: la funzione ne scrive il codice');

-- ============================================================
-- 5-6 La porta del vocabolario
-- ============================================================
SELECT is(
    (SELECT string_agg(DISTINCT x.privilege_type, ', ' ORDER BY x.privilege_type)
       FROM (SELECT g.grantee, g.privilege_type
               FROM pg_class c CROSS JOIN LATERAL aclexplode(c.relacl) g
              WHERE c.oid = 'vendite.tipi_legami_fattura'::regclass
             UNION ALL
             SELECT g.grantee, g.privilege_type
               FROM pg_attribute a CROSS JOIN LATERAL aclexplode(a.attacl) g
              WHERE a.attrelid = 'vendite.tipi_legami_fattura'::regclass) x
      WHERE x.grantee = 0 OR x.grantee = (SELECT oid FROM pg_roles WHERE rolname = 'zeroerp_app')),
    'SELECT',
    '5) il vocabolario dei legami: all''app e a PUBLIC solo la lettura');

SELECT is(
    (SELECT string_agg(pg_temp.sqlstate(x.istr), '|' ORDER BY x.n)
       FROM (VALUES (1, 'SELECT id FROM vendite.tipi_legami_fattura WHERE false'),
                    (2, 'INSERT INTO vendite.tipi_legami_fattura (codice_interno) SELECT ''X'' WHERE false'),
                    (3, 'UPDATE vendite.tipi_legami_fattura SET ordine = ordine WHERE false'),
                    (4, 'DELETE FROM vendite.tipi_legami_fattura WHERE false')) x(n, istr)),
    'ok|42501|42501|42501',
    '6) l''app legge il vocabolario; inserimento, modifica e cancellazione: permesso negato');

-- ============================================================
-- 7-9 La forma della funzione e i casi vuoti
-- ============================================================
SELECT is(
    (SELECT p.provolatile::text || '|' || p.prosecdef::text || '|' || (p.prosqlbody IS NOT NULL)::text
            || '|' || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')::text
       FROM pg_proc p
      WHERE p.oid = 'vendite.fn_fatture_legami(bigint[])'::regprocedure),
    's|false|true|true',
    '7) vendite.fn_fatture_legami: STABLE, SECURITY INVOKER, BEGIN ATOMIC, eseguibile dall''app');

-- Chi ferma (o puo' fermare) e' qualcosa che esiste anche senza la fattura: un
-- pezzo o un atto di passo che fermasse il recupero sarebbe una fattura che non
-- si disfa mai.
SELECT is(
    (SELECT string_agg(v.codice_interno, ', ' ORDER BY v.codice_interno)
       FROM vendite.tipi_legami_fattura v
      WHERE v.chi_disfa IN ('CONTROPARTE', 'NESSUNO')
        AND v.famiglia <> 'LEGAME_ESTERNO'),
    NULL,
    '8) chi disfa CONTROPARTE o NESSUNO e'' sempre un legame con altro, mai un pezzo o un atto di passo');

SELECT is(
    (SELECT count(*) FROM vendite.fn_fatture_legami(NULL))
    + (SELECT count(*) FROM vendite.fn_fatture_legami(ARRAY[]::bigint[]))
    + (SELECT count(*) FROM vendite.fn_fatture_legami(ARRAY[NULL]::bigint[])),
    0::bigint,
    '9) gruppo nullo, vuoto o di soli NULL: nessuna riga');

-- ============================================================
-- La fixture: F, una fattura con una riga da un'attivita'; NC, una nota la cui
-- riga rettifica la riga di F.
-- ============================================================
CREATE TEMP TABLE t_c AS
SELECT c.commessa_id, c.attivita_id
  FROM dbops.fn_pgtap_crea_commessa('legami fattura', NULL,
           (SELECT billing_account_id FROM t_mondo), p_con_attivita => true) c;

CREATE TEMP TABLE t_f AS
SELECT * FROM dbops.fn_pgtap_fattura_attivita('legami fattura F',
           ARRAY[(SELECT attivita_id FROM t_c)]);

CREATE TEMP TABLE t_nc AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('legami fattura NC', 'DRAFT',
           (SELECT billing_account_id FROM t_mondo));

-- La riga che rettifica la scrive il generatore del backend: qui come fa lui.
INSERT INTO vendite.fatture_righe (
    fattura_id, riga_nr, articolo_id, descrizione, uom_id,
    qta, prezzo_unitario, iva_id, imponibile_riga,
    competenza_dal, competenza_al, riga_rettificata_id, meta)
SELECT (SELECT fattura_id FROM t_nc), 1, fr.articolo_id, 'Fixture pgTAP: legami fattura NC', fr.uom_id,
       -1, fr.prezzo_unitario, fr.iva_id, -fr.prezzo_unitario,
       fr.competenza_dal, fr.competenza_al, fr.id,
       jsonb_build_object('test_scope', 'pgtap_legami_fattura')
  FROM vendite.fatture_righe fr
 WHERE fr.id = (SELECT fattura_riga_id FROM t_f);

CREATE TEMP TABLE t_id AS
SELECT (SELECT fattura_id FROM t_f)      AS f,
       (SELECT fattura_riga_id FROM t_f) AS f_riga,
       (SELECT fattura_id FROM t_nc)     AS nc;

-- La risposta in una forma confrontabile: tipo, gruppo e le due risposte.
CREATE FUNCTION pg_temp.legame(p_gruppo bigint[], p_fattura_id bigint, p_tipo text) RETURNS text
LANGUAGE sql STABLE AS $$
    SELECT string_agg(l.tipo || ':tramite=' || COALESCE(l.tramite_id::text, '-')
                      || ':controparte=' || COALESCE(l.controparte_fattura_id::text, '-')
                      || ':stato=' || COALESCE(l.controparte_stato, '-')
                      || ':gruppo=' || l.nel_gruppo::text
                      || ':pulizia=' || l.ferma_pulizia::text
                      || ':recupero=' || l.ferma_recupero::text, ',' ORDER BY l.record_id)
      FROM vendite.fn_fatture_legami(p_gruppo) l
     WHERE l.fattura_id = p_fattura_id AND l.tipo = p_tipo
$$;

SELECT is(
    (SELECT count(*) FROM vendite.fatture_righe r
      WHERE r.fattura_id = (SELECT nc FROM t_id)
        AND r.riga_rettificata_id = (SELECT f_riga FROM t_id)),
    1::bigint,
    '10) fixture: la riga della nota rettifica la riga della fattura');

SELECT is(
    (SELECT string_agg(l.tipo || '=' || l.ferma_pulizia::text || '/' || l.ferma_recupero::text, ','
                       ORDER BY l.tipo)
       FROM vendite.fn_fatture_legami(ARRAY[(SELECT f FROM t_id)]) l
      WHERE l.tipo IN ('RIGA', 'ATTIVITA_FATTURATA')),
    'ATTIVITA_FATTURATA=false/false,RIGA=false/false',
    '11) la fattura da sola: la riga e l''attivita'' fatturata ci sono, e non fermano');

SELECT is(
    pg_temp.legame(ARRAY[(SELECT f FROM t_id)], (SELECT f FROM t_id), 'NOTA_CREDITO_RIGA'),
    format('NOTA_CREDITO_RIGA:tramite=%s:controparte=%s:stato=DRAFT:gruppo=false:pulizia=true:recupero=true',
           (SELECT f_riga FROM t_id), (SELECT nc FROM t_id)),
    '12) la nota fuori dal gruppo: il legame di rettifica dice la nota e il suo stato, e ferma la pulizia e il recupero');

SELECT is(
    pg_temp.legame(ARRAY[(SELECT f FROM t_id), (SELECT nc FROM t_id)], (SELECT f FROM t_id), 'NOTA_CREDITO_RIGA'),
    format('NOTA_CREDITO_RIGA:tramite=%s:controparte=%s:stato=DRAFT:gruppo=true:pulizia=false:recupero=false',
           (SELECT f_riga FROM t_id), (SELECT nc FROM t_id)),
    '13) la nota nel gruppo: lo stesso legame non ferma, si disfa con lei');

SELECT is(
    (SELECT count(*) FILTER (WHERE l.fattura_id <> (SELECT nc FROM t_id))
            || '|' || count(*) FILTER (WHERE l.tipo = 'NOTA_CREDITO_RIGA')
            || '|' || count(*) FILTER (WHERE l.tipo = 'RIGA')
       FROM vendite.fn_fatture_legami(ARRAY[(SELECT nc FROM t_id)]) l),
    '0|0|1',
    '14) la nota da sola: solo righe sue, la sua riga, e nessun legame di rettifica (lo porta la fattura rettificata)');

-- ============================================================
-- 15-16 La check che legge i legami: la regola del gruppo arriva al motivo
-- ============================================================
-- La regola CONTROPARTE sta nel vocabolario e la calcola la funzione (12, 13);
-- qui si asserisce che la check la LEGGE: senza `ferma_pulizia` il 16 darebbe
-- il motivo anche con la nota nel gruppo, e il lotto con fattura e nota di
-- credito insieme non si riporterebbe piu' in lavorazione.
SELECT is(
    (SELECT string_agg((m ->> 'codice') || '/' || (m ->> 'dettaglio') || '/' || (m -> 'valori' ->> 0), ',')
       FROM jsonb_array_elements(
                script.fn_check_fatture_legami_fermano_pulizia(ARRAY[(SELECT f FROM t_id)])) m),
    'E_FATTURE_RIGHE_RETTIFICATE/1/1',
    '15) la check, nota fuori dal gruppo: il motivo delle righe rettificate, una riga di fattura');

SELECT is(
    script.fn_check_fatture_legami_fermano_pulizia(ARRAY[(SELECT f FROM t_id), (SELECT nc FROM t_id)]),
    '[]'::jsonb,
    '16) la check, nota nel gruppo: nessun motivo, fattura e nota si disfano insieme');

-- ============================================================
-- 17-21 Il motivo generico: gli altri legami che fermano
-- ============================================================
-- Un incasso sulla fattura F. L'applicazione i movimenti li legge soltanto: la
-- riga la scrive la fixture dei pagamenti.
CREATE TEMP TABLE t_incasso AS
SELECT (dbops.fn_pgtap_scrivi_pagamenti(
            'pagamenti.vendite_movimenti',
            jsonb_build_object(
                'fattura_id',         (SELECT f FROM t_id),
                'billing_account_id', (SELECT billing_account_id FROM t_mondo),
                'data_effettiva',     script.fn_data_operativa(),
                'data_registrazione', script.fn_data_operativa(),
                'importo',            1,
                'meta',               jsonb_build_object('test_scope', 'pgtap_legami_fattura'))) ->> 'id')::bigint AS id;

-- Il vocabolario, per non ricopiare qui le sue frasi.
CREATE TEMP TABLE t_voc AS
SELECT v.descrizione, v.come_si_disfa
  FROM vendite.tipi_legami_fattura v
 WHERE v.codice_interno = 'INCASSO';

SELECT is(
    (SELECT string_agg((m ->> 'codice') || '/' || (m ->> 'reason_key') || '/' || (m ->> 'dettaglio')
                       || '/' || (m -> 'valori' ->> 0) || '/' || (m -> 'valori' ->> 1), ',')
       FROM jsonb_array_elements(
                script.fn_check_fatture_legami_fermano_pulizia(
                    ARRAY[(SELECT f FROM t_id), (SELECT nc FROM t_id)])) m),
    'E_FATTURE_LEGAMI_FERMANO/vendite.lotti.azione_reason.legami_fermano/1/1/' || (SELECT descrizione FROM t_voc),
    '17) il motivo generico: l''incasso ferma anche con la nota nel gruppo; una fattura, e il tipo di legame nella frase');

SELECT is(
    (SELECT m -> 'legami'
       FROM jsonb_array_elements(
                script.fn_check_fatture_legami_fermano_pulizia(
                    ARRAY[(SELECT f FROM t_id), (SELECT nc FROM t_id)])) m
      WHERE m ->> 'codice' = 'E_FATTURE_LEGAMI_FERMANO'),
    jsonb_build_array(jsonb_build_object(
        'tipo',          'INCASSO',
        'descrizione',   (SELECT descrizione FROM t_voc),
        'quanti',        1,
        'fatture',       1,
        'come_si_disfa', (SELECT come_si_disfa FROM t_voc))),
    '18) legami: un elemento per tipo, con quanti, su quante fatture e come si disfa, dal vocabolario');

SELECT is(
    (SELECT string_agg(m ->> 'codice', ',' ORDER BY ord)
       FROM jsonb_array_elements(
                script.fn_check_fatture_legami_fermano_pulizia(ARRAY[(SELECT f FROM t_id)]))
            WITH ORDINALITY AS x(m, ord)),
    'E_FATTURE_RIGHE_RETTIFICATE,E_FATTURE_LEGAMI_FERMANO',
    '19) l''ordine: prima le righe rettificate, poi il motivo generico (i tipi col loro motivo non ci rientrano)');

-- La porta della fattura singola vuole un lotto che esista: il motivo «non
-- collegata» qui non conta, si guarda quello dei legami.
CREATE TEMP TABLE t_lotto AS
SELECT * FROM dbops.fn_pgtap_crea_lotto('legami fattura');

SELECT is(
    (SELECT (m ->> 'reason_key') || '/' || jsonb_array_length(m -> 'legami')::text
       FROM jsonb_array_elements(
                script.fn_check_fattura_eliminabile_da_lotto(
                    (SELECT lotto_id FROM t_lotto), (SELECT f FROM t_id))) m
      WHERE m ->> 'codice' = 'E_FATTURE_LEGAMI_FERMANO'),
    'vendite.lotti.azione_reason.fattura_legami_fermano/1',
    '20) la porta della fattura singola: lo stesso motivo con la chiave al singolare, e i legami della sede');

SELECT throws_like(
    format($q$SELECT script.fn_raise_primo_motivo_se_presente(
                  'vendite', 'pgtap_legami_fattura',
                  script.fn_check_fatture_legami_fermano_pulizia(ARRAY[%s::bigint, %s::bigint]))$q$,
           (SELECT f FROM t_id), (SELECT nc FROM t_id)),
    '%1 fattura/e%' || (SELECT descrizione FROM t_voc) || '%',
    '21) il motivo generico sollevato: la frase del catalogo coi suoi due valori');

SELECT * FROM finish();
ROLLBACK;
