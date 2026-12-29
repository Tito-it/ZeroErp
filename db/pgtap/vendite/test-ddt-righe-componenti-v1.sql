-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: vendite.ddt_righe_componenti + fn_ddt_riga_componenti_init
--
-- Indice test:
--   1)  Tabella esiste nello schema vendite
--   2)  Colonne obbligatorie presenti con tipo corretto
--   3)  PK pk_ddtrighe_comp esiste
--   4)  FK fk_ddtrighe_comp_riga (ON DELETE CASCADE) esiste
--   5)  FK fk_ddtrighe_comp_articolo_componente esiste
--   6)  FK fk_ddtrighe_comp_componente esiste
--   7)  UNIQUE uq_ddtrighe_comp_riga_art_comp esiste
--   8)  CHECK chk_ddtrighe_comp_quantita_nz: nome e definizione (quantita <> 0)
--   9)  CHECK chk_ddtrighe_comp_prezzo_nonneg esiste
--   10) CHECK chk_ddtrighe_comp_origine esiste
--   11) FK fk_ddtrighe_comp_riga coperta da un indice
--   12) Tutti i 18 trigger registrati sulla tabella
--   13) Trigger propaga_qta registrato su ddt_righe
--   14) fn_ddt_riga_componenti_init: p_riga_id NULL -> raise
--   15) fn_ddt_riga_componenti_init: p_emittente_sr_id NULL -> raise
--   16) fn_ddt_riga_componenti_init: riga inesistente -> raise
--   17) fn_ddt_riga_componenti_init: articolo non composito -> 0
--   18) fn_ddt_riga_componenti_init: idempotenza -> 0 alla seconda chiamata
--   19) CASCADE DELETE: eliminare riga padre elimina componenti
--   20) chk_ddtrighe_comp_origine: valore non ammesso -> errore CHECK
--   21) Trigger guard_pending registrato
--   22) Guard pending: UPDATE struttura su PENDING -> raise
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»).
--   Il 19 cancella davvero una riga: prima era un pass() sulla sola definizione.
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

SELECT plan(31);

-- =========================================================
-- Fixture: un documento in bozza e una riga per caso, di quantita' 3.
--   INIT      un kit che il test inizializza;
--   CASCADE   un kit inizializzato e poi cancellato;
--   VUOTA     un kit senza componenti, per provare l'INSERT diretto;
--   SEMPLICE  un articolo che non e' un kit.
-- Un kit per riga, con la stessa distinta: un componente obbligatorio (coefficiente 1) e
-- uno facoltativo (coefficiente 2).
-- =========================================================
CREATE TEMP TABLE _m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('kit componenti');

CREATE TEMP TABLE _cmp AS
SELECT dbops.fn_pgtap_crea_articolo('PGT-DDT-KC-O', false) AS obb,
       dbops.fn_pgtap_crea_articolo('PGT-DDT-KC-F', false) AS fac;

CREATE TEMP TABLE _r AS
SELECT v.caso, NULL::bigint AS riga_id,
       dbops.fn_pgtap_crea_articolo('PGT-DDT-' || v.caso, false,
           p_is_composito => v.caso <> 'SEMPLICE') AS articolo_id
  FROM (VALUES ('INIT'), ('CASCADE'), ('VUOTA'), ('SEMPLICE')) AS v(caso);

INSERT INTO catalogo.articoli_componenti
    (prodotto_id, componente_id, coeff_qta, valido_dal, esposizione_in_fattura, obbligatorio)
SELECT r.articolo_id, x.cmp, x.coeff, script.fn_data_operativa() - 30, 'DESCRITTIVO', x.obbl
  FROM _r r, _cmp c,
       LATERAL (VALUES (c.obb, 1, true), (c.fac, 2, false)) AS x(cmp, coeff, obbl)
 WHERE r.caso <> 'SEMPLICE';

DO $righe$
DECLARE
    r         record;
    v_testata bigint;
    v_riga    bigint;
BEGIN
    SELECT d INTO STRICT v_testata FROM _m m, dbops.fn_pgtap_crea_ddt(m.billing_account_id, m.cliente_soggetto_ruolo_id, 'CONTO_VISIONE') d;
    FOR r IN SELECT * FROM _r ORDER BY caso LOOP
        INSERT INTO vendite.ddt_righe
            (ddt_id, articolo_id, descrizione, quantita, qta_operativa, uom_operativa_id,
             prezzo_unitario, iva_id)
        SELECT v_testata, a.id, 'Fixture pgTAP: ' || r.caso, 3, 3, a.uom_id, 1,
               (SELECT i.id FROM config.iva i WHERE i.attivo AND i.aliquota_iva > 0 ORDER BY i.id LIMIT 1)
          FROM catalogo.articoli a
         WHERE a.id = r.articolo_id
        RETURNING id INTO v_riga;
        UPDATE _r SET riga_id = v_riga WHERE caso = r.caso;
    END LOOP;
END
$righe$;

-- L'inizializzazione coi prezzi dati a mano: il listino non e' il soggetto del file.
CREATE FUNCTION pg_temp.init(p_caso text) RETURNS integer LANGUAGE sql AS $f$
    SELECT vendite.fn_ddt_riga_componenti_init(
               (SELECT riga_id FROM _r WHERE caso = p_caso),
               (SELECT emittente_soggetto_ruolo_id FROM _m),
               script.fn_data_operativa(),
               (SELECT jsonb_build_object(obb::text, 10, fac::text, 20) FROM _cmp))
$f$;
-- I componenti di una riga: quanti, e le quantita' in ordine.
CREATE FUNCTION pg_temp.componenti(p_caso text) RETURNS text LANGUAGE sql AS $f$
    SELECT count(*) || '|' || coalesce(string_agg(trim_scale(x.quantita)::text, ',' ORDER BY x.quantita), '-')
      FROM vendite.ddt_righe_componenti x
     WHERE x.riga_ddt_id = (SELECT riga_id FROM _r WHERE caso = p_caso)
$f$;

-- =========================================================
-- 1) Tabella esiste
-- =========================================================
SELECT has_table(
    'vendite', 'ddt_righe_componenti',
    '1) tabella vendite.ddt_righe_componenti esiste'
);

-- =========================================================
-- 2) Colonne chiave presenti
-- =========================================================
SELECT has_column('vendite', 'ddt_righe_componenti', 'id',                    '2a) colonna id');
SELECT has_column('vendite', 'ddt_righe_componenti', 'riga_ddt_id',           '2b) colonna riga_ddt_id');
SELECT has_column('vendite', 'ddt_righe_componenti', 'articolo_componente_id','2c) colonna articolo_componente_id');
SELECT has_column('vendite', 'ddt_righe_componenti', 'componente_id',         '2d) colonna componente_id');
SELECT has_column('vendite', 'ddt_righe_componenti', 'coeff_qta_snapshot',    '2e) colonna coeff_qta_snapshot');
SELECT has_column('vendite', 'ddt_righe_componenti', 'quantita',              '2f) colonna quantita');
SELECT has_column('vendite', 'ddt_righe_componenti', 'prezzo_unitario',       '2g) colonna prezzo_unitario');
SELECT has_column('vendite', 'ddt_righe_componenti', 'origine_prezzo',        '2h) colonna origine_prezzo');
SELECT has_column('vendite', 'ddt_righe_componenti', 'stato_approvazione_prezzo', '2i) colonna stato_approvazione_prezzo');
SELECT has_column('vendite', 'ddt_righe_componenti', 'tx_id',                 '2j) colonna tx_id');

-- =========================================================
-- 3) PK esiste
-- =========================================================
SELECT has_pk(
    'vendite', 'ddt_righe_componenti',
    '3) PK pk_ddtrighe_comp esiste'
);

-- =========================================================
-- 4) FK ON DELETE CASCADE verso ddt_righe
-- =========================================================
SELECT has_fk(
    'vendite', 'ddt_righe_componenti',
    '4) FK fk_ddtrighe_comp_riga esiste'
);

-- =========================================================
-- 5) FK verso articoli_componenti
-- =========================================================
SELECT col_is_fk(
    'vendite', 'ddt_righe_componenti', 'articolo_componente_id',
    '5) FK fk_ddtrighe_comp_articolo_componente esiste'
);

-- =========================================================
-- 6) FK verso articoli (componente_id)
-- =========================================================
SELECT col_is_fk(
    'vendite', 'ddt_righe_componenti', 'componente_id',
    '6) FK fk_ddtrighe_comp_componente esiste'
);

-- =========================================================
-- 7) UNIQUE (riga_ddt_id, articolo_componente_id)
-- =========================================================
SELECT has_unique(
    'vendite', 'ddt_righe_componenti',
    '7) UNIQUE uq_ddtrighe_comp_riga_art_comp esiste'
);

-- =========================================================
-- 8) CHECK quantita <> 0
-- =========================================================
-- ⚠️ Rev. 2026-10-08 (20261008-30): il vincolo si chiama _nz, non _pos — vieta
--    lo zero, non il negativo. Prima qui c'era has_check(schema, tabella,
--    descrizione), che verifica che esista UN check qualunque: il nome stava
--    solo nella descrizione. Ora si leggono nome e definizione dal catalogo.
SELECT is(
    (SELECT pg_get_constraintdef(c.oid)
       FROM pg_constraint c
      WHERE c.conrelid = 'vendite.ddt_righe_componenti'::regclass
        AND c.conname  = 'chk_ddtrighe_comp_quantita_nz'),
    'CHECK ((quantita <> (0)::numeric))',
    '8) CHECK chk_ddtrighe_comp_quantita_nz: quantita <> 0'
);

-- =========================================================
-- 9) Trigger prezzo_obbligatorio registrato
--    Modello unificato (20260513-06/07): CHECK prezzo_unitario<>0 droppato,
--    sostituito da trigger condizionale (blocca solo per obbligatori).
-- =========================================================
SELECT has_trigger(
    'vendite', 'ddt_righe_componenti',
    'trg_ddt_righe_componenti_a10_prezzo_obbligatorio_ins_upd',
    '9) trigger prezzo_obbligatorio registrato (CHECK rimosso, modello unificato)'
);

-- =========================================================
-- 10) CHECK origine_prezzo IN (...)
-- =========================================================
SELECT col_has_check(
    'vendite', 'ddt_righe_componenti', 'origine_prezzo',
    '10) CHECK chk_ddtrighe_comp_origine su origine_prezzo'
);

-- =========================================================
-- 11) FK riga_ddt_id coperta da un indice
--     L'indice dedicato ix_vendite_ddtrighe_comp_riga e' stato rimosso il 2026-07-27
--     (changeSet 20260727-37): era ridondante, perche' uq_ddtrighe_comp_riga_art_comp
--     ha riga_ddt_id come colonna leading e serve gia' ogni ricerca per riga,
--     ON DELETE CASCADE compreso.
--     Il test verifica ora la PROPRIETA' — la FK e' coperta — invece del nome
--     di un indice specifico: resta valido anche se l'indice coprente cambia.
-- =========================================================
SELECT ok(
    NOT EXISTS (SELECT 1 FROM dbops.vw_fk_senza_indice
                 WHERE schema_name     = 'vendite'
                   AND table_name      = 'ddt_righe_componenti'
                   AND constraint_name = 'fk_ddtrighe_comp_riga'),
    '11) FK fk_ddtrighe_comp_riga coperta da un indice'
);

-- =========================================================
-- 12) Trigger registrati sulla tabella (17 attesi)
--     +2 da modello unificato 20260513: prezzo_obbligatorio + guard_obbligatorio
--     +1 dal 2026-09-28 (brief-db-magazzino-lotto-3-scarico-da-ddt): il block_deact
--        che ci_apply genera per vendite.ddt_righe_prelievi, figlia via
--        ddt_riga_componente_id — un componente con dei prelievi non si spegne.
--     ⚠️ E' un numero esatto: sale a ogni figlia nuova con FK verso i componenti,
--        e va aggiornato guardando QUALE trigger e' arrivato.
--     +1 dal 2026-10-08 (20261008-34): trg_ddt_righe_componenti_a05_doc_bozza_ins_upd_dlt,
--        il lock «solo in bozza» (building block a livello RIGA).
--     +2 dal 2026-11-13 (20261113-10, brief-db-provenienza-prezzo-segue-il-prezzo §8): la derivazione
--        della provenienza del prezzo (a20) e il guard sulla riga di listino (a10, AFTER).
--     +1 dal 2026-12-03 (20261202-17, brief-db-padre-inesistente-prima-della-fk): il trigger generato
--        PADRI_ESISTENTI (a09), che dice la chiave inesistente prima della FK.
-- =========================================================
SELECT is(
    (SELECT COUNT(DISTINCT trigger_name)::integer
       FROM information_schema.triggers
      WHERE event_object_schema = 'vendite'
        AND event_object_table  = 'ddt_righe_componenti'),
    18,
    '12) 18 trigger registrati su ddt_righe_componenti'
);

-- =========================================================
-- 13) Trigger propaga_qta su ddt_righe
-- =========================================================
SELECT has_trigger(
    'vendite', 'ddt_righe',
    'trg_ddt_righe_z90_propaga_qta_componenti_upd',
    '13) trigger propaga_qta registrato su ddt_righe'
);

-- =========================================================
-- 14) fn_ddt_riga_componenti_init: p_riga_id NULL -> raise
-- =========================================================
SELECT throws_like(
    $$ SELECT vendite.fn_ddt_riga_componenti_init(NULL, 1, script.fn_data_operativa()) $$,
    '%Parametro non valido%',
    '14) fn_ddt_riga_componenti_init: p_riga_id NULL -> raise E_PARAMETRO_INVALIDO'
);

-- =========================================================
-- 15) fn_ddt_riga_componenti_init: p_emittente_sr_id NULL -> raise
-- =========================================================
SELECT throws_like(
    $$ SELECT vendite.fn_ddt_riga_componenti_init(1, NULL, script.fn_data_operativa()) $$,
    '%Parametro non valido%',
    '15) fn_ddt_riga_componenti_init: p_emittente_sr_id NULL -> raise E_PARAMETRO_INVALIDO'
);

-- =========================================================
-- 16) fn_ddt_riga_componenti_init: riga inesistente -> raise
-- =========================================================
-- ⚠️ throws_like sulla frase, non throws_ok sul codice: tutti i raise di
--    script.fn_log_and_raise_error condividono SQLSTATE P0001, quindi il codice
--    non discrimina (stessa ragione di catalogo/test-guard-iva-reactivation-v1).
--    Il pattern SALTA l'id interpolato — il messaggio 899 e'
--    `Riga DDT %s non trovata.` — altrimenti si rompe al primo id diverso.
SELECT throws_like(
    $$ SELECT vendite.fn_ddt_riga_componenti_init(2147483647, 1, script.fn_data_operativa()) $$,
    '%Riga DDT %non trovata%',
    '16) fn_ddt_riga_componenti_init: riga inesistente -> raise E_DDT_RIGA_NON_TROVATA'
);

-- =========================================================
-- 17) fn_ddt_riga_componenti_init: articolo non composito -> 0
-- =========================================================
SELECT is(
    pg_temp.init('SEMPLICE') || '/' || pg_temp.componenti('SEMPLICE'),
    '0/0|-',
    '17) fn_ddt_riga_componenti_init: articolo non composito -> 0, nessun componente'
);

-- =========================================================
-- 18) Idempotenza: la prima chiamata scrive i componenti, la seconda niente
--     Quantita' = coefficiente x quantita' della riga: 1 x 3 e 2 x 3.
--     ⚠️ Tre istruzioni: la funzione scrive, e chi legge sta in un'altra.
-- =========================================================
CREATE TEMP TABLE _giri (giro int, scritti int);
INSERT INTO _giri SELECT 1, pg_temp.init('INIT');
INSERT INTO _giri SELECT 2, pg_temp.init('INIT');

SELECT is(
    (SELECT string_agg(scritti::text, ',' ORDER BY giro) FROM _giri) || '/' || pg_temp.componenti('INIT'),
    '2,0/2|3,6',
    '18) fn_ddt_riga_componenti_init: due componenti alla prima chiamata, 0 alla seconda'
);

-- =========================================================
-- 19) CASCADE DELETE: tolta la riga, se ne vanno i suoi componenti
--     (anche l'obbligatorio, che da solo non si cancella)
-- =========================================================
CREATE TEMP TABLE _cascade AS
SELECT pg_temp.init('CASCADE') AS scritti;
DELETE FROM vendite.ddt_righe WHERE id = (SELECT riga_id FROM _r WHERE caso = 'CASCADE');

SELECT is(
    (SELECT scritti::text FROM _cascade) || '/' || pg_temp.componenti('CASCADE'),
    '2/0|-',
    '19) CASCADE DELETE: cancellata la riga, i suoi due componenti non ci sono piu'''
);

-- =========================================================
-- 20) CHECK origine_prezzo: valore non ammesso -> lo ferma il CHECK
--     La distinta e' quella della riga: il guard BoM, che parla prima, lascia passare.
-- =========================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$ INSERT INTO vendite.ddt_righe_componenti (
                riga_ddt_id, articolo_componente_id, componente_id,
                coeff_qta_snapshot, quantita, prezzo_unitario, origine_prezzo, uom_operativa_id)
            SELECT %s, ac.id, ac.componente_id, 1, 1, 1, 'VALORE_NON_VALIDO', a.uom_id
              FROM catalogo.articoli_componenti ac
              JOIN catalogo.articoli a ON a.id = ac.componente_id
             WHERE ac.prodotto_id = %L AND ac.obbligatorio $q$, r.riga_id, r.articolo_id)),
    'chk_ddtrighe_comp_origine',
    '20) origine_prezzo non ammessa: la ferma chk_ddtrighe_comp_origine'
)
  FROM _r r WHERE r.caso = 'VUOTA';

-- =========================================================
-- 21) Trigger guard_pending registrato su ddt_righe_componenti
-- =========================================================
SELECT has_trigger(
    'vendite', 'ddt_righe_componenti',
    'trg_ddt_righe_componenti_a10_guard_pending_upd',
    '21) trigger guard_pending L3 registrato su ddt_righe_componenti'
);

-- =========================================================
-- 22) Guard pending: il prezzo di un componente in attesa non si cambia
-- =========================================================
UPDATE vendite.ddt_righe_componenti
   SET stato_approvazione_prezzo = 'PENDING'::config.stato_approvazione_prezzo
 WHERE riga_ddt_id = (SELECT riga_id FROM _r WHERE caso = 'INIT')
   AND componente_id = (SELECT fac FROM _cmp);

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE vendite.ddt_righe_componenti SET prezzo_unitario = prezzo_unitario + 1 WHERE id = %s',
        (SELECT x.id FROM vendite.ddt_righe_componenti x
          WHERE x.riga_ddt_id = (SELECT riga_id FROM _r WHERE caso = 'INIT')
            AND x.stato_approvazione_prezzo = 'PENDING'::config.stato_approvazione_prezzo))),
    'E_COMPONENTE_PREZZO_PENDENTE',
    '22) componente in attesa: il cambio di prezzo e'' rifiutato (E_COMPONENTE_PREZZO_PENDENTE)'
);

SELECT * FROM finish();
ROLLBACK;
