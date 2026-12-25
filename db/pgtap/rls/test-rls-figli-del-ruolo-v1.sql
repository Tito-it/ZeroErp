-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file prova le sessioni di due operatori, di un
--   cliente e di nessuno: il contesto lo imposta a mano, una sessione alla volta.
-- pgTAP test FUNZIONALE RLS — contatti, indirizzi e conti seguono il ruolo cliente
--   anagrafiche.contatti, anagrafiche.indirizzi, anagrafiche.soggetti_ruoli_conti_bancari
--   Brief: brief-be-fe-db-verifica-sicurezza-2026-12 §6.13 (S-5; D-VS-3, D-VS-11, D-VS-12).
--   ChangeSet: 20261226-01 … -19.
--
-- ⭐ LA REGOLA. I figli del ruolo CLIENTE li vede e li scrive chi vede un suo billing
--   account; quelli degli altri ruoli, e i contatti del solo soggetto, li vede ogni
--   azienda. La veste CLIENTE vede quelli del suo ruolo, e non li scrive.
--
-- ⛔ IL DANNO CHE SI PRESIDIA. Un ruolo nascosto non e' un ruolo vuoto: chi cerca un
--   indirizzo, un contatto o un conto ripiegherebbe su quello del soggetto senza un
--   errore. I test 13-15 lo provano su un soggetto che il dato di ripiego ce l'ha.
--
-- ⛔ GIRA COME APPLICAZIONE: da proprietario la RLS non scatta, e i test 2-3, 5-9,
--   11 e 13-16 sono rossi per costruzione. I casi 18, 19, 22 e 23 da proprietario
--   sono verdi anche senza la correzione che presidiano.
--
-- La fixture: due aziende, A e B, ognuna col suo operatore.
--   comune = cliente con un conto su A e uno su B; solo_b = cliente con un conto su B;
--   gestore = un ruolo che non e' cliente, sul soggetto di solo_b.
--
-- Elenco test (plan 23):
--   STRUTTURA
--    1) la RLS e' accesa sulle tre tabelle, tre policy ciascuna
--   LETTURA
--    2) l'operatore di A: vede i figli del cliente comune e del gestore, non di solo_b
--    3) ⛔ e le viste non lo aggirano
--    4) il contatto del solo soggetto si vede da A
--    5) l'operatore di B li vede tutti
--    6) nessuno in sessione: solo i figli del gestore
--    7) la veste CLIENTE vede i figli del suo ruolo, non dell'altro cliente
--   SCRITTURA
--    8) ⛔ A non inserisce un contatto sul ruolo solo_b
--    9) ⛔ A non modifica ne' cancella gli indirizzi di solo_b: zero righe
--   10) senza ruolo parla il NOT NULL (23502), non la policy
--   11) ⛔ la veste CLIENTE non scrive nemmeno sul suo ruolo
--   LA REGOLA IN DUE SEDI
--   12) script.fn_ruolo_in_perimetro risponde come le policy, sessione per sessione
--   I RISOLUTORI
--   13) ⛔ l'indirizzo del ruolo nascosto e' un errore, non quello del soggetto
--   14) ⛔ il contatto, uguale
--   15) ⛔ il conto, uguale
--   IL DESTINATARIO DELLA BOLLA
--   16) ⛔ senza cliente, A non spedisce al ruolo cliente di B (E_PADRE_INESISTENTE)
--   17) ... ma al gestore si'
--   I GUARD CHE CONTANO TUTTO
--   18) il cambio di natura conta gli indirizzi del ruolo nascosto
--   19) il soggetto il cui ultimo contatto e' del ruolo nascosto non risulta senza contatti
--   LA STORIA (D-VS-12)
--   20) le due madri sono RISERVATO, e la loro versione nasce senza azienda
--   21) ⛔ la versione non la vede l'operatore, nemmeno quello dell'azienda; il super admin si'
--   ALTRI DUE CHE CONFONDEREBBERO «NON C'E'» CON «NON LO VEDO»
--   22) A cambia la natura del soggetto: il ruolo nascosto ha i suoi indirizzi, e passa
--   23) ⛔ l'indirizzo del cliente di B su un documento di A e' di un ALTRO_CLIENTE
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(23);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE OR REPLACE FUNCTION pg_temp.entra(p_lato text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(
        (SELECT m.auth_user_id FROM _mondi m WHERE m.lato = p_lato));
END $$;

CREATE OR REPLACE FUNCTION pg_temp.esci() RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', '', true),
            set_config('app.current_identita_id', '', true),
            set_config('app.current_user_id', '', true),
            set_config('app.current_emittente_id', '', true);
END $$;

CREATE TEMP TABLE _ruoli (chi text, soggetto_ruolo_id bigint, soggetto_id uuid);

DO $mondo$
DECLARE
    v_c  record;
    v_ge bigint;
BEGIN
    PERFORM pg_temp.entra('A');
    SELECT * INTO v_c FROM dbops.fn_pgtap_crea_cliente_ba('Figli comune', NULL,
        (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'));
    INSERT INTO _ruoli VALUES ('comune', v_c.soggetto_ruolo_id, v_c.soggetto_id);

    PERFORM pg_temp.entra('B');
    PERFORM dbops.fn_pgtap_crea_cliente_ba('Figli comune', NULL,
        (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'),
        (SELECT soggetto_ruolo_id FROM _ruoli WHERE chi = 'comune'));
    SELECT * INTO v_c FROM dbops.fn_pgtap_crea_cliente_ba('Figli solo B', NULL,
        (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'));
    INSERT INTO _ruoli VALUES ('solo_b', v_c.soggetto_ruolo_id, v_c.soggetto_id);
    v_ge := dbops.fn_pgtap_crea_soggetto_ruolo(v_c.soggetto_id, 'GE');
    INSERT INTO _ruoli VALUES ('gestore', v_ge, v_c.soggetto_id);
END
$mondo$;

-- I figli, dall'operatore di B, che vede tutto. Gli indirizzi obbligatori dei tre ruoli
-- li hanno gia' scritti i builder.
CREATE TEMP TABLE _tipi AS
SELECT (SELECT t.id FROM config.tipi_contatti t ORDER BY t.id LIMIT 1) AS contatto;
CREATE TEMP TABLE _banca AS SELECT * FROM dbops.fn_pgtap_crea_filiale_bancaria('Figli del ruolo');
INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id)
SELECT dbops.fn_pgtap_iban(b.bank_branch_id, 'FIGLIRUOLO' || n), b.bank_branch_id
  FROM _banca b, generate_series(1, 3) n;
CREATE TEMP TABLE _conti AS
SELECT row_number() OVER (ORDER BY c.id) AS n, c.id
  FROM anagrafiche.conti_bancari c JOIN _banca b ON b.bank_branch_id = c.bank_branch_id;

INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo, email)
SELECT t.contatto, r.soggetto_id, r.soggetto_ruolo_id, 'Contatto ' || r.chi, r.chi || '@esempio.test'
  FROM _ruoli r, _tipi t;
-- Per il cambio di natura (18): un indirizzo di fornitura sul ruolo cliente di B, copia
-- del suo. Qualche natura quel tipo non lo ammette.
INSERT INTO anagrafiche.indirizzi (soggetto_ruolo_id, tipo_indirizzo_id, indirizzo_libero,
                                   stato_id, comune_id, codice_postale_id, locality)
SELECT DISTINCT ON (i.soggetto_ruolo_id) i.soggetto_ruolo_id,
       (SELECT t.id FROM config.tipi_indirizzi t WHERE t.codice_interno = 'FORNITURA'),
       i.indirizzo_libero, i.stato_id, i.comune_id, i.codice_postale_id, i.locality
  FROM anagrafiche.indirizzi i JOIN _ruoli r USING (soggetto_ruolo_id)
 WHERE r.chi = 'solo_b'
 ORDER BY i.soggetto_ruolo_id, i.id;
-- Il gestore non ha la riga di specializzazione: il legame col conto e' dei soli clienti.
INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari (soggetto_ruolo_id, conto_bancario_id, uso, predefinito)
SELECT r.soggetto_ruolo_id, c.id, 'PAGAMENTO', true
  FROM _ruoli r JOIN _conti c ON (r.chi, c.n) IN (('comune', 1), ('solo_b', 2));
-- Il dato di ripiego, sul soggetto di solo_b.
INSERT INTO anagrafiche.soggetti_conti_bancari (soggetto_id, conto_bancario_id, uso, predefinito)
SELECT r.soggetto_id, c.id, 'PAGAMENTO', true
  FROM _ruoli r JOIN _conti c ON c.n = 3 WHERE r.chi = 'solo_b';

-- Che cosa vede la sessione, per ruolo: c(ontatti) i(ndirizzi) l(egami).
CREATE OR REPLACE FUNCTION pg_temp.visti() RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(r.chi || '='
             || CASE WHEN EXISTS (SELECT 1 FROM anagrafiche.contatti x WHERE x.soggetto_ruolo_id = r.soggetto_ruolo_id) THEN 'c' ELSE '-' END
             || CASE WHEN EXISTS (SELECT 1 FROM anagrafiche.indirizzi x WHERE x.soggetto_ruolo_id = r.soggetto_ruolo_id) THEN 'i' ELSE '-' END
             || CASE WHEN r.chi = 'gestore' THEN ''
                     WHEN EXISTS (SELECT 1 FROM anagrafiche.soggetti_ruoli_conti_bancari x WHERE x.soggetto_ruolo_id = r.soggetto_ruolo_id) THEN 'l' ELSE '-' END,
             ' ' ORDER BY r.chi)
      FROM _ruoli r
$$;

-- La stessa domanda alla funzione, nella stessa sessione.
CREATE OR REPLACE FUNCTION pg_temp.in_perimetro() RETURNS text
LANGUAGE sql AS $$
    SELECT string_agg(r.chi || '=' || CASE WHEN script.fn_ruolo_in_perimetro(r.soggetto_ruolo_id) THEN 'si' ELSE 'no' END,
                      ' ' ORDER BY r.chi)
      FROM _ruoli r
$$;

-- La credenziale del cliente comune, con la veste su A.
CREATE TEMP TABLE _cred (auth_user_id int, identita_id bigint);
DO $cred$
DECLARE
    v_au int;
BEGIN
    INSERT INTO django.auth_user (username, password, is_active, is_staff, is_superuser,
                                  first_name, last_name, email, date_joined)
    VALUES ('_pgtap_figli_ruolo_' || substring(md5(clock_timestamp()::text) from 1 for 8),
            '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_au;
    INSERT INTO _cred VALUES (v_au, dbops.fn_pgtap_crea_veste(
        v_au, (SELECT soggetto_ruolo_id FROM _ruoli WHERE chi = 'comune'), 'CLIENTE',
        (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'), true));
END
$cred$;
CREATE OR REPLACE FUNCTION pg_temp.entra_cliente() RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', 'CLIENTE', true),
            set_config('app.current_identita_id', (SELECT c.identita_id FROM _cred c)::text, true),
            set_config('app.current_user_id', (SELECT c.auth_user_id FROM _cred c)::text, true),
            set_config('app.current_emittente_id', '', true);
END $$;

-- ============================================================
-- 1 La struttura
-- ============================================================
SELECT is(
    (SELECT string_agg(c.relname || ':' || c.relrowsecurity::text || ':'
                       || (SELECT count(*) FROM pg_policy p WHERE p.polrelid = c.oid), ' ' ORDER BY c.relname)
       FROM pg_class c
      WHERE c.oid IN ('anagrafiche.contatti'::regclass, 'anagrafiche.indirizzi'::regclass,
                      'anagrafiche.soggetti_ruoli_conti_bancari'::regclass)),
    'contatti:true:3 indirizzi:true:3 soggetti_ruoli_conti_bancari:true:3',
    '1. la RLS e'' accesa sulle tre tabelle, tre policy ciascuna');

-- ============================================================
-- 2-7 La lettura
-- ============================================================
CREATE TEMP TABLE _esiti (sessione text, visti text, perimetro text);

DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
INSERT INTO _esiti SELECT 'A', pg_temp.visti(), pg_temp.in_perimetro();
SELECT is((SELECT visti FROM _esiti WHERE sessione = 'A'), 'comune=cil gestore=ci solo_b=---',
          '2. l''operatore di A vede i figli del cliente comune e del gestore, non quelli del cliente di B');

SELECT is(
    (SELECT (SELECT count(*) FROM anagrafiche.vw_indirizzi_resolved_ruolo v WHERE v.soggetto_ruolo_id = r.soggetto_ruolo_id)
         || '/' || (SELECT count(*) FROM anagrafiche.vw_indirizzi_resolved_all v WHERE v.soggetto_ruolo_id = r.soggetto_ruolo_id)
         || '/' || (SELECT count(*) FROM anagrafiche.vw_conti_bancari_per_ruolo v
                     WHERE v.soggetto_ruolo_id = r.soggetto_ruolo_id AND v.fonte = 'RUOLO')
       FROM _ruoli r WHERE r.chi = 'solo_b'),
    '0/0/0',
    '3. le viste non aggirano la policy');

SELECT is(
    (SELECT count(*)::int FROM anagrafiche.contatti c JOIN _ruoli r ON r.soggetto_id = c.soggetto_id
      WHERE r.chi = 'solo_b' AND c.soggetto_ruolo_id IS NULL),
    1,
    '4. il contatto del solo soggetto si vede da ogni azienda');

DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
INSERT INTO _esiti SELECT 'B', pg_temp.visti(), pg_temp.in_perimetro();
SELECT is((SELECT visti FROM _esiti WHERE sessione = 'B'), 'comune=cil gestore=ci solo_b=cil',
          '5. l''operatore di B li vede tutti');

DO $$ BEGIN PERFORM pg_temp.esci(); END $$;
INSERT INTO _esiti SELECT 'nessuno', pg_temp.visti(), pg_temp.in_perimetro();
SELECT is((SELECT visti FROM _esiti WHERE sessione = 'nessuno'), 'comune=--- gestore=ci solo_b=---',
          '6. nessuno in sessione: i clienti sono chiusi');

DO $$ BEGIN PERFORM pg_temp.entra_cliente(); END $$;
INSERT INTO _esiti SELECT 'cliente', pg_temp.visti(), pg_temp.in_perimetro();
SELECT is((SELECT visti FROM _esiti WHERE sessione = 'cliente'), 'comune=cil gestore=ci solo_b=---',
          '7. la veste CLIENTE vede i figli del suo ruolo, non quelli di un altro cliente');

-- ============================================================
-- 8-11 La scrittura
-- ============================================================
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT throws_ok(
    $$INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo)
      SELECT (SELECT t.id FROM config.tipi_contatti t ORDER BY t.id OFFSET 1 LIMIT 1),
             r.soggetto_id, r.soggetto_ruolo_id, 'Intruso' FROM _ruoli r WHERE r.chi = 'solo_b'$$,
    '42501', NULL,
    '8. A non inserisce un contatto sul ruolo cliente di B');

CREATE TEMP TABLE _toccate (n int);
WITH u AS (UPDATE anagrafiche.indirizzi i SET indirizzo_libero = 'Via intrusa' FROM _ruoli r
            WHERE r.chi = 'solo_b' AND i.soggetto_ruolo_id = r.soggetto_ruolo_id RETURNING 1),
     d AS (DELETE FROM anagrafiche.soggetti_ruoli_conti_bancari l USING _ruoli r
            WHERE r.chi = 'solo_b' AND l.soggetto_ruolo_id = r.soggetto_ruolo_id RETURNING 1)
INSERT INTO _toccate SELECT (SELECT count(*) FROM u) + (SELECT count(*) FROM d);
SELECT is((SELECT n FROM _toccate), 0, '9. A non modifica gli indirizzi ne'' cancella i conti del cliente di B');

SELECT throws_ok(
    $$INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari (conto_bancario_id, uso)
      SELECT c.id, 'PAGAMENTO' FROM _conti c WHERE c.n = 3$$,
    '23502', NULL,
    '10. senza ruolo parla il NOT NULL, non la policy');

DO $$ BEGIN PERFORM pg_temp.entra_cliente(); END $$;
SELECT throws_ok(
    $$INSERT INTO anagrafiche.contatti (tipo_contatto_id, soggetto_id, soggetto_ruolo_id, nominativo)
      SELECT (SELECT t.id FROM config.tipi_contatti t ORDER BY t.id OFFSET 1 LIMIT 1),
             r.soggetto_id, r.soggetto_ruolo_id, 'Dal portale' FROM _ruoli r WHERE r.chi = 'comune'$$,
    '42501', NULL,
    '11. la veste CLIENTE legge i figli del suo ruolo e non li scrive');

-- ============================================================
-- 12 La regola in due sedi
-- ============================================================
SELECT is(
    (SELECT string_agg(sessione || ': ' || perimetro, '; ' ORDER BY sessione) FROM _esiti),
    'A: comune=si gestore=si solo_b=no; B: comune=si gestore=si solo_b=si; '
    || 'cliente: comune=si gestore=si solo_b=no; nessuno: comune=no gestore=si solo_b=no',
    '12. script.fn_ruolo_in_perimetro risponde come le policy, in ogni sessione');

-- ============================================================
-- 13-15 I risolutori: un errore, non il ripiego
-- ============================================================
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT throws_like(
    $$SELECT * FROM script.fn_trova_indirizzo((SELECT soggetto_ruolo_id FROM _ruoli WHERE chi = 'solo_b'), NULL,
        ARRAY(SELECT DISTINCT t.codice_interno FROM anagrafiche.indirizzi_soggetti s
                JOIN config.tipi_indirizzi t ON t.id = s.tipo_indirizzo_id
                JOIN _ruoli r ON r.soggetto_id = s.soggetto_id AND r.chi = 'solo_b')::varchar[])$$,
    '%del soggetto non esiste%',
    '13. l''indirizzo di un ruolo nascosto e'' un errore, non quello del soggetto');
SELECT throws_like(
    $$SELECT * FROM script.fn_get_contatti((SELECT soggetto_id FROM _ruoli WHERE chi = 'solo_b'),
                                           (SELECT soggetto_ruolo_id FROM _ruoli WHERE chi = 'solo_b'))$$,
    '%del soggetto non esiste%',
    '14. il contatto di un ruolo nascosto e'' un errore, non quello del soggetto');
SELECT throws_like(
    $$SELECT script.fn_get_conto_bancario_predefinito((SELECT soggetto_ruolo_id FROM _ruoli WHERE chi = 'solo_b'), 'PAGAMENTO')$$,
    '%del soggetto non esiste%',
    '15. il conto di un ruolo nascosto e'' un errore, non quello del soggetto');

-- ============================================================
-- 16-17 Il destinatario della bolla senza cliente
-- ============================================================
SELECT throws_like(
    $$SELECT dbops.fn_pgtap_crea_ddt(NULL, (SELECT soggetto_ruolo_id FROM _ruoli WHERE chi = 'solo_b'), 'CONTO_LAVORO')$$,
    '%a cui si collega non esiste%',
    '16. senza cliente, la bolla di A non va al ruolo cliente di B');
SELECT lives_ok(
    $$SELECT dbops.fn_pgtap_crea_ddt(NULL, (SELECT soggetto_ruolo_id FROM _ruoli WHERE chi = 'gestore'), 'CONTO_LAVORO')$$,
    '17. ... ma a un ruolo che non e'' cliente si''');

-- ============================================================
-- 18-19 I guard che contano i figli di ogni azienda
-- ============================================================
SELECT is(
    -- Quelli del gestore A li vede: la differenza e' l'indirizzo che non vede.
    (SELECT c.quanti - (SELECT count(*) FROM anagrafiche.indirizzi i JOIN _ruoli g USING (soggetto_ruolo_id)
                         WHERE g.soggetto_id = r.soggetto_id
                           AND NOT anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(
                                   n.id, i.tipo_indirizzo_id, script.fn_data_operativa()))
       FROM _ruoli r,
            LATERAL (SELECT n.id FROM config.tipi_soggetto_dettaglio n
                      WHERE NOT anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(
                                n.id, (SELECT t.id FROM config.tipi_indirizzi t WHERE t.codice_interno = 'FORNITURA'),
                                script.fn_data_operativa())
                      ORDER BY n.id LIMIT 1) n,
            LATERAL anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta(r.soggetto_id, n.id) c
      WHERE r.chi = 'solo_b'),
    1::bigint,
    '18. da A il cambio di natura conta anche l''indirizzo del ruolo cliente di B');

-- Si tolgono, da A, i contatti del soggetto e del gestore: resta quello del ruolo di B.
SELECT lives_ok(
    $$DELETE FROM anagrafiche.contatti c USING _ruoli r
       WHERE r.chi = 'solo_b' AND c.soggetto_id = r.soggetto_id$$,
    '19. il soggetto col solo contatto del ruolo nascosto non risulta senza contatti');

-- ============================================================
-- 20-21 La storia
-- ============================================================
SELECT is(
    (SELECT string_agg(p.nome_tabella || ':' || p.modo || ':'
                       || coalesce(dbops.fn_storico_risolvi_scope(p.schema_tabella, p.nome_tabella,
                              '{"id": 1, "soggetto_ruolo_id": 1}'::jsonb)::text, 'NULL'), ' ' ORDER BY p.nome_tabella)
       FROM dbops.storico_scope_policy p
      WHERE p.schema_tabella = 'anagrafiche' AND p.nome_tabella IN ('indirizzi', 'soggetti_ruoli_conti_bancari')),
    'indirizzi:RISERVATO:NULL soggetti_ruoli_conti_bancari:RISERVATO:NULL',
    '20. le due madri sono RISERVATO: nessuna azienda si congela');

DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
UPDATE anagrafiche.soggetti_ruoli_conti_bancari l SET verificato = true
  FROM _ruoli r WHERE r.chi = 'solo_b' AND l.soggetto_ruolo_id = r.soggetto_ruolo_id;
CREATE TEMP TABLE _storia AS
SELECT l.id, (SELECT count(*) FROM storico.soggetti_ruoli_conti_bancari s
               WHERE s.soggetti_ruoli_conti_bancari_id = l.id) AS da_operatore
  FROM anagrafiche.soggetti_ruoli_conti_bancari l JOIN _ruoli r USING (soggetto_ruolo_id)
 WHERE r.chi = 'solo_b';
DO $$ BEGIN PERFORM dbops.fn_pgtap_entra_come_super_admin('figli del ruolo'); END $$;
SELECT is(
    (SELECT t.da_operatore || '/' || (SELECT count(*) > 0 FROM storico.soggetti_ruoli_conti_bancari s
                                       WHERE s.soggetti_ruoli_conti_bancari_id = t.id)
       FROM _storia t),
    '0/true',
    '21. la versione non la vede l''operatore, nemmeno quello dell''azienda; il super admin si''');

-- ============================================================
-- 22-23 Il guard degli indirizzi obbligatori e quello dei documenti
-- ============================================================
CREATE TEMP TABLE _indirizzo_b AS
SELECT min(i.id) AS id FROM anagrafiche.indirizzi i JOIN _ruoli r USING (soggetto_ruolo_id) WHERE r.chi = 'solo_b';
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;

-- Da societa' di capitali a societa' di persone, con la forma giuridica che le spetta.
SELECT lives_ok(
    $$DO $natura$
      DECLARE
          v_sogg uuid := (SELECT soggetto_id FROM _ruoli WHERE chi = 'solo_b');
          v_sp   bigint := (SELECT t.id FROM config.tipi_soggetto_dettaglio t WHERE t.codice_interno = 'SP');
      BEGIN
          SET CONSTRAINTS ALL DEFERRED;
          UPDATE anagrafiche.soggetti s SET tipo_soggetto_dettaglio_id = v_sp WHERE s.id = v_sogg;
          -- I dati societari li scrive il verbo: l'applicazione non ha l'UPDATE.
          PERFORM anagrafiche.fn_scrivi_dati_societari(
                      p_soggetto_id        => v_sogg,
                      p_forma_giuridica_id => f.id,
                      p_id_prov_iscri_rea  => CASE WHEN f.rea_policy <> 'NONE' THEN d.id_prov_iscri_rea END,
                      p_iscrizione_rea     => CASE WHEN f.rea_policy <> 'NONE' THEN d.iscrizione_rea END,
                      p_capitale_sociale   => CASE WHEN f.capitale_sociale_policy <> 'NONE' THEN d.capitale_sociale END,
                      p_socio_unico        => d.socio_unico,
                      p_liquidazione       => d.liquidazione,
                      p_destinatario_fe    => d.destinatario_fe,
                      p_pec_fatturazione   => d.pec_fatturazione,
                      p_codice_sdi         => d.codice_sdi,
                      p_data_costituzione  => d.data_costituzione)
             FROM anagrafiche.dati_societari d,
                  (SELECT fg.* FROM config.forme_giuridiche_tipi_soggetto_dettaglio m
                     JOIN config.forme_giuridiche fg ON fg.id = m.forma_giuridica_id
                    WHERE m.tipo_soggetto_dettaglio_id = v_sp AND fg.attivo
                      AND fg.stato_id = (SELECT s.stato_id FROM anagrafiche.soggetti s WHERE s.id = v_sogg)
                    ORDER BY fg.id LIMIT 1) f
            WHERE d.soggetto_id = v_sogg;
          SET CONSTRAINTS ALL IMMEDIATE;
      END $natura$;$$,
    '22. da A il cambio di natura non dice che al ruolo cliente di B mancano gli indirizzi');

SELECT is(
    (SELECT script.fn_indirizzo_documento_fuori_cliente(i.id, r.soggetto_ruolo_id, r.soggetto_ruolo_id, NULL)
       FROM _indirizzo_b i, _ruoli r WHERE r.chi = 'comune'),
    'ALTRO_CLIENTE',
    '23. l''indirizzo del cliente di B non passa per quello del cliente di A');

SELECT * FROM finish();
ROLLBACK;
