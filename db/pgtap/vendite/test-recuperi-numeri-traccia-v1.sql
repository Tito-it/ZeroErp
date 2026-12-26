-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: la traccia la scrive solo il proprietario (l'applicazione
--   non ha INSERT), e il perimetro si esercita con ALTER TABLE … FORCE ROW LEVEL
--   SECURITY locale alla transazione. La fixture costruisce due aziende.
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: la TRACCIA dei recuperi di numeri di fattura e il permesso della
--       procedura — sola aggiunta, senza scadenza, in sola lettura per
--       l'applicazione, visibile per azienda
-- ChangeSet: 00_schema/vendite/20261223-72 (vendite.recuperi_numeri,
--            vendite.recuperi_numeri_fatture),
--            90_end/20261223-74 (la porta di sola lettura),
--            20_code/vendite/20261224-46 (vendite.vw_recuperi_numeri) e il
--            seed della lista vendite.recuperi_numeri in 80_data/sql/ui;
--            l'azione recupera_numeri_fatture, il codice
--            E_RECUPERO_TRACCIA_IMMUTABILE e le eccezioni ATTIVO nei CSV
-- Brief: brief-db-fattura-numerata-non-inviata, C-3, S-8, §10; D-P5-1, §13.6
--
-- Le asserzioni di postura leggono il catalogo (has_table_privilege col nome
--   del ruolo): non dipendono da chi e' connesso. Il rifiuto delle scritture
--   dell'applicazione non si prova da qui col comportamento: da proprietario
--   passerebbe.
--
-- Elenco test (plan 20):
--    1) postura: zeroerp_app legge l'atto e non lo scrive
--    2) postura: zeroerp_app legge le fatture liberate e non le scrive
--    3) le due tabelle hanno la row security accesa, senza FORCE, con una
--       sola policy ciascuna, di sola lettura
--    4) la sola aggiunta e' montata su tutte e due: BEFORE UPDATE OR DELETE,
--       script.trgfn_prevent_modification_generic, col codice della traccia
--    5) la traccia non scade e non trattiene la fattura: nessuna colonna
--       cleanup_at, nessuna chiave esterna verso vendite.fatture o
--       vendite.fatturazione_lotti
--    6) le chiavi verso azienda e registro sono fra le eccezioni ATTIVO
--    7) l'azione recupera_numeri_fatture e' nel catalogo: vendite, attiva,
--       pericolosa, livello minimo TUTTO
--    8) il proprietario scrive un atto con la sua fattura
--    9) UPDATE dell'atto   -> E_RECUPERO_TRACCIA_IMMUTABILE
--   10) DELETE dell'atto   -> E_RECUPERO_TRACCIA_IMMUTABILE
--   11) UPDATE della fattura liberata -> E_RECUPERO_TRACCIA_IMMUTABILE
--   12) DELETE della fattura liberata -> E_RECUPERO_TRACCIA_IMMUTABILE
--   13) un atto senza motivo non nasce (23514)
--   14) RLS: l'operatore dell'azienda vede l'atto e la sua fattura
--   15) RLS: l'operatore di un'altra azienda non vede ne' l'uno ne' l'altra
--   16) RLS: senza veste di operatore non si vede niente
--   17) la vista dei recuperi: security_invoker, e zeroerp_app la legge
--       soltanto
--   18) la vista da' una riga per atto: la coda, i conti delle fatture e dei
--       lotti, il registro, l'azienda e chi l'ha fatto
--   19) RLS attraverso la vista: l'azienda vede il suo recupero, un'altra
--       azienda e chi non ha veste no
--   20) il seed della lista vendite.recuperi_numeri: legge la vista, ha il
--       perimetro e non il bollino, ogni colonna attiva ha il suo campo nella
--       vista, l'azienda e' esposta, il preset di sistema ha colonne visibili
-- ------------------------------------------------------------
BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che chiude in ROLLBACK non scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- L'ALTRA azienda, col suo operatore. Si costruisce PRIMA del mondo: con un
-- contesto aperto il builder del mondo riusa l'azienda di chi agisce.
CREATE TEMP TABLE t_altro AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP recuperi traccia');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(20);

-- L'esito di un'istruzione: 'ok', il codice di dominio, oppure SQLSTATE e messaggio.
CREATE FUNCTION pg_temp.esito(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
    v_stato  text;
    v_msg    text;
BEGIN
    EXECUTE p_sql;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME, v_stato = RETURNED_SQLSTATE,
                            v_msg = MESSAGE_TEXT;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice;
    END IF;
    RETURN v_stato || ': ' || v_msg;
END;
$f$;

-- Che cosa vede chi e' connesso: atti e fatture liberate della fixture.
CREATE FUNCTION pg_temp.visti(p_recupero_id bigint) RETURNS text
LANGUAGE sql AS $f$
    SELECT 'atti=' || (SELECT count(*) FROM vendite.recuperi_numeri r WHERE r.id = p_recupero_id)
        || ' fatture=' || (SELECT count(*) FROM vendite.recuperi_numeri_fatture f
                            WHERE f.recupero_id = p_recupero_id);
$f$;

-- ============================================================
-- La forma
-- ============================================================
SELECT is(
    (SELECT concat_ws(',',
                has_table_privilege('zeroerp_app', c.oid, 'SELECT'),
                has_table_privilege('zeroerp_app', c.oid, 'INSERT'),
                has_table_privilege('zeroerp_app', c.oid, 'UPDATE'),
                has_table_privilege('zeroerp_app', c.oid, 'DELETE'),
                has_table_privilege('zeroerp_app', c.oid, 'TRUNCATE'))
       FROM pg_catalog.pg_class c
      WHERE c.oid = to_regclass('vendite.recuperi_numeri')),
    't,f,f,f,f',
    '1) postura: zeroerp_app legge l''atto di recupero e non lo scrive');

SELECT is(
    (SELECT concat_ws(',',
                has_table_privilege('zeroerp_app', c.oid, 'SELECT'),
                has_table_privilege('zeroerp_app', c.oid, 'INSERT'),
                has_table_privilege('zeroerp_app', c.oid, 'UPDATE'),
                has_table_privilege('zeroerp_app', c.oid, 'DELETE'),
                has_table_privilege('zeroerp_app', c.oid, 'TRUNCATE'))
       FROM pg_catalog.pg_class c
      WHERE c.oid = to_regclass('vendite.recuperi_numeri_fatture')),
    't,f,f,f,f',
    '2) postura: zeroerp_app legge le fatture liberate e non le scrive');

SELECT is(
    (SELECT string_agg(
                c.relname::text || ':rls=' || c.relrowsecurity || ',force=' || c.relforcerowsecurity
                || ',policy=' || (SELECT string_agg(p.polname::text || '/' || p.polcmd::text, '+' ORDER BY p.polname)
                                    FROM pg_catalog.pg_policy p WHERE p.polrelid = c.oid),
                ' ' ORDER BY c.relname)
       FROM pg_catalog.pg_class c
      WHERE c.oid IN (to_regclass('vendite.recuperi_numeri'),
                      to_regclass('vendite.recuperi_numeri_fatture'))),
    'recuperi_numeri:rls=true,force=false,policy=rls_recuperi_numeri_ef_whitelist/r '
    || 'recuperi_numeri_fatture:rls=true,force=false,policy=rls_recuperi_numeri_fatture_via_recupero/r',
    '3) row security accesa, senza FORCE, una sola policy per tabella e di sola lettura');

-- tgtype: 1 riga, 2 BEFORE, 8 DELETE, 16 UPDATE = 27; niente INSERT (4).
-- tgargs: gli argomenti del montaggio, separati da un byte zero (qui \000).
SELECT is(
    (SELECT string_agg(c.relname::text || ':' || t.tgtype || ':' || encode(t.tgargs, 'escape'),
                       ' ' ORDER BY c.relname)
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
      WHERE t.tgrelid IN (to_regclass('vendite.recuperi_numeri'),
                          to_regclass('vendite.recuperi_numeri_fatture'))
        AND t.tgfoid = to_regprocedure('script.trgfn_prevent_modification_generic()')
        AND NOT t.tgisinternal
        AND t.tgenabled <> 'D'),
    'recuperi_numeri:27:E_RECUPERO_TRACCIA_IMMUTABILE\000id\000'
    || ' recuperi_numeri_fatture:27:E_RECUPERO_TRACCIA_IMMUTABILE\000recupero_id\000',
    '4) la sola aggiunta e'' montata su tutte e due le tabelle, per UPDATE e DELETE');

SELECT is(
    (SELECT 'cleanup_at=' || (SELECT count(*)
                                FROM pg_catalog.pg_attribute a
                               WHERE a.attrelid IN (to_regclass('vendite.recuperi_numeri'),
                                                    to_regclass('vendite.recuperi_numeri_fatture'))
                                 AND a.attname = 'cleanup_at' AND NOT a.attisdropped)
         || ' fk_verso_fattura_o_lotto=' || (SELECT count(*)
                                FROM pg_catalog.pg_constraint k
                               WHERE k.contype = 'f'
                                 AND k.conrelid IN (to_regclass('vendite.recuperi_numeri'),
                                                    to_regclass('vendite.recuperi_numeri_fatture'))
                                 AND k.confrelid IN (to_regclass('vendite.fatture'),
                                                     to_regclass('vendite.fatturazione_lotti')))),
    'cleanup_at=0 fk_verso_fattura_o_lotto=0',
    '5) la traccia non scade e non trattiene ne'' la fattura ne'' il lotto');

SELECT is(
    (SELECT string_agg(e.tabella_figlia || '.' || e.colonna_fk, ',' ORDER BY e.tabella_figlia, e.colonna_fk)
       FROM dbops.automazione_attivo_eccezioni e
      WHERE e.schema_figlia = 'vendite'
        AND e.tabella_figlia IN ('recuperi_numeri', 'recuperi_numeri_fatture')
        AND e.solo_blocco IS NOT TRUE),
    'recuperi_numeri.emittente_soggetto_ruolo_id,recuperi_numeri.registro_id,recuperi_numeri_fatture.registro_id',
    '6) le chiavi verso azienda e registro sono fra le eccezioni ATTIVO: la traccia e'' storia');

SELECT is(
    (SELECT concat_ws(',', ar.codice, a.attivo, a.pericolosa, a.livello_minimo_area)
       FROM config.azioni_processo a
       JOIN config.aree_funzionali ar ON ar.id = a.area_id
      WHERE a.permission_codename = 'recupera_numeri_fatture'),
    'vendite,t,t,TUTTO',
    '7) l''azione recupera_numeri_fatture e'' nel catalogo: vendite, attiva, pericolosa, livello minimo TUTTO');

-- ============================================================
-- La sola aggiunta, esercitata
-- ============================================================
CREATE TEMP TABLE t_f AS
SELECT f.fattura_id, f.registro_id, f.emittente_soggetto_ruolo_id
  FROM dbops.fn_pgtap_crea_fattura(
           'recuperi traccia F1', 'DRAFT', (SELECT billing_account_id FROM t_mondo)) f;

CREATE TEMP TABLE t_atto (recupero_id bigint);

-- Due istruzioni: la seconda legge l'id che la prima ha scritto, e dentro
-- un'istruzione sola non lo vedrebbe.
CREATE TEMP TABLE t_esito_atto AS
SELECT
    pg_temp.esito(format($q$
        WITH atto AS (
            INSERT INTO vendite.recuperi_numeri
                   (emittente_soggetto_ruolo_id, registro_id, contatore_anno, serie, numero_da,
                    motivo, auth_user_id, contatori)
            VALUES (%s, %s, 2026, '', 185, 'pgTAP: numerate per errore', %s,
                    jsonb_build_array(jsonb_build_object('last_numero', 190, 'last_numero_nuovo', 184)))
            RETURNING id)
        INSERT INTO t_atto SELECT id FROM atto
        $q$,
        (SELECT emittente_soggetto_ruolo_id FROM t_f),
        (SELECT registro_id FROM t_f),
        (SELECT auth_user_id FROM t_mondo))) AS esito;

SELECT is(
    (SELECT esito FROM t_esito_atto)
    || '/' ||
    pg_temp.esito(format($q$
        INSERT INTO vendite.recuperi_numeri_fatture
               (recupero_id, fattura_id, lotto_id, registro_id, contatore_anno, anno, serie,
                numero, data, billing_account_id)
        VALUES (%s, %s, 1, %s, 2026, 2026, '', 185, DATE '2026-12-01', %s)
        $q$,
        (SELECT recupero_id FROM t_atto),
        (SELECT fattura_id FROM t_f),
        (SELECT registro_id FROM t_f),
        (SELECT billing_account_id FROM t_mondo))),
    'ok/ok',
    '8) il proprietario scrive un atto di recupero con la sua fattura liberata');

SELECT is(
    pg_temp.esito(format('UPDATE vendite.recuperi_numeri SET motivo = %L WHERE id = %s',
                         'riscritto', (SELECT recupero_id FROM t_atto))),
    'E_RECUPERO_TRACCIA_IMMUTABILE',
    '9) l''atto non si modifica, nemmeno dal proprietario');

SELECT is(
    pg_temp.esito(format('DELETE FROM vendite.recuperi_numeri WHERE id = %s',
                         (SELECT recupero_id FROM t_atto))),
    'E_RECUPERO_TRACCIA_IMMUTABILE',
    '10) l''atto non si cancella');

SELECT is(
    pg_temp.esito(format('UPDATE vendite.recuperi_numeri_fatture SET numero = 999 WHERE recupero_id = %s',
                         (SELECT recupero_id FROM t_atto))),
    'E_RECUPERO_TRACCIA_IMMUTABILE',
    '11) la fattura liberata non si modifica');

SELECT is(
    pg_temp.esito(format('DELETE FROM vendite.recuperi_numeri_fatture WHERE recupero_id = %s',
                         (SELECT recupero_id FROM t_atto))),
    'E_RECUPERO_TRACCIA_IMMUTABILE',
    '12) la fattura liberata non si cancella');

SELECT matches(
    pg_temp.esito(format($q$
        INSERT INTO vendite.recuperi_numeri
               (emittente_soggetto_ruolo_id, registro_id, contatore_anno, numero_da,
                motivo, auth_user_id, contatori)
        VALUES (%s, %s, 2026, 185, '   ', %s, jsonb_build_array(jsonb_build_object('last_numero', 1)))
        $q$,
        (SELECT emittente_soggetto_ruolo_id FROM t_f),
        (SELECT registro_id FROM t_f),
        (SELECT auth_user_id FROM t_mondo))),
    '^23514: .*chk_recuperi_numeri_motivo_non_vuoto',
    '13) un atto senza motivo non nasce');

-- ============================================================
-- La vista dei recuperi fatti
-- ============================================================
SELECT is(
    (SELECT concat_ws(',',
                c.reloptions::text,
                has_table_privilege('zeroerp_app', c.oid, 'SELECT'),
                has_table_privilege('zeroerp_app', c.oid, 'INSERT'),
                has_table_privilege('zeroerp_app', c.oid, 'UPDATE'),
                has_table_privilege('zeroerp_app', c.oid, 'DELETE'))
       FROM pg_catalog.pg_class c
      WHERE c.oid = to_regclass('vendite.vw_recuperi_numeri')),
    '{security_invoker=true},t,f,f,f',
    '17) la vista dei recuperi e'' security_invoker, e zeroerp_app la legge soltanto');

-- Una seconda fattura liberata, su un ALTRO contatore (anno 0) e un altro
-- lotto: entra nei conti, non nella coda del contatore chiesto.
INSERT INTO vendite.recuperi_numeri_fatture
       (recupero_id, fattura_id, lotto_id, registro_id, contatore_anno, anno, serie,
        numero, data, billing_account_id)
SELECT (SELECT recupero_id FROM t_atto), (SELECT fattura_id FROM t_f) + 1000000, 2,
       (SELECT registro_id FROM t_f), 0, 2026, '', 900, DATE '2026-12-02',
       (SELECT billing_account_id FROM t_mondo);

SELECT is(
    (SELECT concat_ws(',',
                'da=' || v.numero_da, 'a=' || v.numero_a,
                'fatture=' || v.fatture_liberate, 'lotti=' || v.lotti_riaperti,
                'anno=' || v.contatore_anno, 'serie=[' || v.serie || ']',
                'avvisi=' || v.avvisi_accettati, 'plafond=' || v.plafond_movimenti_cancellati,
                'registro=' || (v.registro_codice = (SELECT rf.codice FROM vendite.registri_fatturazione rf
                                                      WHERE rf.id = v.registro_id)),
                'azienda=' || (v.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_f)
                               AND v.emittente_ragione_sociale IS NOT NULL),
                'chi=' || (v.utente = (SELECT c.username FROM script.fn_credenziali() c
                                        WHERE c.auth_user_id = (SELECT auth_user_id FROM t_mondo))),
                'motivo=' || v.motivo)
       FROM vendite.vw_recuperi_numeri v
      WHERE v.recupero_id = (SELECT recupero_id FROM t_atto)),
    'da=185,a=185,fatture=2,lotti=2,anno=2026,serie=[],avvisi=0,plafond=0,registro=true,azienda=true,chi=true,'
    || 'motivo=pgTAP: numerate per errore',
    '18) la vista da'' una riga per atto: coda del contatore chiesto, conti su tutto l''insieme, registro, azienda, chi');

-- ============================================================
-- Il perimetro, esercitato
-- ============================================================
-- Il FORCE rende il proprietario soggetto alle policy, solo in questa
-- transazione: lo spegne il NO FORCE qui sotto, e comunque il ROLLBACK.
ALTER TABLE vendite.recuperi_numeri         FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.recuperi_numeri_fatture FORCE ROW LEVEL SECURITY;

CREATE TEMP TABLE t_visti (chi text, visti text, lista bigint);

INSERT INTO t_visti
SELECT 'azienda', pg_temp.visti((SELECT recupero_id FROM t_atto)),
       (SELECT count(*) FROM vendite.vw_recuperi_numeri v
         WHERE v.recupero_id = (SELECT recupero_id FROM t_atto));

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altro)); END $ctx$;
INSERT INTO t_visti
SELECT 'altra', pg_temp.visti((SELECT recupero_id FROM t_atto)),
       (SELECT count(*) FROM vendite.vw_recuperi_numeri v
         WHERE v.recupero_id = (SELECT recupero_id FROM t_atto));

SELECT set_config('app.ruolo_applicativo', '', true);
INSERT INTO t_visti
SELECT 'nessuna_veste', pg_temp.visti((SELECT recupero_id FROM t_atto)),
       (SELECT count(*) FROM vendite.vw_recuperi_numeri v
         WHERE v.recupero_id = (SELECT recupero_id FROM t_atto));

ALTER TABLE vendite.recuperi_numeri_fatture NO FORCE ROW LEVEL SECURITY;
ALTER TABLE vendite.recuperi_numeri         NO FORCE ROW LEVEL SECURITY;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT is((SELECT visti FROM t_visti WHERE chi = 'azienda'), 'atti=1 fatture=2',
    '14) RLS: l''operatore dell''azienda vede l''atto e le sue fatture liberate');

SELECT is((SELECT visti FROM t_visti WHERE chi = 'altra'), 'atti=0 fatture=0',
    '15) RLS: l''operatore di un''altra azienda non vede ne'' l''atto ne'' la fattura');

SELECT is((SELECT visti FROM t_visti WHERE chi = 'nessuna_veste'), 'atti=0 fatture=0',
    '16) RLS: senza veste di operatore non si vede niente');

SELECT is(
    (SELECT string_agg(chi || '=' || lista, ' ' ORDER BY chi) FROM t_visti),
    'altra=0 azienda=1 nessuna_veste=0',
    '19) RLS attraverso la vista: l''azienda vede il suo recupero, un''altra azienda e chi non ha veste no');

-- Il campo di ogni colonna attiva si cerca fra le colonne della vista, per OID.
SELECT is(
    (SELECT concat_ws(',',
                ld.schema_dati, ld.vista_sql,
                'perimetro=' || ld.perimetro_emittente, 'bollino=' || ld.multi_emittente,
                'campi_fuori_vista=' || (SELECT count(*)
                                           FROM ui.lista_colonna lc
                                          WHERE lc.lista_id = ld.id AND lc.attivo
                                            AND lc.campo_sorgente IS NOT NULL
                                            AND NOT EXISTS (SELECT 1
                                                              FROM pg_catalog.pg_attribute a
                                                             WHERE a.attrelid = to_regclass('vendite.vw_recuperi_numeri')
                                                               AND a.attname = lc.campo_sorgente
                                                               AND a.attnum > 0 AND NOT a.attisdropped)),
                'azienda_esposta=' || EXISTS (SELECT 1 FROM ui.lista_colonna lc
                                               WHERE lc.lista_id = ld.id AND lc.attivo
                                                 AND lc.campo_sorgente = 'emittente_ragione_sociale'),
                'visibili_nel_preset=' || ((SELECT count(*)
                                              FROM ui.lista_preset p
                                              JOIN ui.lista_preset_colonna pc ON pc.preset_id = p.id
                                             WHERE p.lista_id = ld.id AND p.ambito = 'sistema'
                                               AND p.attivo AND pc.visibile) > 0))
       FROM ui.lista_definizione ld
      WHERE ld.codice = 'vendite.recuperi_numeri' AND ld.attivo),
    'vendite,vw_recuperi_numeri,perimetro=true,bollino=false,campi_fuori_vista=0,azienda_esposta=true,'
    || 'visibili_nel_preset=true',
    '20) il seed della lista vendite.recuperi_numeri legge la vista, col perimetro e senza bollino');

SELECT * FROM finish();
ROLLBACK;
