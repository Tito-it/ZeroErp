-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: il test fa DDL — crea uno schema di prova con tabelle, FK e una partizionata, lancia il runner che monta e toglie trigger, e scrive nel registro dbops.automazione_padri_eccezioni
-- pgTAP test per Zero ERP
--
-- Automazione PADRI_ESISTENTI (Tid, 2026-12-03, D-PI-1 … D-PI-5): su ogni
-- tabella dell'ambito con una FK monocolonna non differibile, un trigger BEFORE
-- (script.trgfn_padri_esistenti, fase a09) rifiuta una chiave che il padre non
-- ha con E_PADRE_INESISTENTE e il campo, prima della FK (23503, senza campo).
-- Brief: brief-db-padre-inesistente-prima-della-fk.
--
-- Elenco test (plan 51):
--  1-5)  gli oggetti: trigger function, perimetro, runner, lettura, registro
--  5b)   la regola per FK, dbops.fn_padri_esistenti_fk(oid), esiste
--  5c)   ...e' SECURITY DEFINER, e il ruolo applicativo la esegue (la leggono i
--        presidi del BE: la risposta e' quella del proprietario)
--  6)    ⭐ PRESIDIO: su tutto il database il perimetro non ha azioni
--  7)    ⭐ PRESIDIO: la regola PADRI_ESISTENTI e' accesa, AUTO, fase a09 (nasce
--        in 90_end e non nel CSV: se un id del CSV la sovrascrivesse, e' qui)
--  8)    dbops.error_log e' un'eccezione e non ha il trigger
--  9)    ⭐ PRESIDIO D-PI-5: su ogni tabella col trigger, nessun BEFORE di riga
--        con un nome minore che non sia del seed di primo impianto (a00), della
--        forma (a01) o dell'immutabilita' (a05): chi legge il padre parla dopo.
--        ⚠️ Debito dichiarato (2026-12-03), elenco chiuso che puo' solo calare:
--        quattro tabelle i cui trigger scritti a mano portano un prefisso
--        accorciato (trg_oce_comp_…, trg_emittenti_fiscali_ba_…,
--        trg_resi_accrediti_…, trg_resi_riconsegne_…), per cui i loro a10 vengono
--        prima del trigger generato (linee-guida-trigger, «Il prefisso rompe la
--        fase»). Si chiude rinominandoli, quando un cantiere riapre quelle tabelle.
--  10)   il guard dei cataloghi del cliente e' ritirato
--  -- lo schema di prova --
--  11)   CREA sulla tabella con FK; niente su quella senza FK e su quella con
--        la sola FK a due colonne; la partizionata sulla radice, non sulle
--        partizioni; ⭐ D-FK-2 (a): niente sulle tabelle le cui sole FK sono
--        autoriferimenti (anche su una partizionata)
--  12)   DRY RUN: nessuna DDL
--  13)   dopo il giro: un trigger per tabella, BEFORE INSERT OR UPDATE FOR EACH
--        ROW, col nome della regola
--  13b)  ⭐ la regola per FK su f: giudica la FK verso la PK e verso la UNIQUE;
--        tace sulla differibile e sull'autoriferimento, che non sono per
--        struttura; il trigger e' vivo
--  13c)  ...sulla FK di due colonne: PIU_COLONNE, e niente trigger
--  13d)  ...sulla partizione: la FK clonata dalla radice si giudica, e il
--        trigger clonato conta come vivo
--  13e)  ⭐ la FK verso una partizionata: una riga sola, verso la radice; i
--        cloni che PostgreSQL crea verso ogni partizione del padre non sono FK
--        della figlia
--  13f)  ...la chiave che sta nella seconda partizione del padre passa
--  13g)  ...e quella che non c'e' in nessuna si rifiuta col codice
--  13h)  ⭐ l'autoriferimento su una partizionata (radice e partizione) e
--        sull'albero: AUTORIFERIMENTO
--  14)   INSERT con una chiave che non esiste: E_PADRE_INESISTENTE sul campo
--  15)   ⭐ la chiave verso una UNIQUE che non e' la PK (la forma della
--        garanzia del cliente): stesso codice, sul campo
--  16)   la chiave che esiste passa
--  17)   la chiave NULL passa
--  18)   ⭐ un UPDATE che non cambia la chiave non la giudica: su una riga con la
--        chiave rotta (FK NOT VALID) il trigger tace, e parla la FK, che
--        ricontrolla la riga perche' e' nata in questa transazione
--  19)   un UPDATE che cambia la chiave verso una che non esiste: il codice
--  20)   ⭐ la FK differibile: il trigger tace, parla la FK (23503)
--  21)   ⭐ la riga che nomina se stessa passa
--  21b)  ⭐ Q-PI-3 (a): sulla FK verso la propria tabella il trigger tace. Un
--        INSERT di piu' righe con una riga che punta a una riga piu' avanti
--        passa, come per la FK che giudica a fine istruzione
--  21c)  ...e la chiave inesistente sull'autoriferimento la dice la FK (23503)
--  22)   ⭐ il padre scritto nella stessa istruzione (CTE) e' visto
--  23)   ⭐ la partizione: la chiave inesistente si rifiuta col codice
--  24)   la lettura risponde solo al trigger del BB: E_DBOPS_CHIAMATA_NON_VALIDA
--  25)   montato AFTER: E_TRIGGER_ARGOMENTI_INVALIDI
--  26)   idempotente: un secondo giro non ricrea il trigger (stesso oid)
--  27)   un'eccezione nuova: TOGLIE
--  28)   ...il giro lo toglie, e sulla tabella in eccezione parla la FK
--  29)   FK tolte: TOGLIE, e il giro lo toglie
--  30)   senza regola accesa la tabella nuova non si tocca
--  31)   ...e resta CREA nel perimetro (la convergenza del migrate si ferma)
--  32)   RIGENERA: due trigger sulla funzione diventano uno
--  33)   il nome segue il template della regola anche su un nome lungo
--  34)   la frase dell'operatore e' quella del catalogo
--  35)   ⭐ D-PI-5 sulla testata di un documento: un billing account che non
--        esiste lo dice la a09 (E_PADRE_INESISTENTE sul campo), non il guard
--        dell'emittente z10 (E_BILLING_ACCOUNT_NOT_FOUND, 404 senza campo)
--  36)   ⭐ un padre sotto row security anche per il proprietario (FORCE, e una
--        policy che non mostra niente): il trigger tace, e la chiave che
--        esiste passa, perche' la FK legge senza RLS (non
--        E_DBOPS_CHIAMATA_NON_VALIDA, che fermava ogni scrittura della figlia)
--  37)   ...e la chiave che non esiste la dice la FK (23503)
--  38)   ...e ATTIVO resta com'era: fn_padre_trovato su quel padre rifiuta
--        (la sua lettura e' una garanzia, una lettura parziale sarebbe falsa)
--  38b)  ⭐ la regola per FK lo dice: PADRE_SOTTO_RLS, ma giudicabile per
--        struttura; e il perimetro tiene il trigger (D-FK-2 a: i motivi del
--        proprietario non decidono il perimetro)
--  38c)  ⭐ il padre che il proprietario non legge: PADRE_NON_LEGGIBILE, e il
--        perimetro tiene il trigger
--
-- Scopo:
--  - il criterio per tabella sta in dbops.fn_padri_esistenti_perimetro, quello
--    per FK in dbops.fn_padri_esistenti_fk, e i presidi li chiamano invece di
--    ricalcolarli;
--  - i casi si COSTRUISCONO (regola zero): FK differibile, riga che nomina se
--    stessa, CTE, partizione, FK NOT VALID non si cercano nei dati di oggi.
-- ⚠️ I test 6-10 vanno PRIMA che lo schema di prova esista.
-- ⚠️ Gira da owner (DDL): la lettura fuori dalla row security la provano, come
--   app, i pgTAP dei domini (anagrafiche/test-clienti-garanzia-tipo-catalogo-v1).
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(51);

-- L'esito di un'istruzione: 'ok'; per un errore di dominio il codice e il
-- campo (canali CONSTRAINT e COLUMN di script.fn_log_and_raise_error); per
-- ogni altro errore lo SQLSTATE e il vincolo.
CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
    v_campo  text;
    v_stato  text;
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME, v_campo = COLUMN_NAME,
                            v_stato = RETURNED_SQLSTATE;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice || '/' || COALESCE(NULLIF(v_campo, ''), '-');
    END IF;
    RETURN v_stato || '/' || COALESCE(NULLIF(v_codice, ''), '-');
END;
$f$;

CREATE FUNCTION pg_temp.frase(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_msg text;
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_msg = MESSAGE_TEXT;
    RETURN v_msg;
END;
$f$;

-- I trigger della funzione su una tabella (montati sulla tabella stessa).
CREATE FUNCTION pg_temp.vivi(p_rel regclass) RETURNS text[]
LANGUAGE sql AS $f$
    SELECT COALESCE(array_agg(tg.tgname::text ORDER BY tg.tgname), ARRAY[]::text[])
      FROM pg_catalog.pg_trigger tg
      JOIN pg_catalog.pg_proc p ON p.oid = tg.tgfoid
     WHERE tg.tgrelid = p_rel
       AND tg.tgparentid = 0
       AND p.proname = 'trgfn_padri_esistenti'
       AND p.pronamespace = 'script'::regnamespace;
$f$;

-- ============================================================
-- Gli oggetti
-- ============================================================
SELECT has_function('script', 'trgfn_padri_esistenti', ARRAY[]::text[],
    '1) script.trgfn_padri_esistenti() esiste');
SELECT has_function('dbops', 'fn_padri_esistenti_perimetro', ARRAY['text[]'],
    '2) dbops.fn_padri_esistenti_perimetro(text[]) esiste');
SELECT has_function('dbops', 'fn_run_automations_padri_esistenti', ARRAY['text', 'text[]', 'boolean'],
    '3) dbops.fn_run_automations_padri_esistenti(text, text[], boolean) esiste');
SELECT has_function('dbops', 'fn_trigger_padri_mancanti', ARRAY['oid', 'name', 'jsonb', 'jsonb'],
    '4) dbops.fn_trigger_padri_mancanti(oid, name, jsonb, jsonb) esiste');
SELECT has_table('dbops', 'automazione_padri_eccezioni',
    '5) dbops.automazione_padri_eccezioni esiste');
SELECT has_function('dbops', 'fn_padri_esistenti_fk', ARRAY['oid'],
    '5b) dbops.fn_padri_esistenti_fk(oid) esiste');
SELECT ok(
    (SELECT p.prosecdef FROM pg_catalog.pg_proc p
      WHERE p.oid = 'dbops.fn_padri_esistenti_fk(oid)'::regprocedure)
    AND has_function_privilege('zeroerp_app', 'dbops.fn_padri_esistenti_fk(oid)', 'EXECUTE'),
    '5c) fn_padri_esistenti_fk e'' SECURITY DEFINER, e il ruolo applicativo la esegue');

-- Una riga per FK della regola: vincolo, motivo (- = la giudica),
-- per_struttura, trigger_vivo.
CREATE FUNCTION pg_temp.fk(p_rel regclass) RETURNS text[]
LANGUAGE sql AS $f$
    SELECT COALESCE(array_agg(k.vincolo || ' ' || COALESCE(k.tace, '-') || ' '
                              || k.per_struttura::text || ' ' || k.trigger_vivo::text
                              ORDER BY k.fk_attnum, k.vincolo), ARRAY[]::text[])
      FROM dbops.fn_padri_esistenti_fk(p_rel) AS k;
$f$;

-- ============================================================
-- ⭐ I presidi, su tutto il database
-- ============================================================
SELECT is(
    (SELECT COALESCE(array_agg(d.schema_name || '.' || d.table_name || ' ' || d.azione
                               ORDER BY d.schema_name, d.table_name), ARRAY[]::text[])
       FROM dbops.fn_padri_esistenti_perimetro(NULL) AS d
      WHERE d.azione IS NOT NULL),
    ARRAY[]::text[],
    '6) nessuna tabella dell''ambito ha il trigger della chiave inesistente da allineare');

SELECT is(
    (SELECT array_agg(r.enabled::text || ' ' || r.exec_mode || ' ' || r.target_schema || ' '
                      || r.target_table || ' ' || r.name_template ORDER BY r.id)
       FROM dbops.automation_rules_tbl r
      WHERE r.rule_type = 'PADRI_ESISTENTI'),
    ARRAY['true AUTO *all *all trg_{table}_a09_padri_esistenti_ins_upd'],
    '7) la regola PADRI_ESISTENTI e'' una, accesa, AUTO, su tutto l''ambito, fase a09');

SELECT ok(
    EXISTS (SELECT 1 FROM dbops.automazione_padri_eccezioni e
             WHERE e.schema_name = 'dbops' AND e.table_name = 'error_log')
    AND cardinality(pg_temp.vivi('dbops.error_log'::regclass)) = 0,
    '8) dbops.error_log e'' un''eccezione (la scrive zeroerp_log via dblink) e non ha il trigger');

SELECT is(
    (SELECT COALESCE(array_agg(DISTINCT tg.tgrelid::regclass::text || ': ' || tg.tgname
                               ORDER BY tg.tgrelid::regclass::text || ': ' || tg.tgname),
                     ARRAY[]::text[])
       FROM pg_catalog.pg_trigger bb
       JOIN pg_catalog.pg_proc p ON p.oid = bb.tgfoid
       JOIN pg_catalog.pg_trigger tg
         ON tg.tgrelid = bb.tgrelid
        AND NOT tg.tgisinternal
        AND tg.oid <> bb.oid
        AND (tg.tgtype & 2) = 2          -- BEFORE
        AND (tg.tgtype & 1) = 1          -- FOR EACH ROW
        AND ((tg.tgtype & 4) = 4 OR (tg.tgtype & 16) = 16)   -- INSERT o UPDATE
        AND tg.tgname COLLATE "C" < bb.tgname COLLATE "C"
        AND tg.tgname !~ '_a0[0-8]_'
      WHERE p.proname = 'trgfn_padri_esistenti'
        AND p.pronamespace = 'script'::regnamespace
        AND bb.tgparentid = 0
        -- il debito dichiarato: prefisso accorciato nei trigger scritti a mano
        AND bb.tgrelid NOT IN ('anagrafiche.emittenti_fiscali_billing_account'::regclass,
                               'vendite.offerte_commerciali_eccezioni_componenti'::regclass,
                               'vendite.resi_righe_accrediti'::regclass,
                               'vendite.resi_righe_riconsegne'::regclass)),
    ARRAY[]::text[],
    '9) nessun BEFORE di riga parla prima del trigger della chiave inesistente, tranne seed (a00), forma (a01) e immutabilita'' (a05), fuori dal debito dichiarato');

SELECT ok(
    to_regprocedure('anagrafiche.trgfn_clienti_guard_cataloghi()') IS NULL
    AND NOT EXISTS (SELECT 1 FROM pg_catalog.pg_trigger tg
                     WHERE tg.tgrelid = 'anagrafiche.clienti'::regclass
                       AND tg.tgname = 'trg_clienti_a10_guard_cataloghi_ins_upd')
    AND cardinality(pg_temp.vivi('anagrafiche.clienti'::regclass)) = 1,
    '10) il guard dei cataloghi del cliente e'' ritirato, e il cliente ha il trigger PADRI_ESISTENTI');

-- ============================================================
-- Lo schema di prova
-- ============================================================
CREATE SCHEMA pgtap_padri;
CREATE TABLE pgtap_padri.p_cat (
    id     integer PRIMARY KEY,
    codice text CONSTRAINT uq_pgtap_padri_p_cat_codice UNIQUE
);
INSERT INTO pgtap_padri.p_cat VALUES (1, 'UNO'), (2, 'DUE');

CREATE TABLE pgtap_padri.f (
    id      integer PRIMARY KEY,
    cat_id  integer CONSTRAINT fk_pgtap_f_cat REFERENCES pgtap_padri.p_cat (id),
    cod     text    CONSTRAINT fk_pgtap_f_cod REFERENCES pgtap_padri.p_cat (codice),
    def_id  integer CONSTRAINT fk_pgtap_f_def REFERENCES pgtap_padri.p_cat (id)
                    DEFERRABLE INITIALLY DEFERRED,
    self_id integer CONSTRAINT fk_pgtap_f_self REFERENCES pgtap_padri.f (id),
    nota    text
);
-- Una tabella senza FK, e una con la sola FK a due colonne.
CREATE TABLE pgtap_padri.senza (id integer PRIMARY KEY);
CREATE TABLE pgtap_padri.p_comp (a integer, b integer, PRIMARY KEY (a, b));
CREATE TABLE pgtap_padri.comp (
    id integer PRIMARY KEY, a integer, b integer,
    CONSTRAINT fk_pgtap_comp FOREIGN KEY (a, b) REFERENCES pgtap_padri.p_comp (a, b)
);
-- Una partizionata: il trigger sta sulla radice.
CREATE TABLE pgtap_padri.part (
    id     integer,
    anno   integer,
    cat_id integer CONSTRAINT fk_pgtap_part_cat REFERENCES pgtap_padri.p_cat (id),
    PRIMARY KEY (id, anno)
) PARTITION BY LIST (anno);
CREATE TABLE pgtap_padri.part_2026 PARTITION OF pgtap_padri.part FOR VALUES IN (2026);

-- Una riga con la chiave rotta, scritta prima del trigger: la sua FK arriva
-- NOT VALID, come una FK aggiunta su dati gia' scritti.
CREATE TABLE pgtap_padri.vecchia (
    id     integer PRIMARY KEY,
    cat_id integer,
    nota   text
);
INSERT INTO pgtap_padri.vecchia VALUES (1, 99, 'scritta prima');
ALTER TABLE pgtap_padri.vecchia
    ADD CONSTRAINT fk_pgtap_vecchia_cat FOREIGN KEY (cat_id) REFERENCES pgtap_padri.p_cat (id) NOT VALID;

-- Un albero: la sola FK e' verso la propria tabella.
CREATE TABLE pgtap_padri.albero (
    id       integer PRIMARY KEY,
    padre_id integer CONSTRAINT fk_pgtap_albero_padre REFERENCES pgtap_padri.albero (id)
);
-- Un albero partizionato: la FK della partizione punta alla radice.
CREATE TABLE pgtap_padri.pself (
    id       integer PRIMARY KEY,
    padre_id integer CONSTRAINT fk_pgtap_pself_padre REFERENCES pgtap_padri.pself (id)
) PARTITION BY RANGE (id);
CREATE TABLE pgtap_padri.pself_1 PARTITION OF pgtap_padri.pself FOR VALUES FROM (1) TO (100);
-- Un padre partizionato, e una figlia con una FK di una colonna verso di lui.
CREATE TABLE pgtap_padri.pnote (
    id integer PRIMARY KEY
) PARTITION BY RANGE (id);
CREATE TABLE pgtap_padri.pnote_a PARTITION OF pgtap_padri.pnote FOR VALUES FROM (1) TO (100);
CREATE TABLE pgtap_padri.pnote_b PARTITION OF pgtap_padri.pnote FOR VALUES FROM (100) TO (200);
INSERT INTO pgtap_padri.pnote VALUES (10), (150);
CREATE TABLE pgtap_padri.usa_note (
    id      integer PRIMARY KEY,
    nota_id integer CONSTRAINT fk_pgtap_usa_note REFERENCES pgtap_padri.pnote (id)
);

SELECT is(
    (SELECT array_agg(d.table_name || ' ' || COALESCE(d.azione, '-') ORDER BY d.table_name)
       FROM dbops.fn_padri_esistenti_perimetro(ARRAY['pgtap_padri']) AS d),
    ARRAY['f CREA', 'part CREA', 'usa_note CREA', 'vecchia CREA'],
    '11) CREA su f, sulla radice part, su usa_note e su vecchia; niente su senza, comp (FK a due colonne), p_cat, pnote, la partizione, e sugli alberi albero e pself (D-FK-2 a)');

SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], true);
SELECT is(
    (SELECT count(*)::int
       FROM pg_catalog.pg_trigger tg
       JOIN pg_catalog.pg_proc p ON p.oid = tg.tgfoid
       JOIN pg_catalog.pg_class c ON c.oid = tg.tgrelid
      WHERE p.proname = 'trgfn_padri_esistenti'
        AND c.relnamespace = 'pgtap_padri'::regnamespace),
    0,
    '12) dry run: nessun trigger montato');

SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], false);
SELECT is(
    (SELECT array_agg(tg.tgname || ' ' || (tg.tgtype & 2 = 2)::text || ' ' || (tg.tgtype & 1 = 1)::text
                      || ' ' || (tg.tgtype & 4 = 4)::text || ' ' || (tg.tgtype & 16 = 16)::text
                      ORDER BY tg.tgname)
       FROM pg_catalog.pg_trigger tg
      WHERE tg.tgrelid = 'pgtap_padri.f'::regclass
        AND tg.tgfoid = 'script.trgfn_padri_esistenti'::regproc),
    ARRAY['trg_f_a09_padri_esistenti_ins_upd true true true true'],
    '13) un trigger solo su f, BEFORE, FOR EACH ROW, INSERT e UPDATE, col nome del template');

SELECT is(
    pg_temp.fk('pgtap_padri.f'),
    ARRAY['fk_pgtap_f_cat - true true', 'fk_pgtap_f_cod - true true',
          'fk_pgtap_f_def DIFFERIBILE false true', 'fk_pgtap_f_self AUTORIFERIMENTO false true'],
    '13b) su f la regola per FK giudica la FK verso la PK e quella verso la UNIQUE; tace sulla differibile e sull''autoriferimento');

SELECT is(
    (SELECT array_agg(k.vincolo || ' ' || k.tace || ' ' || COALESCE(k.fk_col, '-') || ' ' || k.trigger_vivo::text)
       FROM dbops.fn_padri_esistenti_fk('pgtap_padri.comp'::regclass) AS k),
    ARRAY['fk_pgtap_comp PIU_COLONNE - false'],
    '13c) la FK di due colonne: PIU_COLONNE, senza colonna, e la tabella non ha il trigger');

SELECT is(
    pg_temp.fk('pgtap_padri.part_2026'),
    ARRAY['fk_pgtap_part_cat - true true'],
    '13d) sulla partizione la FK clonata dalla radice si giudica, e il trigger clonato conta come vivo');

SELECT is(
    (SELECT array_agg(k.vincolo || ' ' || k.padre_nome || ' ' || COALESCE(k.tace, '-'))
       FROM dbops.fn_padri_esistenti_fk('pgtap_padri.usa_note'::regclass) AS k),
    ARRAY['fk_pgtap_usa_note pgtap_padri.pnote -'],
    '13e) la FK verso una partizionata: una riga sola, verso la radice, non i cloni verso le partizioni del padre');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.usa_note VALUES (1, 150)$$),
    'ok',
    '13f) la chiave che sta nella seconda partizione del padre passa');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.usa_note VALUES (2, 199)$$),
    'E_PADRE_INESISTENTE/nota_id',
    '13g) la chiave che non sta in nessuna partizione del padre: E_PADRE_INESISTENTE sul campo');

SELECT is(
    (SELECT array_agg(DISTINCT COALESCE(k.tace, '-') || ' ' || k.per_struttura::text)
       FROM unnest(ARRAY['pgtap_padri.albero', 'pgtap_padri.pself', 'pgtap_padri.pself_1']::regclass[]) AS t(rel)
       CROSS JOIN LATERAL dbops.fn_padri_esistenti_fk(t.rel) AS k),
    ARRAY['AUTORIFERIMENTO false'],
    '13h) l''albero, e l''albero partizionato sulla radice e sulla partizione: AUTORIFERIMENTO, non per struttura');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.f (id, cat_id) VALUES (1, 99)$$),
    'E_PADRE_INESISTENTE/cat_id',
    '14) INSERT con una chiave che non esiste: E_PADRE_INESISTENTE sul campo cat_id');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.f (id, cod) VALUES (1, 'NESSUNO')$$),
    'E_PADRE_INESISTENTE/cod',
    '15) la chiave verso una UNIQUE che non e'' la PK: lo stesso codice, sul campo cod');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.f (id, cat_id, cod) VALUES (1, 1, 'DUE')$$),
    'ok',
    '16) la chiave che esiste passa');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.f (id, cat_id, cod) VALUES (2, NULL, NULL)$$),
    'ok',
    '17) la chiave NULL passa');

SELECT is(
    pg_temp.esito($$UPDATE pgtap_padri.vecchia SET nota = 'riscritta' WHERE id = 1$$),
    '23503/fk_pgtap_vecchia_cat',
    '18) un UPDATE che non cambia la chiave: il trigger tace (non E_PADRE_INESISTENTE), parla la FK sulla riga nata in questa transazione');

SELECT is(
    pg_temp.esito($$UPDATE pgtap_padri.f SET cat_id = 77 WHERE id = 1$$),
    'E_PADRE_INESISTENTE/cat_id',
    '19) un UPDATE che cambia la chiave verso una che non esiste: il codice, sul campo');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.f (id, def_id) VALUES (3, 55)$$),
    '23503/fk_pgtap_f_def',
    '20) la FK differibile: il trigger tace e parla la FK (qui IMMEDIATE, al COMMIT altrimenti)');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.f (id, self_id) VALUES (10, 10)$$),
    'ok',
    '21) la riga che nomina se stessa passa: la FK la vede a fine istruzione');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.f (id, self_id) VALUES (11, 12), (12, NULL)$$),
    'ok',
    '21b) Q-PI-3 (a): una riga che punta a una riga piu'' avanti nella stessa istruzione passa, come per la FK');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.f (id, self_id) VALUES (13, 999)$$),
    '23503/fk_pgtap_f_self',
    '21c) sull''autoriferimento il trigger tace: la chiave inesistente la dice la FK');

SELECT is(
    pg_temp.esito($$WITH c AS (INSERT INTO pgtap_padri.p_cat VALUES (50, 'CINQUANTA') RETURNING id)
                    INSERT INTO pgtap_padri.f (id, cat_id) SELECT 20, c.id FROM c$$),
    'ok',
    '22) il padre scritto nella stessa istruzione e'' visto: la lettura e'' VOLATILE');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.part (id, anno, cat_id) VALUES (1, 2026, 99)$$),
    'E_PADRE_INESISTENTE/cat_id',
    '23) la partizione: il trigger della radice rifiuta la chiave inesistente col codice');

SELECT is(
    pg_temp.esito($$SELECT * FROM dbops.fn_trigger_padri_mancanti(
                      'anagrafiche.clienti'::regclass, 'trg_clienti_gen_tx_id_ins_upd', '{}'::jsonb, NULL)$$),
    'E_DBOPS_CHIAMATA_NON_VALIDA/p_trigger',
    '24) la lettura risponde solo al trigger del BB');

CREATE TABLE pgtap_padri.sbagliata (
    id     integer PRIMARY KEY,
    cat_id integer REFERENCES pgtap_padri.p_cat (id)
);
CREATE TRIGGER trg_sbagliata_padri_after
    AFTER INSERT ON pgtap_padri.sbagliata
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_padri_esistenti();
SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.sbagliata VALUES (1, 1)$$),
    'E_TRIGGER_ARGOMENTI_INVALIDI/-',
    '25) montato AFTER: E_TRIGGER_ARGOMENTI_INVALIDI');
DROP TABLE pgtap_padri.sbagliata;

CREATE TEMP TABLE _oid ON COMMIT DROP AS
SELECT tg.oid FROM pg_catalog.pg_trigger tg
 WHERE tg.tgrelid = 'pgtap_padri.f'::regclass
   AND tg.tgfoid = 'script.trgfn_padri_esistenti'::regproc;
SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], false);
SELECT is(
    (SELECT tg.oid FROM pg_catalog.pg_trigger tg
      WHERE tg.tgrelid = 'pgtap_padri.f'::regclass
        AND tg.tgfoid = 'script.trgfn_padri_esistenti'::regproc),
    (SELECT oid FROM _oid),
    '26) un secondo giro non ricrea il trigger (stesso oid)');

INSERT INTO dbops.automazione_padri_eccezioni (schema_name, table_name, motivo)
VALUES ('pgtap_padri', 'f', 'prova del pgTAP');
SELECT is(
    (SELECT d.azione FROM dbops.fn_padri_esistenti_perimetro(ARRAY['pgtap_padri']) AS d
      WHERE d.table_name = 'f'),
    'TOGLIE',
    '27) un''eccezione nuova: TOGLIE');

SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], false);
SELECT is(
    pg_temp.vivi('pgtap_padri.f'::regclass) || ARRAY[pg_temp.esito($$INSERT INTO pgtap_padri.f (id, cat_id) VALUES (30, 99)$$)],
    ARRAY['23503/fk_pgtap_f_cat'],
    '28) il giro toglie il trigger, e sulla tabella in eccezione parla la FK');

ALTER TABLE pgtap_padri.vecchia DROP CONSTRAINT fk_pgtap_vecchia_cat;
SELECT is(
    (SELECT d.azione FROM dbops.fn_padri_esistenti_perimetro(ARRAY['pgtap_padri']) AS d
      WHERE d.table_name = 'vecchia'),
    'TOGLIE',
    '29a) FK tolte: TOGLIE');
SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], false);

-- Senza regola accesa.
UPDATE dbops.automation_rules_tbl SET enabled = false WHERE rule_type = 'PADRI_ESISTENTI';
CREATE TABLE pgtap_padri.nuova (
    id     integer PRIMARY KEY,
    cat_id integer REFERENCES pgtap_padri.p_cat (id)
);
SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], false);
SELECT is(
    pg_temp.vivi('pgtap_padri.nuova'::regclass),
    ARRAY[]::text[],
    '30) senza regola PADRI_ESISTENTI accesa la tabella nuova non si tocca');
SELECT is(
    (SELECT d.azione FROM dbops.fn_padri_esistenti_perimetro(ARRAY['pgtap_padri']) AS d
      WHERE d.table_name = 'nuova'),
    'CREA',
    '31) ...e resta CREA nel perimetro: la convergenza del migrate la nomina e si ferma');
UPDATE dbops.automation_rules_tbl SET enabled = true WHERE rule_type = 'PADRI_ESISTENTI';

-- RIGENERA: due trigger sulla funzione.
SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], false);
CREATE TRIGGER trg_nuova_a09_padri_doppio
    BEFORE INSERT OR UPDATE ON pgtap_padri.nuova
    FOR EACH ROW EXECUTE FUNCTION script.trgfn_padri_esistenti();
SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], false);
SELECT is(
    pg_temp.vivi('pgtap_padri.nuova'::regclass),
    ARRAY['trg_nuova_a09_padri_esistenti_ins_upd'],
    '32) RIGENERA: due trigger sulla funzione diventano quello atteso');

CREATE TABLE pgtap_padri.una_tabella_dal_nome_molto_lungo_che_supera_il_limite (
    id     integer PRIMARY KEY,
    cat_id integer REFERENCES pgtap_padri.p_cat (id)
);
SELECT dbops.fn_run_automations_padri_esistenti('SCHEDULED', ARRAY['pgtap_padri'], false);
SELECT ok(
    (SELECT bool_and(length(n) <= 63 AND n LIKE 'trg_una_tabella_dal_nome_molto_lungo%')
       FROM unnest(pg_temp.vivi('pgtap_padri.una_tabella_dal_nome_molto_lungo_che_supera_il_limite'::regclass)) AS n)
    AND cardinality(pg_temp.vivi('pgtap_padri.una_tabella_dal_nome_molto_lungo_che_supera_il_limite'::regclass)) = 1,
    '33) su un nome lungo il trigger e'' uno, entro 63 caratteri, e comincia col nome della tabella');

SELECT is(
    pg_temp.frase($$INSERT INTO pgtap_padri.nuova VALUES (1, 99)$$),
    (SELECT m.messaggio FROM config.messaggi_errore m
      WHERE m.codice = 'E_PADRE_INESISTENTE' AND m.lingua = 'it'),
    '34) la frase dell''operatore e'' quella del catalogo, senza valori');

-- Sulle testate dei documenti di vendita il guard dell'emittente (z10) risolve
-- l'emittente dal billing account, e su un id inesistente risponderebbe
-- E_BILLING_ACCOUNT_NOT_FOUND. La a09 parla prima: lo dice il test 9 per la
-- forma, questo per la frase (brief §4.5).
SELECT is(
    pg_temp.esito(format('INSERT INTO vendite.ordini (billing_account_id) VALUES (%s)',
                         (SELECT COALESCE(max(b.id), 0) + 1000000 FROM anagrafiche.billing_account b))),
    'E_PADRE_INESISTENTE/billing_account_id',
    '35) testata di un ordine con un billing account che non esiste: E_PADRE_INESISTENTE sul campo, prima del guard dell''emittente');

-- Il padre sotto row security anche per il proprietario: FORCE e una policy
-- che non mostra niente, locali alla transazione. La figlia e' nuova, che ha il
-- trigger (f e' fra le eccezioni dal test 27).
ALTER TABLE pgtap_padri.p_cat ENABLE ROW LEVEL SECURITY;
ALTER TABLE pgtap_padri.p_cat FORCE ROW LEVEL SECURITY;
CREATE POLICY pgtap_p_cat_niente ON pgtap_padri.p_cat USING (false);

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.nuova VALUES (2, 1)$$),
    'ok',
    '36) padre sotto row security anche per il proprietario: il trigger tace, e la chiave che esiste passa (la FK legge senza RLS)');

SELECT is(
    pg_temp.esito($$INSERT INTO pgtap_padri.nuova VALUES (3, 99)$$),
    '23503/nuova_cat_id_fkey',
    '37) ...e la chiave che non esiste la dice la FK');

SELECT is(
    pg_temp.esito($$SELECT * FROM dbops.fn_padre_trovato('pgtap', 'pgtap_padri.p_cat'::regclass, 'id', '1', NULL)$$),
    'E_DBOPS_CHIAMATA_NON_VALIDA/p_padre',
    '38) ...mentre fn_padre_trovato, che serve ATTIVO, su quel padre rifiuta: una lettura parziale non e'' una garanzia');

SELECT is(
    pg_temp.fk('pgtap_padri.nuova')
      || ARRAY[(SELECT COALESCE(d.azione, '-') FROM dbops.fn_padri_esistenti_perimetro(ARRAY['pgtap_padri']) AS d
                 WHERE d.table_name = 'nuova')],
    ARRAY['nuova_cat_id_fkey PADRE_SOTTO_RLS true true', '-'],
    '38b) la regola per FK dice PADRE_SOTTO_RLS, giudicabile per struttura; il perimetro tiene il trigger');

REVOKE SELECT ON pgtap_padri.p_cat FROM CURRENT_USER;
SELECT is(
    pg_temp.fk('pgtap_padri.nuova')
      || ARRAY[(SELECT COALESCE(d.azione, '-') FROM dbops.fn_padri_esistenti_perimetro(ARRAY['pgtap_padri']) AS d
                 WHERE d.table_name = 'nuova')],
    ARRAY['nuova_cat_id_fkey PADRE_NON_LEGGIBILE true true', '-'],
    '38c) il padre che il proprietario non legge: PADRE_NON_LEGGIBILE; il perimetro tiene il trigger');

SELECT * FROM finish();
ROLLBACK;
