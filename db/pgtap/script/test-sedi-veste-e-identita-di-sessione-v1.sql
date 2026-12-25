-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: la veste e l'identita' di sessione si leggono in un posto solo.
--       script.fn_ruolo_applicativo_di_sessione (app.ruolo_applicativo),
--       script.fn_identita_di_sessione (app.current_identita_id), e le due
--       domande costruite sopra: script.fn_sessione_di_altra_veste e
--       script.fn_operatore_nel_contesto. changeSet 20261224-22 ... -42.
--
-- ⛔ IL PUNTO DI QUESTO FILE. Le due GUC arrivano come testo. Lette sul
--   posto, ogni lettore sceglieva da se' che cosa fare di un valore rotto:
--   la policy chiudeva in silenzio, fn_is_super_admin rispondeva false, le
--   catene dei permessi davano il 22P02 grezzo del cast, la veste delle
--   liste diventava NULL, cioe' «tutte le vesti». Ora la risposta e' una:
--   assente o vuota = nessuna veste (NULL); fuori dal dominio =
--   E_SCRIPT_CHIAMATA_NON_VALIDA, che nomina chi stava leggendo.
--
-- ⭐ Il contesto dell'operatore e' lo sfondo: i casi cambiano le GUC con
--   set_config(..., true) e le leggono subito.
-- ⭐ Il presidio legge il catalogo (pg_proc, pg_views, pg_policy): conta i
--   lettori «cattivi», quelli che leggono una delle due GUC da se', e li
--   nomina. Le esenzioni sono un elenco chiuso, ciascuna col motivo;
--   un'esenzione che non legge piu' la GUC (o non esiste) e' rossa anche
--   lei. app.soggetto_ruolo_id non e' di questo file: la legge
--   script.fn_current_identita_context, sola.
--
-- Elenco test (plan 39):
--   La forma
--    1) fn_ruolo_applicativo_di_sessione(text) risponde config.ruolo_applicativo
--    2) fn_identita_di_sessione(text) risponde bigint
--    3) fn_sessione_di_altra_veste(config.ruolo_applicativo, text) risponde boolean
--    4) le quattro funzioni sono STABLE e INVOKER
--   La veste
--    5) GUC vuota: NULL
--    6) ⭐ ogni valore di config.ruolo_applicativo torna com'e'
--    7) fuori dominio: E_SCRIPT_CHIAMATA_NON_VALIDA
--    8) minuscolo: fuori dominio
--    9) spazio in coda: fuori dominio
--   10) la frase nomina chi legge (p_chi)
--   11) ... e senza p_chi il BB stesso
--   L'identita'
--   12) GUC vuota: NULL
--   13) un id: il bigint
--   14) il massimo di bigint
--   15) non numerico: E_SCRIPT_CHIAMATA_NON_VALIDA
--   16) zero
--   17) zeri in testa
--   18) oltre il massimo di bigint
--   19) segno
--   20) la frase nomina chi legge (p_chi)
--   La sessione di un'altra veste
--   21) la veste chiesta: false
--   22) un'altra veste: true
--   23) nessuna veste (job, batch): false
--   24) p_veste NULL: E_SCRIPT_CHIAMATA_NON_VALIDA
--   25) GUC fuori dominio: E_SCRIPT_CHIAMATA_NON_VALIDA, non «altra veste»
--   L'operatore nel contesto
--   26) in veste OPERATORE: l'operatore ha la sua identita'
--   27) ⭐ in veste CLIENTE: ne' identita' ne' super admin
--   28) senza veste: come in veste OPERATORE
--   29) super admin solo con l'identita': e_super_admin implica ha_identita
--   29-bis) ⭐ un super admin costruito: lo e' in veste OPERATORE e senza
--       veste, non in veste CLIENTE
--   I lettori, col valore rotto: uno stesso errore per tutti
--   30) script.fn_is_super_admin
--   31) le tre catene dei permessi
--   32) script.fn_current_identita_context (veste) e (identita')
--   33) ui.fn_veste_corrente
--   Il cancello di una policy
--   34) ⭐ OPERATORE vede, CLIENTE e nessuna veste no, il valore rotto e'
--       un errore e non zero righe
--   35) ⭐ una veste che non esiste e' rifiutata quando la policy nasce
--   Il presidio
--   36) ⭐ nessuna funzione legge le due GUC da se', fuori dall'elenco chiuso
--       delle esenzioni; ogni esenzione esiste e le legge ancora
--   37) ⭐ nessuna vista legge le due GUC da se'
--   38) ⭐ nessuna policy RLS legge le due GUC da se'
-- ------------------------------------------------------------
BEGIN;
SET LOCAL lock_timeout = '5s';
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(39);

-- ============================================================
-- Fixture
-- ============================================================
-- Il messaggio dell'errore sollevato da un'istruzione, o NULL se non solleva.
-- text: l'istruzione da eseguire e il messaggio, non il riflesso di una colonna
CREATE FUNCTION pg_temp.messaggio(p_sql text)
  RETURNS text LANGUAGE plpgsql AS $f$
BEGIN
  EXECUTE p_sql;
  RETURN NULL;
EXCEPTION WHEN OTHERS THEN
  RETURN SQLERRM;
END
$f$;

-- L'operatore del contesto: i casi 26-31 chiedono di lui.
CREATE TEMP TABLE _u AS
SELECT script.fn_utente_di_sessione('pgtap') AS auth_user_id;

-- Le esenzioni: chi legge una delle due GUC senza leggerla come veste o
--   come identita'. Elenco chiuso.
CREATE TEMP TABLE _esenti (oggetto text PRIMARY KEY, motivo text NOT NULL);
INSERT INTO _esenti VALUES
  ('script.fn_ruolo_applicativo_di_sessione',
   'il BB: la sede della lettura della veste'),
  ('script.fn_identita_di_sessione',
   'il BB: la sede della lettura dell''identita'''),
  ('dbops.fn_pgtap_entra_come_super_admin',
   'salva il testo della GUC per rimetterlo, non lo legge come veste'),
  ('dbops.fn_pgtap_articolo_correggi_struttura',
   'salva e ripristina il testo della GUC, non lo legge come veste');

-- I lettori sul catalogo: funzioni e procedure, dal testo intero
--   (pg_get_functiondef: anche i corpi BEGIN ATOMIC, che prosrc non ha) senza
--   i commenti di riga. Nome qualificato a mano: regprocedure dipende dal
--   search_path.
CREATE TEMP TABLE _lettori AS
SELECT DISTINCT n.nspname || '.' || p.proname AS oggetto
  FROM pg_catalog.pg_proc p
  JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
 WHERE p.prokind IN ('f', 'p')
   AND n.nspname NOT IN ('pg_catalog', 'information_schema')
   AND n.nspname NOT LIKE 'pg\_temp\_%'
   AND regexp_replace(pg_catalog.pg_get_functiondef(p.oid), '--[^\n]*', '', 'g')
         ~ 'current_setting\(\s*''app\.(ruolo_applicativo|current_identita_id)''';

-- ============================================================
-- 1-4) La forma
-- ============================================================
SELECT function_returns('script', 'fn_ruolo_applicativo_di_sessione', ARRAY['text'],
    'config.ruolo_applicativo',
    '1) script.fn_ruolo_applicativo_di_sessione(text) risponde config.ruolo_applicativo');
SELECT function_returns('script', 'fn_identita_di_sessione', ARRAY['text'], 'bigint',
    '2) script.fn_identita_di_sessione(text) risponde bigint');
SELECT function_returns('script', 'fn_sessione_di_altra_veste',
    ARRAY['config.ruolo_applicativo', 'text'], 'boolean',
    '3) script.fn_sessione_di_altra_veste(config.ruolo_applicativo, text) risponde boolean');
SELECT is((SELECT string_agg(p.proname || '=' || p.provolatile::text || '|' || p.prosecdef::text,
                             ', ' ORDER BY p.proname)
             FROM pg_catalog.pg_proc p
             JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
            WHERE n.nspname = 'script'
              AND p.proname IN ('fn_ruolo_applicativo_di_sessione', 'fn_identita_di_sessione',
                                'fn_sessione_di_altra_veste', 'fn_operatore_nel_contesto')),
    'fn_identita_di_sessione=s|false, fn_operatore_nel_contesto=s|false, '
    || 'fn_ruolo_applicativo_di_sessione=s|false, fn_sessione_di_altra_veste=s|false',
    '4) le quattro funzioni: STABLE, INVOKER, una firma ciascuna');

-- ============================================================
-- 5-11) La veste
-- ============================================================
SELECT set_config('app.ruolo_applicativo', '', true);
SELECT is(script.fn_ruolo_applicativo_di_sessione('pgtap'), NULL::config.ruolo_applicativo,
    '5) GUC vuota: NULL, nessuna veste');

-- Ogni etichetta dell'enum, dal catalogo: una veste nuova entra nel test da sola.
CREATE TEMP TABLE _vesti AS
SELECT e.enumlabel::text AS veste, NULL::text AS letta
  FROM pg_catalog.pg_enum e
 WHERE e.enumtypid = 'config.ruolo_applicativo'::regtype;
DO $vesti$
DECLARE
    v_riga record;
BEGIN
    FOR v_riga IN SELECT veste FROM _vesti LOOP
        PERFORM set_config('app.ruolo_applicativo', v_riga.veste, true);
        UPDATE _vesti
           SET letta = script.fn_ruolo_applicativo_di_sessione('pgtap')::text
         WHERE veste = v_riga.veste;
    END LOOP;
END
$vesti$;
SELECT is((SELECT count(*) FILTER (WHERE letta IS DISTINCT FROM veste)::text || ' diverse su '
                  || (count(*) > 0)::text
             FROM _vesti),
    '0 diverse su true',
    '6) ⭐ ogni valore di config.ruolo_applicativo torna com''e''');

SELECT set_config('app.ruolo_applicativo', 'NON_UNA_VESTE', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT script.fn_ruolo_applicativo_di_sessione('pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '7) fuori dominio: E_SCRIPT_CHIAMATA_NON_VALIDA, non NULL');

SELECT set_config('app.ruolo_applicativo', 'operatore', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT script.fn_ruolo_applicativo_di_sessione('pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '8) minuscolo: fuori dominio');

SELECT set_config('app.ruolo_applicativo', 'OPERATORE ', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT script.fn_ruolo_applicativo_di_sessione('pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '9) spazio in coda: fuori dominio');

SELECT set_config('app.ruolo_applicativo', 'NON_UNA_VESTE', true);
SELECT ok(pg_temp.messaggio($$ SELECT script.fn_ruolo_applicativo_di_sessione('pgtap.chi_legge') $$)
            LIKE '%pgtap.chi_legge%',
    '10) la frase nomina chi legge (p_chi)');
SELECT ok(pg_temp.messaggio($$ SELECT script.fn_ruolo_applicativo_di_sessione() $$)
            LIKE '%script.fn_ruolo_applicativo_di_sessione%',
    '11) ... e senza p_chi il BB stesso');
SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);

-- ============================================================
-- 12-20) L'identita'
-- ============================================================
SELECT set_config('app.current_identita_id', '', true);
SELECT is(script.fn_identita_di_sessione('pgtap'), NULL::bigint,
    '12) GUC vuota: NULL');

SELECT set_config('app.current_identita_id', '42', true);
SELECT is(script.fn_identita_di_sessione('pgtap'), 42::bigint,
    '13) un id: il bigint');

SELECT set_config('app.current_identita_id', '9223372036854775807', true);
SELECT is(script.fn_identita_di_sessione('pgtap'), 9223372036854775807::bigint,
    '14) il massimo di bigint');

SELECT set_config('app.current_identita_id', 'non-un-id', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT script.fn_identita_di_sessione('pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '15) non numerico: E_SCRIPT_CHIAMATA_NON_VALIDA, non il 22P02');

SELECT set_config('app.current_identita_id', '0', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT script.fn_identita_di_sessione('pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '16) zero: nessuna identita'' ha id 0');

SELECT set_config('app.current_identita_id', '007', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT script.fn_identita_di_sessione('pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '17) zeri in testa');

SELECT set_config('app.current_identita_id', '9223372036854775808', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT script.fn_identita_di_sessione('pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '18) oltre il massimo di bigint');

SELECT set_config('app.current_identita_id', '-5', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT script.fn_identita_di_sessione('pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '19) segno');

SELECT ok(pg_temp.messaggio($$ SELECT script.fn_identita_di_sessione('pgtap.chi_legge') $$)
            LIKE '%pgtap.chi_legge%',
    '20) la frase nomina chi legge (p_chi)');
SELECT set_config('app.current_identita_id', '', true);

-- ============================================================
-- 21-25) La sessione di un'altra veste
-- ============================================================
SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);
SELECT is(script.fn_sessione_di_altra_veste('OPERATORE', 'pgtap'), false,
    '21) la veste chiesta: non e'' un''altra veste');

SELECT set_config('app.ruolo_applicativo', 'CLIENTE', true);
SELECT is(script.fn_sessione_di_altra_veste('OPERATORE', 'pgtap'), true,
    '22) CLIENTE, chiesto OPERATORE: un''altra veste');

SELECT set_config('app.ruolo_applicativo', '', true);
SELECT is(script.fn_sessione_di_altra_veste('OPERATORE', 'pgtap'), false,
    '23) nessuna veste (job, batch): non e'' un''altra veste');

SELECT is(dbops.fn_pgtap_codice_errore(
            $$ SELECT script.fn_sessione_di_altra_veste(NULL::config.ruolo_applicativo, 'pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '24) p_veste NULL: la domanda non ha senso');

SELECT set_config('app.ruolo_applicativo', 'NON_UNA_VESTE', true);
SELECT is(dbops.fn_pgtap_codice_errore(
            $$ SELECT script.fn_sessione_di_altra_veste('OPERATORE', 'pgtap') $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA', '25) GUC fuori dominio: un errore, non «altra veste»');

-- ============================================================
-- 26-29) L'operatore nel contesto
-- ============================================================
SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);
SELECT is((SELECT o.ha_identita
             FROM _u, script.fn_operatore_nel_contesto(_u.auth_user_id, 'pgtap') o),
    true,
    '26) in veste OPERATORE: l''operatore del contesto ha la sua identita''');

SELECT set_config('app.ruolo_applicativo', 'CLIENTE', true);
SELECT is((SELECT o.ha_identita::text || '/' || o.e_super_admin::text
             FROM _u, script.fn_operatore_nel_contesto(_u.auth_user_id, 'pgtap') o),
    'false/false',
    '27) ⭐ in veste CLIENTE: ne'' identita'' di operatore ne'' super admin');

SELECT set_config('app.ruolo_applicativo', '', true);
SELECT is((SELECT o.ha_identita
             FROM _u, script.fn_operatore_nel_contesto(_u.auth_user_id, 'pgtap') o),
    true,
    '28) senza veste (job, batch): come in veste OPERATORE');

SELECT is((SELECT o.ha_identita::text || '/' || o.e_super_admin::text
             FROM script.fn_operatore_nel_contesto(NULL, 'pgtap') o),
    'false/false',
    '29) nessun utente: ne'' identita'' ne'' super admin (super admin solo con l''identita'')');

-- L'operatore del contesto non e' super admin: nei casi 26-28 e_super_admin
--   sarebbe falso comunque. Il ramo vero si prova con un super admin costruito,
--   in veste OPERATORE come ogni fixture.
SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);
CREATE TEMP TABLE _sa AS
SELECT o.auth_user_id
  FROM dbops.fn_pgtap_crea_operatore_umano('pgTAP sedi di sessione SA', p_super_admin := true) o;

CREATE TEMP TABLE _sa_esiti (veste text, esito text);
DO $sa$
DECLARE
    v_veste text;
BEGIN
    FOREACH v_veste IN ARRAY ARRAY['OPERATORE', '', 'CLIENTE'] LOOP
        PERFORM set_config('app.ruolo_applicativo', v_veste, true);
        INSERT INTO _sa_esiti
        SELECT v_veste, o.ha_identita::text || '/' || o.e_super_admin::text
          FROM _sa, script.fn_operatore_nel_contesto(_sa.auth_user_id, 'pgtap') o;
    END LOOP;
    PERFORM set_config('app.ruolo_applicativo', '', true);
END
$sa$;

SELECT is((SELECT string_agg(veste || '=' || esito, ', ' ORDER BY veste) FROM _sa_esiti),
    '=true/true, CLIENTE=false/false, OPERATORE=true/true',
    '29-bis) ⭐ un super admin costruito: lo e'' in veste OPERATORE e senza veste, non in veste CLIENTE');

-- ============================================================
-- 30-33) I lettori, col valore rotto: lo stesso errore per tutti
-- ============================================================
SELECT set_config('app.ruolo_applicativo', 'NON_UNA_VESTE', true);
SELECT is(dbops.fn_pgtap_codice_errore(
            format($$ SELECT script.fn_is_super_admin(%s) $$, (SELECT auth_user_id FROM _u))),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '30) script.fn_is_super_admin: il valore rotto e'' un errore, non «false»');

SELECT is(
    dbops.fn_pgtap_codice_errore(
        format($$ SELECT * FROM script.fn_get_permessi_effettivi_aree(%s) $$, (SELECT auth_user_id FROM _u)))
    || ' ' || dbops.fn_pgtap_codice_errore(
        format($$ SELECT * FROM script.fn_get_permessi_effettivi_azioni(%s) $$, (SELECT auth_user_id FROM _u)))
    || ' ' || dbops.fn_pgtap_codice_errore(
        format($$ SELECT * FROM script.fn_get_permessi_effettivi_oggetti(%s) $$, (SELECT auth_user_id FROM _u))),
    'E_SCRIPT_CHIAMATA_NON_VALIDA E_SCRIPT_CHIAMATA_NON_VALIDA E_SCRIPT_CHIAMATA_NON_VALIDA',
    '31) le tre catene dei permessi: il codice di dominio, non il 22P02 del cast');

SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);
SELECT set_config('app.current_identita_id', 'non-un-id', true);
SELECT is(
    dbops.fn_pgtap_codice_errore($$ SELECT * FROM script.fn_current_identita_context() $$)
    || ' ' || (SELECT dbops.fn_pgtap_codice_errore($$ SELECT * FROM script.fn_current_identita_context() $$)
                 FROM (SELECT set_config('app.current_identita_id', '', true),
                              set_config('app.ruolo_applicativo', 'NON_UNA_VESTE', true)) x),
    'E_SCRIPT_CHIAMATA_NON_VALIDA E_SCRIPT_CHIAMATA_NON_VALIDA',
    '32) script.fn_current_identita_context: identita'' rotta, poi veste rotta');

SELECT set_config('app.current_identita_id', '', true);
SELECT set_config('app.ruolo_applicativo', 'NON_UNA_VESTE', true);
SELECT is(dbops.fn_pgtap_codice_errore($$ SELECT ui.fn_veste_corrente() $$),
    'E_SCRIPT_CHIAMATA_NON_VALIDA',
    '33) ui.fn_veste_corrente: il valore rotto non diventa «tutte le vesti»');
SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);

-- ============================================================
-- 34-35) Il cancello di una policy, costruito. FORCE perche' chi crea la
--    tabella ne e' il proprietario; un ruolo che passa sopra la RLS
--    (superuser, BYPASSRLS) non vedrebbe la policy, e il test lo dice.
-- ============================================================
CREATE TEMP TABLE _cancello (id integer);
INSERT INTO _cancello VALUES (1), (2), (3);
ALTER TABLE _cancello ENABLE ROW LEVEL SECURITY;
ALTER TABLE _cancello FORCE ROW LEVEL SECURITY;
CREATE POLICY p_cancello ON _cancello
    USING ((SELECT script.fn_ruolo_applicativo_di_sessione('pgtap._cancello.p_cancello') = 'OPERATORE'));

CREATE TEMP TABLE _esiti (caso text, esito text);
GRANT ALL ON _esiti TO PUBLIC;
DO $cancello$
DECLARE
    v_caso text;
    v_n    bigint;
BEGIN
    IF NOT row_security_active('_cancello') THEN
        INSERT INTO _esiti VALUES ('rls', 'la RLS non e'' attiva per chi esegue');
        RETURN;
    END IF;
    FOREACH v_caso IN ARRAY ARRAY['OPERATORE', 'CLIENTE', '', 'NON_UNA_VESTE'] LOOP
        PERFORM set_config('app.ruolo_applicativo', v_caso, true);
        BEGIN
            SELECT count(*) INTO v_n FROM _cancello;
            INSERT INTO _esiti VALUES (v_caso, v_n::text);
        EXCEPTION WHEN OTHERS THEN
            INSERT INTO _esiti VALUES (v_caso, 'errore');
        END;
    END LOOP;
    PERFORM set_config('app.ruolo_applicativo', 'OPERATORE', true);
END
$cancello$;

SELECT is((SELECT string_agg(caso || '=' || esito, ', ' ORDER BY caso) FROM _esiti),
    '=0, CLIENTE=0, NON_UNA_VESTE=errore, OPERATORE=3',
    '34) ⭐ il cancello: OPERATORE vede, CLIENTE e nessuna veste no, il valore rotto e'' un errore');

SELECT is(dbops.fn_pgtap_codice_errore($$
            CREATE POLICY p_refuso ON _cancello
                USING ((SELECT script.fn_ruolo_applicativo_di_sessione('pgtap') = 'OPERATRICE')) $$),
    '22P02',
    '35) ⭐ una veste che non esiste e'' rifiutata quando la policy nasce, non chiusa in silenzio');

-- ============================================================
-- 36-38) Il presidio
-- ============================================================
SELECT is(
    (SELECT coalesce(string_agg(l.oggetto, ', ' ORDER BY l.oggetto), '')
       FROM _lettori l
      WHERE NOT EXISTS (SELECT 1 FROM _esenti e WHERE e.oggetto = l.oggetto))
    || ' | '
    || (SELECT coalesce(string_agg(e.oggetto, ', ' ORDER BY e.oggetto), '')
          FROM _esenti e
         WHERE NOT EXISTS (SELECT 1 FROM _lettori l WHERE l.oggetto = e.oggetto)),
    ' | ',
    '36) ⭐ nessuna funzione legge la veste o l''identita'' da se'' (a sinistra), e ogni esenzione le legge ancora (a destra)');

SELECT is((SELECT string_agg(v.schemaname || '.' || v.viewname, ', ' ORDER BY 1)
             FROM pg_catalog.pg_views v
            WHERE v.schemaname NOT IN ('pg_catalog', 'information_schema')
              AND v.definition ~ 'current_setting\(\s*''app\.(ruolo_applicativo|current_identita_id)'''),
    NULL,
    '37) ⭐ nessuna vista legge la veste o l''identita'' da se''');

-- Le policy dal catalogo (pg_policy), con le espressioni deparsate: nessuna
--   esenzione. current_setting e' di pg_catalog: il deparse non cambia col
--   search_path di chi legge.
SELECT is((SELECT string_agg(n.nspname || '.' || c.relname || '.' || p.polname, ', ' ORDER BY 1)
             FROM pg_catalog.pg_policy p
             JOIN pg_catalog.pg_class c ON c.oid = p.polrelid
             JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname NOT LIKE 'pg\_temp\_%'
              AND coalesce(pg_catalog.pg_get_expr(p.polqual, p.polrelid), '') || ' '
                  || coalesce(pg_catalog.pg_get_expr(p.polwithcheck, p.polrelid), '')
                  ~ 'current_setting\(\s*''app\.(ruolo_applicativo|current_identita_id)'''),
    NULL,
    '38) ⭐ nessuna policy RLS legge la veste o l''identita'' da se'': passa dalle due sedi');

SELECT * FROM finish();
ROLLBACK;
