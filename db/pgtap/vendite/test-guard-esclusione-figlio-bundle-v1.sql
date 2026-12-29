-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: §6.1 Guard ESCLUSIONE su figlio bundle vietata
--       Migration: 20260516-05
--
-- Indice test (1..5):
--   Struttura:
--   1)  La check per tipo di riga compone la regola: i suoi motivi
--       (script.fn_check_articolo_riga_su_contesto dal 2026-10-14, Lotto 4) chiamano
--       script.fn_check_esclusione_articolo_documento (rev 2026-10-13, Lotto 3b)
--   2)  Trigger trg_contratti_righe_a10_guard_articolo_ammesso_ins_upd presente, sul guard di
--       tabella script.trgfn_righe_guard_articolo_ammesso
--
--   ⛔ rev 2026-10-13 (brief-db-articoli-ammessi-per-documento, Lotto 3b): il guard
--   dedicato (script.trgfn_righe_guard_esclusione_figlio_bundle) e' ritirato; il figlio
--   di bundle e' il primo motivo dell'ESCLUSIONE nella check per tipo di riga, che il
--   guard di tabella solleva. Codice e messaggio invariati: i test 3-5 non cambiano.
--
--   rev 2026-10-04 (brief-db-righe-esclusione-solo-non-si-vende): la funzione e'
--   generica per contratto e offerta (script); le esclusioni nascono VUOTE
--   (prima portavano qta_operativa 1, che la regola nuova rifiuta).
--
--   Comportamento (rev 2026-12-29: kit, listino e contratto costruiti, nessuno skip):
--   3)  ESCLUSIONE del componente di un kit → E_CONTRATTO_ESCLUSIONE_FIGLIO_BUNDLE_VIETATA
--   4)  ESCLUSIONE del kit → ammessa, e la riga c'e'
--   5)  ESCLUSIONE di un articolo fuori da ogni kit → ammessa, e la riga c'e'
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

-- rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»).
--   KIT e' a listino coi prezzi dei suoi componenti, FIGLIO sta nella sua distinta, SOLO e'
--   un articolo a listino fuori da ogni kit. La versione nasce in bozza (i componenti si
--   scrivono solo li') e poi si attiva.
CREATE TEMP TABLE tmp_esc_cli AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('esclusione figlio bundle');

CREATE TEMP TABLE tmp_esc_lis AS
SELECT * FROM dbops.fn_pgtap_crea_listino(
    (SELECT utility_id FROM tmp_esc_cli), 'esclusione figlio bundle',
    script.fn_data_operativa() - 30, NULL, p_in_bozza => true);

CREATE TEMP TABLE tmp_esc_art AS
SELECT v.sigla,
       dbops.fn_pgtap_crea_articolo('PGT-ESC-' || v.sigla, false,
           p_listino_tipologia_id => (SELECT tipologia_id FROM tmp_esc_lis),
           p_is_composito => v.sigla = 'KIT') AS id
  FROM (VALUES ('KIT'), ('FIGLIO'), ('SOLO')) AS v(sigla);

INSERT INTO catalogo.articoli_componenti (prodotto_id, componente_id, coeff_qta, valido_dal)
SELECT k.id, f.id, 1, script.fn_data_operativa() - 60
  FROM tmp_esc_art k, tmp_esc_art f
 WHERE k.sigla = 'KIT' AND f.sigla = 'FIGLIO';

SELECT dbops.fn_pgtap_listino_aggiungi_articoli(
           l.listino_versione_id, ARRAY[(SELECT id FROM tmp_esc_art WHERE sigla = 'SOLO')])
  FROM tmp_esc_lis l;

INSERT INTO vendite.listini_righe_componenti (
    listino_versione_id, articolo_componente_id, articolo_padre_id, articolo_figlio_id,
    prezzo, valido_dal)
SELECT l.listino_versione_id, ac.id, ac.prodotto_id, ac.componente_id, 50,
       script.fn_data_operativa() - 30
  FROM tmp_esc_lis l, catalogo.articoli_componenti ac
 WHERE ac.prodotto_id = (SELECT id FROM tmp_esc_art WHERE sigla = 'KIT');

SELECT dbops.fn_pgtap_porta_a_stato('vendite.listini_versioni', l.listino_versione_id, 'ATTIVA')
  FROM tmp_esc_lis l;

CREATE TEMP TABLE tmp_esc_cnt AS
SELECT d.contratto_id
  FROM tmp_esc_cli c, tmp_esc_lis l,
       dbops.fn_pgtap_crea_contratto('esclusione figlio bundle', 'DRAFT', c.billing_account_id,
                                     p_listino_id => l.listino_id) d;

-- Chi rifiuta l'ESCLUSIONE di un articolo; NULL = la riga e' passata.
CREATE FUNCTION pg_temp.escludi(p_sigla text) RETURNS text LANGUAGE sql AS $f$
    SELECT dbops.fn_pgtap_codice_errore(format(
        $q$ INSERT INTO vendite.contratti_righe (contratto_id, articolo_id, tipo_eccezione)
            VALUES (%s, %L, 'ESCLUSIONE') $q$,
        (SELECT contratto_id FROM tmp_esc_cnt),
        (SELECT id FROM tmp_esc_art WHERE sigla = p_sigla)))
$f$;
-- Le tre prove prima, le asserzioni dopo: chi scrive e chi rilegge stanno in istruzioni diverse.
CREATE TEMP TABLE tmp_esc_esiti (sigla text, errore text);
INSERT INTO tmp_esc_esiti SELECT 'FIGLIO', pg_temp.escludi('FIGLIO');
INSERT INTO tmp_esc_esiti SELECT 'KIT',    pg_temp.escludi('KIT');
INSERT INTO tmp_esc_esiti SELECT 'SOLO',   pg_temp.escludi('SOLO');

-- L'esito e quante righe di esclusione ci sono davvero sul contratto.
CREATE FUNCTION pg_temp.esito(p_sigla text) RETURNS text LANGUAGE sql AS $f$
    SELECT coalesce(e.errore, 'passa') || '/' ||
           (SELECT count(*) FROM vendite.contratti_righe cr
             WHERE cr.contratto_id = (SELECT contratto_id FROM tmp_esc_cnt)
               AND cr.articolo_id = (SELECT id FROM tmp_esc_art WHERE sigla = p_sigla)
               AND cr.tipo_eccezione = 'ESCLUSIONE')
      FROM tmp_esc_esiti e WHERE e.sigla = p_sigla
$f$;

-- ============================================================
SELECT plan(5);
-- ============================================================

-- ============================================================
-- 1) la check per tipo di riga compone la regola (rev 2026-10-13, Lotto 3b)
--    rev 2026-10-14 (Lotto 4, 20261014-02): i motivi stanno in
--    script.fn_check_articolo_riga_su_contesto, che la firma di sempre compone
--    col contesto del documento.
-- ============================================================
-- rev 2026-11-05 (20261105-09, brief-db-articoli-obsoleto-dal): la check ha il
--   quarto parametro p_scelta_nuova, la firma letta qui lo segue.
SELECT ok(
    (SELECT regexp_replace(prosrc, '--[^\n]*', '', 'g') ~ 'fn_check_esclusione_articolo_documento\s*\('
       FROM pg_proc
      WHERE oid = 'script.fn_check_articolo_riga_su_contesto(jsonb,uuid,bigint,boolean)'::regprocedure),
    '1) script.fn_check_articolo_riga_su_contesto compone script.fn_check_esclusione_articolo_documento'
);

-- ============================================================
-- 2) Trigger presente su vendite.contratti_righe
-- ============================================================
SELECT ok(
    EXISTS (
        SELECT 1
          FROM pg_trigger t
          JOIN pg_class c ON c.oid = t.tgrelid
          JOIN pg_namespace n ON n.oid = c.relnamespace
         WHERE n.nspname = 'vendite'
           AND c.relname = 'contratti_righe'
           AND t.tgname  = 'trg_contratti_righe_a10_guard_articolo_ammesso_ins_upd'
           AND t.tgfoid  = 'script.trgfn_righe_guard_articolo_ammesso()'::regprocedure
           AND NOT t.tgisinternal
    ),
    '2) Trigger trg_contratti_righe_a10_guard_articolo_ammesso_ins_upd presente'
);

-- ============================================================
-- 3-5) Il componente di un kit a listino non si esclude da solo; il kit e l'articolo
--      singolo si'. Il rifiuto e' il codice della regola, e la riga ammessa si rilegge.
-- ============================================================
SELECT is(pg_temp.esito('FIGLIO'), 'E_CONTRATTO_ESCLUSIONE_FIGLIO_BUNDLE_VIETATA/0',
    '3) ESCLUSIONE del componente di un kit: rifiutata, nessuna riga');
SELECT is(pg_temp.esito('KIT'), 'passa/1',
    '4) ESCLUSIONE del kit: ammessa, la riga c''e''');
SELECT is(pg_temp.esito('SOLO'), 'passa/1',
    '5) ESCLUSIONE di un articolo fuori da ogni kit: ammessa, la riga c''e''');

SELECT * FROM finish();
ROLLBACK;
