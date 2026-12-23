-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il motivo di una check primitiva si veste da motivo del documento in un
--   punto solo, script.fn_motivo_delegato, e le check di magazzino non lo
--   ricompongono piu' a mano.
--   ChangeSet: 20261222-28 … -33 (giro C2-10 di brief-db-revisione-script, §4.4).
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - codice e valori restano della primitiva, cosi' la frase dell'errore e' la
--     sua; reason e reason_key sono dell'etichetta, cioe' del documento;
--   - un codice nell'etichetta vince su quello della primitiva (il motivo con la
--     frase sua, come l'annullo del reso), i valori restano della primitiva;
--   - il dettaglio e': quello della primitiva, poi le chiavi del documento, poi
--     riga_reason e riga_reason_key, la reason e la chiave della primitiva; in
--     jsonb || vince la destra, e l'ordine e' il contratto;
--   - un motivo NULL torna NULL; un motivo senza dettaglio o senza valori ne ha
--     uno vuoto.
--
-- ⭐ La funzione e' IMMUTABLE e non legge tabelle: i casi sono letterali, nessuna
--   fixture. I casi costruiti sulle check stanno nei loro test
--   (magazzino/test-inventario-alla-data-v1, 32-36;
--   magazzino/test-documenti-interni-merce-e-identita-v1, 1 (e 9: il seriale,
--   che la check compone da se' e non passa dal BB);
--   vendite/test-check-reso-annullabile-v1, 6).
--
-- Elenco test (plan 7):
--   1) la funzione c'e', IMMUTABLE e SECURITY INVOKER
--   2) l'etichetta senza codice: codice e valori della primitiva, reason e chiave
--      del documento, il dettaglio fuso nell'ordine dichiarato
--   3) l'etichetta col codice: vince il suo, i valori restano della primitiva
--   4) una chiave del documento uguale a una della primitiva vince, e
--      riga_reason vince sulle chiavi del documento
--   5) un motivo senza dettaglio e senza valori: {} e [], con la traccia
--   6) un motivo NULL torna NULL, anche senza dettaglio del documento
--   7) ⭐ presidio: nessuna funzione fonde piu' a mano il dettaglio di un motivo
--      d'altri, e le quattro check di magazzino chiamano il BB (il gemello
--      «esiste», cosi' lo zero non e' verde per sottrazione)
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — la funzione e' IMMUTABLE e non legge tabelle; il
--   presidio 7 legge pg_proc, che la RLS non filtra.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

-- La primitiva di esempio: un motivo con tutte le chiavi.
CREATE TEMP TABLE t_primitiva AS
SELECT jsonb_build_object(
           'codice',     'E_MAG_GIACENZA_INSUFFICIENTE',
           'reason',     'GIACENZA_INSUFFICIENTE',
           'reason_key', 'magazzino.disponibilita.blocco.giacenza_insufficiente',
           'dettaglio',  jsonb_build_object('articolo_id', 'A', 'fisico', 3, 'ddt_id', 'della primitiva'),
           'valori',     jsonb_build_array('A', 'M', '3', '5')) AS motivo;

-- ============================================================
-- 1) La funzione
-- ============================================================
SELECT is(
    (SELECT p.provolatile::text || ':' || p.prosecdef::text
       FROM pg_proc p
      WHERE p.oid = to_regprocedure('script.fn_motivo_delegato(jsonb, jsonb, jsonb)')),
    'i:false',
    '1) script.fn_motivo_delegato c''e'', IMMUTABLE e SECURITY INVOKER');

-- ============================================================
-- 2-4) La tavola
-- ============================================================
SELECT is(
    script.fn_motivo_delegato(
        (SELECT motivo FROM t_primitiva),
        jsonb_build_object('reason', 'MERCE_NON_DISPONIBILE', 'reason_key', 'chiave.del.documento'),
        jsonb_build_object('documento_id', 7)),
    jsonb_build_object(
        'codice',     'E_MAG_GIACENZA_INSUFFICIENTE',
        'reason',     'MERCE_NON_DISPONIBILE',
        'reason_key', 'chiave.del.documento',
        'dettaglio',  jsonb_build_object('articolo_id', 'A', 'fisico', 3, 'ddt_id', 'della primitiva',
                                         'documento_id', 7,
                                         'riga_reason', 'GIACENZA_INSUFFICIENTE',
                                         'riga_reason_key', 'magazzino.disponibilita.blocco.giacenza_insufficiente'),
        'valori',     jsonb_build_array('A', 'M', '3', '5')),
    '2) etichetta senza codice: codice e valori della primitiva, reason e chiave del documento');

SELECT is(
    (SELECT jsonb_build_array(m ->> 'codice', m -> 'valori', m #>> '{dettaglio,riga_reason}')
       FROM script.fn_motivo_delegato(
                (SELECT motivo FROM t_primitiva),
                jsonb_build_object('codice', 'E_RESO_ANNULLO_MERCE_USCITA',
                                   'reason', 'RESO_MERCE_USCITA', 'reason_key', 'chiave.del.reso')) m),
    jsonb_build_array('E_RESO_ANNULLO_MERCE_USCITA', jsonb_build_array('A', 'M', '3', '5'), 'GIACENZA_INSUFFICIENTE'),
    '3) etichetta col codice: vince il suo, i valori e la traccia restano della primitiva');

SELECT is(
    (SELECT jsonb_build_array(m #>> '{dettaglio,ddt_id}', m #>> '{dettaglio,riga_reason}')
       FROM script.fn_motivo_delegato(
                (SELECT motivo FROM t_primitiva),
                jsonb_build_object('reason', 'X', 'reason_key', 'k.x'),
                jsonb_build_object('ddt_id', 'del documento', 'riga_reason', 'del documento')) m),
    '["del documento", "GIACENZA_INSUFFICIENTE"]'::jsonb,
    '4) la chiave del documento vince su quella della primitiva, riga_reason vince su tutte e due');

-- ============================================================
-- 5-6) I casi di bordo
-- ============================================================
SELECT is(
    script.fn_motivo_delegato(
        '{"codice": "E_X", "reason": "R"}'::jsonb,
        jsonb_build_object('reason', 'D', 'reason_key', 'k.d')),
    '{"codice": "E_X", "reason": "D", "reason_key": "k.d", "valori": [], "dettaglio": {"riga_reason": "R", "riga_reason_key": null}}'::jsonb,
    '5) senza dettaglio e senza valori: {} e [], con la traccia della primitiva');

SELECT is(
    script.fn_motivo_delegato(NULL, jsonb_build_object('reason', 'D', 'reason_key', 'k.d')),
    NULL::jsonb,
    '6) un motivo NULL torna NULL');

-- ============================================================
-- 7) Il presidio: la regola sta in un punto
-- ============================================================
-- ⚠️ Si legge prosrc: le quattro check sono plpgsql, e il loro corpo resta com'e'
--   stato scritto (nessuna dipendenza dal search_path). Il BB e' BEGIN ATOMIC e
--   non ha prosrc: non entra nel filtro, ed e' giusto cosi'.
SELECT is(
    (SELECT jsonb_build_array(
                (SELECT count(*)
                   FROM pg_proc p
                   JOIN pg_namespace n ON n.oid = p.pronamespace
                  WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
                    AND p.prosrc ~ $r$-> 'dettaglio', '\{\}'::jsonb\)\s*\|\|$r$),
                (SELECT count(*)
                   FROM pg_proc p
                  WHERE p.oid IN (to_regprocedure('script.fn_check_ddt_merce(vendite.ddt)'),
                                  to_regprocedure('script.fn_check_reso_merce(vendite.resi)'),
                                  to_regprocedure('script.fn_check_reso_annullabile(bigint)'),
                                  to_regprocedure('script.fn_check_documento_interno_registrabile(text, bigint)'))
                    AND p.prosrc ~ 'script\.fn_motivo_delegato\('))),
    '[0, 4]'::jsonb,
    '7) nessuno fonde piu'' a mano il dettaglio di un motivo d''altri, e le quattro check chiamano il BB');

SELECT * FROM finish();
ROLLBACK;
