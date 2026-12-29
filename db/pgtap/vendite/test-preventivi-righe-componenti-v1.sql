-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: vendite.preventivi_righe_componenti + fn_preventivo_riga_componenti_init
--
-- Indice test:
--   1)  Tabella esiste nello schema vendite
--   2)  Colonne obbligatorie presenti con tipo corretto
--   3)  PK pk_prevrighe_componenti esiste
--   4)  FK fk_prevrighe_comp_riga (ON DELETE CASCADE) esiste
--   5)  FK fk_prevrighe_comp_articolo_componente esiste
--   6)  FK fk_prevrighe_comp_componente esiste
--   7)  UNIQUE uq_prevrighe_comp_riga_art_comp esiste
--   8)  CHECK chk_prevrighe_comp_quantita_nz esiste (rinominato da _pos il 2026-10-08)
--   9)  Trigger trgfn_componenti_check_prezzo_obbligatorio registrato
--       (modello unificato: CHECK prezzo<>0 rimosso, sostituito da trigger condizionale)
--   10) CHECK chk_prevrighe_comp_origine esiste
--   11) FK fk_prevrighe_comp_riga coperta da un indice
--   12) Tutti gli 8 trigger registrati sulla tabella
--   13) fn_preventivo_riga_componenti_init: p_riga_id NULL -> raise
--   14) fn_preventivo_riga_componenti_init: p_emittente_sr_id NULL -> raise
--   15) fn_preventivo_riga_componenti_init: riga inesistente -> raise
--   16) fn_preventivo_riga_componenti_init: articolo non composito -> 0
--   17) fn_preventivo_riga_componenti_init: idempotenza -> 0 alla seconda chiamata
--   18) CASCADE DELETE: eliminare riga padre elimina componenti
--   19) chk_prevrighe_comp_origine: valore non ammesso -> errore CHECK
--   20) guard pending: UPDATE struttura su PENDING -> raise
--
-- Rev 2026-12-29: la fixture si costruisce (guida pgTAP, «Il mondo si costruisce»).
--   Il 16, il 17 e il 18 erano verdi anche senza nessuna riga da provare.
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

SELECT plan(30);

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
SELECT dbops.fn_pgtap_crea_articolo('PGT-PRV-KC-O', false) AS obb,
       dbops.fn_pgtap_crea_articolo('PGT-PRV-KC-F', false) AS fac;

CREATE TEMP TABLE _r AS
SELECT v.caso, NULL::bigint AS riga_id,
       dbops.fn_pgtap_crea_articolo('PGT-PRV-' || v.caso, false,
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
    SELECT d.preventivo_id INTO STRICT v_testata FROM _m m, dbops.fn_pgtap_crea_preventivo('kit componenti') d;
    FOR r IN SELECT * FROM _r ORDER BY caso LOOP
        INSERT INTO vendite.preventivi_righe
            (preventivo_id, articolo_id, descrizione, quantita, qta_operativa, uom_operativa_id,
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
    SELECT vendite.fn_preventivo_riga_componenti_init(
               (SELECT riga_id FROM _r WHERE caso = p_caso),
               (SELECT emittente_soggetto_ruolo_id FROM _m),
               script.fn_data_operativa(),
               (SELECT jsonb_build_object(obb::text, 10, fac::text, 20) FROM _cmp))
$f$;
-- I componenti di una riga: quanti, e le quantita' in ordine.
CREATE FUNCTION pg_temp.componenti(p_caso text) RETURNS text LANGUAGE sql AS $f$
    SELECT count(*) || '|' || coalesce(string_agg(trim_scale(x.quantita)::text, ',' ORDER BY x.quantita), '-')
      FROM vendite.preventivi_righe_componenti x
     WHERE x.riga_preventivo_id = (SELECT riga_id FROM _r WHERE caso = p_caso)
$f$;

-- =========================================================
-- 1) Tabella esiste
-- =========================================================
SELECT has_table(
    'vendite', 'preventivi_righe_componenti',
    '1) tabella vendite.preventivi_righe_componenti esiste'
);

-- =========================================================
-- 2) Colonne chiave presenti
-- =========================================================
SELECT has_column('vendite', 'preventivi_righe_componenti', 'id',                    '2a) colonna id');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'riga_preventivo_id',    '2b) colonna riga_preventivo_id');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'articolo_componente_id','2c) colonna articolo_componente_id');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'componente_id',         '2d) colonna componente_id');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'coeff_qta_snapshot',    '2e) colonna coeff_qta_snapshot');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'quantita',              '2f) colonna quantita');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'prezzo_unitario',       '2g) colonna prezzo_unitario');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'origine_prezzo',        '2h) colonna origine_prezzo');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'stato_approvazione_prezzo', '2i) colonna stato_approvazione_prezzo');
SELECT has_column('vendite', 'preventivi_righe_componenti', 'tx_id',                 '2j) colonna tx_id');

-- =========================================================
-- 3) PK esiste
-- =========================================================
SELECT has_pk(
    'vendite', 'preventivi_righe_componenti',
    '3) PK pk_prevrighe_componenti esiste'
);

-- =========================================================
-- 4) FK CASCADE verso preventivi_righe
-- =========================================================
SELECT ok(
    EXISTS (
        SELECT 1 FROM information_schema.referential_constraints rc
          JOIN information_schema.table_constraints tc
            ON tc.constraint_name = rc.constraint_name
           AND tc.table_schema    = rc.constraint_schema
         WHERE rc.constraint_name       = 'fk_prevrighe_comp_riga'
           AND tc.table_schema          = 'vendite'
           AND tc.table_name            = 'preventivi_righe_componenti'
           AND rc.delete_rule           = 'CASCADE'
    ),
    '4) FK fk_prevrighe_comp_riga con ON DELETE CASCADE'
);

-- =========================================================
-- 5-6) FK verso articoli_componenti e articoli
-- =========================================================
SELECT ok(
    EXISTS (
        SELECT 1 FROM information_schema.table_constraints
         WHERE constraint_name = 'fk_prevrighe_comp_articolo_componente'
           AND table_schema    = 'vendite'
           AND table_name      = 'preventivi_righe_componenti'
    ),
    '5) FK fk_prevrighe_comp_articolo_componente esiste'
);

SELECT ok(
    EXISTS (
        SELECT 1 FROM information_schema.table_constraints
         WHERE constraint_name = 'fk_prevrighe_comp_componente'
           AND table_schema    = 'vendite'
           AND table_name      = 'preventivi_righe_componenti'
    ),
    '6) FK fk_prevrighe_comp_componente esiste'
);

-- =========================================================
-- 7) UNIQUE (riga_preventivo_id, articolo_componente_id)
-- =========================================================
SELECT ok(
    EXISTS (
        SELECT 1 FROM information_schema.table_constraints
         WHERE constraint_name = 'uq_prevrighe_comp_riga_art_comp'
           AND table_schema    = 'vendite'
           AND table_name      = 'preventivi_righe_componenti'
           AND constraint_type = 'UNIQUE'
    ),
    '7) UNIQUE uq_prevrighe_comp_riga_art_comp esiste'
);

-- =========================================================
-- 8-10) CHECK constraints
-- =========================================================
SELECT ok(
    EXISTS (SELECT 1 FROM information_schema.table_constraints
             WHERE constraint_name = 'chk_prevrighe_comp_quantita_nz'
               AND table_schema = 'vendite' AND table_name = 'preventivi_righe_componenti'),
    '8) CHECK chk_prevrighe_comp_quantita_nz esiste'
);

-- Modello unificato (20260513-06/07): CHECK prezzo_unitario<>0 droppato,
-- sostituito da trigger condizionale (blocca solo per obbligatori).
SELECT has_trigger(
    'vendite', 'preventivi_righe_componenti',
    'trg_preventivi_righe_componenti_a10_prezzo_obbligatorio_ins_upd',
    '9) trigger prezzo_obbligatorio registrato (CHECK rimosso, modello unificato)'
);

SELECT ok(
    EXISTS (SELECT 1 FROM information_schema.table_constraints
             WHERE constraint_name = 'chk_prevrighe_comp_origine'
               AND table_schema = 'vendite' AND table_name = 'preventivi_righe_componenti'),
    '10) CHECK chk_prevrighe_comp_origine esiste'
);

-- =========================================================
-- 11) FK riga_preventivo_id coperta da un indice
--     L'indice dedicato ix_vendite_prevrighe_comp_riga e' stato rimosso il 2026-07-27
--     (changeSet 20260727-37): era ridondante, perche' uq_prevrighe_comp_riga_art_comp
--     ha riga_preventivo_id come colonna leading e serve gia' ogni ricerca per riga,
--     ON DELETE CASCADE compreso.
--     Il test verifica ora la PROPRIETA' — la FK e' coperta — invece del nome
--     di un indice specifico: resta valido anche se l'indice coprente cambia.
-- =========================================================
SELECT ok(
    NOT EXISTS (SELECT 1 FROM dbops.vw_fk_senza_indice
                 WHERE schema_name     = 'vendite'
                   AND table_name      = 'preventivi_righe_componenti'
                   AND constraint_name = 'fk_prevrighe_comp_riga'),
    '11) FK fk_prevrighe_comp_riga coperta da un indice'
);

-- =========================================================
-- 12) Tutti i 10 trigger nominali registrati
--     +2 da modello unificato 20260513: prezzo_obbligatorio + guard_obbligatorio
-- =========================================================
-- rev 2026-07-27 (bonifica): l'asserzione confrontava 10 nomi LETTERALI di
-- trigger. Era fragile per costruzione e falsa da tempo:
-- 'trg_preventivi_righe_componenti_a10_articoli_require_attivo_ins_upd' e' lungo
-- 67 caratteri, oltre il limite di 63 di PostgreSQL. L'automazione dbops che
-- provisiona i guard require_attivo, quando il nome sfora, accorcia e aggiunge
-- un hash: quel trigger si chiama davvero
-- '..._a10_articoli_require_att_f4df00'. Il nome atteso NON PUO' esistere, e il
-- prossimo trigger auto-provisionato con nome lungo ricreerebbe il problema.
--
-- Si asserisce quindi sul COMPORTAMENTO, non sul nome: il nome e' un dettaglio
-- di implementazione dell'automazione, cio' che conta e' che il presidio ci sia.
--   - i trigger BESPOKE (scritti a mano) si verificano per FUNZIONE eseguita:
--     il nome della trigger function non viene troncato ne' hashato;
--   - i guard require_attivo si verificano per PADRE presidiato, leggendo gli
--     argomenti da pg_get_triggerdef: e' l'informazione di dominio (quale FK e'
--     protetta), stabile a prescindere da come l'automazione battezza il trigger.

-- 12a) presidi bespoke: uno per funzione
--     +2 funzioni dal 2026-11-13 (20261113-10, brief-db-provenienza-prezzo-segue-il-prezzo §8): la derivazione
--        della provenienza del prezzo (a20) e il guard sulla riga di listino (a10, AFTER).
SELECT is(
    ARRAY(
        SELECT DISTINCT p.proname::text
          FROM pg_trigger t
          JOIN pg_class c ON c.oid = t.tgrelid
          JOIN pg_namespace n ON n.oid = c.relnamespace
          JOIN pg_proc p ON p.oid = t.tgfoid
         WHERE n.nspname = 'vendite'
           AND c.relname = 'preventivi_righe_componenti'
           AND NOT t.tgisinternal
           -- i trigger generati dal framework non sono presidi bespoke
           AND p.proname NOT IN ('trgfn_child_requires_active_parent', 'trgfn_padri_esistenti')
         ORDER BY 1
    ),
    ARRAY[
        'trgfn_audit_data_user_generic',
        'trgfn_componenti_calcola_quantita',
        'trgfn_componenti_check_prezzo_obbligatorio',
        'trgfn_componenti_guard_coerenza_bom',
        'trgfn_componenti_guard_obbligatorio',
        'trgfn_componenti_ricalcola_padre',
        'trgfn_doc_righe_lock_fuori_bozza',
        'trgfn_riga_documento_guard_listino_provenienza',
        'trgfn_riga_documento_provenienza_prezzo',
        'trgfn_righe_guard_pending',
        'trgfn_tx_id_managed'
    ],
    '12a) presidi bespoke armati su preventivi_righe_componenti (per funzione)'
);

-- 12b) guard require_attivo: uno per FK verso un padre con colonna attivo
SELECT is(
    ARRAY(
        SELECT DISTINCT substring(
                   pg_get_triggerdef(t.oid)
                   from 'trgfn_child_requires_active_parent\(''([a-z_]+)'', ''([a-z_]+)''')
             || '.' || substring(
                   pg_get_triggerdef(t.oid)
                   from 'trgfn_child_requires_active_parent\(''[a-z_]+'', ''([a-z_]+)''')
          FROM pg_trigger t
          JOIN pg_class c ON c.oid = t.tgrelid
          JOIN pg_namespace n ON n.oid = c.relnamespace
          JOIN pg_proc p ON p.oid = t.tgfoid
         WHERE n.nspname = 'vendite'
           AND c.relname = 'preventivi_righe_componenti'
           AND NOT t.tgisinternal
           AND p.proname = 'trgfn_child_requires_active_parent'
         ORDER BY 1
    ),
    ARRAY[
        'catalogo.articoli',
        'catalogo.articoli_componenti',
        'catalogo.unita_misura',
        'config.iva',
        'vendite.preventivi_righe'
    ],
    '12b) guard require_attivo su tutti i padri attesi (per tabella, non per nome trigger)'
);

-- =========================================================
-- 13) fn_preventivo_riga_componenti_init: p_riga_id NULL
-- =========================================================
SELECT throws_like(
    $$ SELECT vendite.fn_preventivo_riga_componenti_init(NULL::bigint, 1::bigint, script.fn_data_operativa()) $$,
    '%p_riga_id%',
    '13) fn_init: p_riga_id NULL -> raise E_PARAMETRO_INVALIDO'
);

-- =========================================================
-- 14) fn_preventivo_riga_componenti_init: p_emittente_sr_id NULL
-- =========================================================
SELECT throws_like(
    $$ SELECT vendite.fn_preventivo_riga_componenti_init(1::bigint, NULL::bigint, script.fn_data_operativa()) $$,
    '%p_emittente_sr_id%',
    '14) fn_init: p_emittente_sr_id NULL -> raise E_PARAMETRO_INVALIDO'
);

-- =========================================================
-- 15) fn_preventivo_riga_componenti_init: riga inesistente
-- =========================================================
-- ⚠️ throws_like sulla frase, non throws_ok sul codice: tutti i raise di
--    script.fn_log_and_raise_error condividono SQLSTATE P0001, quindi il codice
--    non discrimina (stessa ragione di catalogo/test-guard-iva-reactivation-v1).
--    Il pattern SALTA l'id interpolato — il messaggio 901 e'
--    `Riga preventivo %s non trovata.` — altrimenti si rompe al primo id diverso.
SELECT throws_like(
    $$ SELECT vendite.fn_preventivo_riga_componenti_init(2147483647::bigint, 1::bigint, script.fn_data_operativa()) $$,
    '%Riga preventivo %non trovata%',
    '15) fn_init: riga_id inesistente -> raise E_PREVENTIVO_RIGA_NON_TROVATA'
);

-- =========================================================
-- 16) fn_preventivo_riga_componenti_init: articolo non composito -> 0
-- =========================================================
SELECT is(
    pg_temp.init('SEMPLICE') || '/' || pg_temp.componenti('SEMPLICE'),
    '0/0|-',
    '16) fn_preventivo_riga_componenti_init: articolo non composito -> 0, nessun componente'
);

-- =========================================================
-- 17) Idempotenza: la prima chiamata scrive i componenti, la seconda niente
--     Quantita' = coefficiente x quantita' della riga: 1 x 3 e 2 x 3.
--     ⚠️ Tre istruzioni: la funzione scrive, e chi legge sta in un'altra.
-- =========================================================
CREATE TEMP TABLE _giri (giro int, scritti int);
INSERT INTO _giri SELECT 1, pg_temp.init('INIT');
INSERT INTO _giri SELECT 2, pg_temp.init('INIT');

SELECT is(
    (SELECT string_agg(scritti::text, ',' ORDER BY giro) FROM _giri) || '/' || pg_temp.componenti('INIT'),
    '2,0/2|3,6',
    '17) fn_preventivo_riga_componenti_init: due componenti alla prima chiamata, 0 alla seconda'
);

-- =========================================================
-- 18) CASCADE DELETE: tolta la riga, se ne vanno i suoi componenti
--     (anche l'obbligatorio, che da solo non si cancella)
-- =========================================================
CREATE TEMP TABLE _cascade AS
SELECT pg_temp.init('CASCADE') AS scritti;
DELETE FROM vendite.preventivi_righe WHERE id = (SELECT riga_id FROM _r WHERE caso = 'CASCADE');

SELECT is(
    (SELECT scritti::text FROM _cascade) || '/' || pg_temp.componenti('CASCADE'),
    '2/0|-',
    '18) CASCADE DELETE: cancellata la riga, i suoi due componenti non ci sono piu'''
);

-- =========================================================
-- 19) CHECK origine_prezzo: valore non ammesso -> lo ferma il CHECK
--     La distinta e' quella della riga: il guard BoM, che parla prima, lascia passare.
-- =========================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$ INSERT INTO vendite.preventivi_righe_componenti (
                riga_preventivo_id, articolo_componente_id, componente_id,
                coeff_qta_snapshot, quantita, prezzo_unitario, origine_prezzo, uom_operativa_id)
            SELECT %s, ac.id, ac.componente_id, 1, 1, 1, 'VALORE_NON_VALIDO', a.uom_id
              FROM catalogo.articoli_componenti ac
              JOIN catalogo.articoli a ON a.id = ac.componente_id
             WHERE ac.prodotto_id = %L AND ac.obbligatorio $q$, r.riga_id, r.articolo_id)),
    'chk_prevrighe_comp_origine',
    '19) origine_prezzo non ammessa: la ferma chk_prevrighe_comp_origine'
)
  FROM _r r WHERE r.caso = 'VUOTA';

-- =========================================================
-- 20) Guard pending: il prezzo di un componente in attesa non si cambia
-- =========================================================
UPDATE vendite.preventivi_righe_componenti
   SET stato_approvazione_prezzo = 'PENDING'::config.stato_approvazione_prezzo
 WHERE riga_preventivo_id = (SELECT riga_id FROM _r WHERE caso = 'INIT')
   AND componente_id = (SELECT fac FROM _cmp);

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE vendite.preventivi_righe_componenti SET prezzo_unitario = prezzo_unitario + 1 WHERE id = %s',
        (SELECT x.id FROM vendite.preventivi_righe_componenti x
          WHERE x.riga_preventivo_id = (SELECT riga_id FROM _r WHERE caso = 'INIT')
            AND x.stato_approvazione_prezzo = 'PENDING'::config.stato_approvazione_prezzo))),
    'E_COMPONENTE_PREZZO_PENDENTE',
    '20) componente in attesa: il cambio di prezzo e'' rifiutato (E_COMPONENTE_PREZZO_PENDENTE)'
);

SELECT * FROM finish();
ROLLBACK;
