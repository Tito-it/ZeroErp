-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file prova le sessioni di due operatori, di un
--   super admin e di nessuno: il contesto lo imposta a mano, una sessione alla volta.
-- pgTAP test FUNZIONALE RLS — i rifiuti che nascono dai dati di un'altra azienda
--   Regola: guide/architettura-permessi-e-autorizzazioni.md §6.5.
--   Brief: brief-db-be-fe-messaggi-cross-azienda §3.2.
--   ChangeSet: 20261226-66, -67, -70, -74.
--
-- ⭐ LA REGOLA. Il soggetto e l'istanza sono comuni; il documento, il ruolo cliente e il
--   conto sono di un'azienda. Un gesto che renderebbe sbagliato un dato di un'azienda che
--   chi agisce non vede si ferma, e chi agisce legge un motivo generico: ne' quanti dati,
--   ne' di che tipo, ne' di chi. Chi li vede, il SUPER_ADMIN e un processo leggono tutto.
--
-- ⛔ GIRA COME APPLICAZIONE: da proprietario i documenti si vedono tutti, e i casi 2, 3 e
--   6 sono rossi per costruzione.
--
-- Dove stanno gli altri casi della stessa regola:
--   identificativo fiscale  anagrafiche/test-soggetti-finestra-id-fiscale-v1 (8-10, 15-bis)
--   reseller acceso altrove anagrafiche/test-reseller-per-azienda-v1 (14)
--   PDP con un cliente      anagrafiche/test-catena-istanze-v1 (18-bis)
--   PSP coi canali          pagamenti/test-enti-incasso-verbi-e-ritiro-v1 (28-bis)
--   distinta e conversioni  catalogo/test-chiudi-legame-con-prezzi-v1 (15-17),
--                           vendite/test-listino-uom-periodo-v1 (16-17)
--   titoli IVA, indirizzi   rls/test-rls-cambio-natura-altra-azienda-v1
--
-- La fixture: B ha un preventivo in bozza col suo cliente; A e' un'altra azienda. La natura
--   NOPIVA e' una copia della societa' senza partita IVA.
--
-- Elenco test (plan 15):
--   IL CAMBIO DI NATURA E IL DOCUMENTO
--    1) la ricerca sopra la row security trova il preventivo anche da A
--    2) ... quella sotto la row security no
--    3) ⛔ A: il motivo e' generico, uno solo, e non dice «preventivo»
--    4) B: E_CAMBIO_NATURA_CON_DOCUMENTI, col preventivo
--    5) il SUPER_ADMIN che ha scelto A come azienda di lavoro: idem
--    6) nessuno in sessione (un processo): idem
--   IL CAMBIO DI NATURA E IL RUOLO CLIENTE
--    7) ⛔ A: il ruolo cliente di B non si nomina
--    8) B: E_CAMBIO_NATURA_RUOLI_NON_AMMESSI
--   LO SPEGNIMENTO DEL SOGGETTO
--    9) ⛔ A: generico
--   10) B: E_SOGGETTO_RUOLI_ACCESI
--   11) il SUPER_ADMIN che ha scelto A: E_SOGGETTO_RUOLI_ACCESI
--   L'ISTANZA
--   12) ⛔ A aggancia un suo conto all'istanza fittizia di B: generico
--   13) ⛔ ... e all'istanza vera di B: generico
--   14) la frase che A legge non porta il codice del conto di B
--   IL CASO MISTO
--   15) ⛔ un ruolo che A vede e il cliente di B: A legge uno, e non «cliente»
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(15);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _a AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
CREATE TEMP TABLE _b AS
SELECT * FROM dbops.fn_pgtap_crea_preventivo('rifiuti altra azienda');
CREATE TEMP TABLE _s AS
SELECT s.id, s.cliente_pa, s.split_payment, ba.codice AS ba_codice, ba.categoria_cliente_id,
       (SELECT min(u.id) FROM config.utilities u WHERE u.id <> b.utility_id) AS utility_2
  FROM _b b
  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = b.cliente_soggetto_ruolo_id
  JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
  JOIN anagrafiche.billing_account ba ON ba.id = b.billing_account_id;

CREATE FUNCTION pg_temp.entra(p_chi text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.current_emittente_id', '', true);
    IF p_chi = 'SA su A' THEN
        PERFORM dbops.fn_pgtap_entra_come_super_admin('rifiuti altra azienda');
        PERFORM set_config('app.current_emittente_id',
                           (SELECT emittente_fiscale_id::text FROM _a), true);
    ELSIF p_chi = 'nessuno' THEN
        PERFORM set_config('app.ruolo_applicativo', '', true),
                set_config('app.current_identita_id', '', true),
                set_config('app.current_user_id', '', true);
    ELSE
        PERFORM script.fn_pgtap_set_contesto_operatore(
            CASE p_chi WHEN 'A' THEN (SELECT auth_user_id FROM _a) ELSE (SELECT auth_user_id FROM _b) END);
    END IF;
END $$;

CREATE TEMP TABLE _n AS
SELECT max(id) + 100011 AS id FROM config.tipi_soggetto_dettaglio;
INSERT INTO config.tipi_soggetto_dettaglio
       (id, tipo_soggetto_id, stato_iso2, codice_interno, descrizione,
        formato_cf, formato_piva, stato_id, dati_societari_policy,
        piva_obbligatoria, cf_obbligatorio, sesso_policy,
        cliente_pa_ammesso, split_payment_ammesso)
SELECT n.id, sc.tipo_soggetto_id, sc.stato_iso2, 'PGTNOPIVA', 'Natura pgTAP senza partita IVA',
       sc.formato_cf, 'NON_APPLICABILE', sc.stato_id, 'NONE',
       false, sc.cf_obbligatorio, sc.sesso_policy,
       sc.cliente_pa_ammesso, sc.split_payment_ammesso
  FROM _n n, config.tipi_soggetto_dettaglio sc
 WHERE sc.codice_interno = 'SC';

CREATE FUNCTION pg_temp.motivi() RETURNS jsonb LANGUAGE sql AS $$
    SELECT anagrafiche.fn_check_cambio_natura_soggetto(
               s.id, (SELECT id FROM _n), NULL, s.cliente_pa, s.split_payment)
      FROM _s s
$$;
CREATE FUNCTION pg_temp.quanti(p_codice text) RETURNS integer LANGUAGE sql AS $$
    SELECT count(*)::integer FROM jsonb_array_elements(pg_temp.motivi()) m WHERE m ->> 'codice' = p_codice
$$;
-- Il documento nel motivo dei documenti: il tipo, o niente.
CREATE FUNCTION pg_temp.documento() RETURNS text LANGUAGE sql AS $$
    SELECT string_agg(m #>> '{dettaglio,sorgente}', ' ')
      FROM jsonb_array_elements(pg_temp.motivi()) m WHERE m ->> 'codice' = 'E_CAMBIO_NATURA_CON_DOCUMENTI'
$$;

-- ============================================================
-- 1-6 Il cambio di natura e il documento
-- ============================================================
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(anagrafiche.fn_soggetto_primo_documento((SELECT id FROM _s))::text, 'PREVENTIVO',
          '1. sopra la row security il preventivo di B si trova anche da A');
SELECT is(anagrafiche.fn_soggetto_primo_documento_visibile((SELECT id FROM _s))::text, NULL,
          '2. sotto la row security no');
SELECT is(
    pg_temp.quanti('E_MODIFICA_RISERVATA_AMMINISTRATORE') || ' ' || pg_temp.quanti('E_CAMBIO_NATURA_CON_DOCUMENTI')
        || ' ' || (pg_temp.motivi()::text ~* 'preventiv')::text,
    '1 0 false',
    '3. A legge un motivo generico solo, che non parla del preventivo');

DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
SELECT is(pg_temp.documento(), 'PREVENTIVO', '4. B legge il motivo completo');
DO $$ BEGIN PERFORM pg_temp.entra('SA su A'); END $$;
SELECT is(pg_temp.documento(), 'PREVENTIVO', '5. il SUPER_ADMIN con A come azienda di lavoro anche');
DO $$ BEGIN PERFORM pg_temp.entra('nessuno'); END $$;
SELECT is(pg_temp.documento(), 'PREVENTIVO', '6. un processo anche');

-- ============================================================
-- 7-8 Il cambio di natura e il ruolo cliente
-- ============================================================
-- Il cliente ammette solo una macro-tipologia che non e' quella della societa'.
UPDATE config.tipi_ruoli_nature_ammesse m
   SET attivo = false
  FROM config.tipi_ruoli r, config.tipi_soggetto_dettaglio sc
 WHERE r.id = m.tipo_ruolo_id AND r.codice_interno = 'CL'
   AND sc.codice_interno = 'SC' AND m.tipo_soggetto_id = sc.tipo_soggetto_id;
INSERT INTO config.tipi_ruoli_nature_ammesse (tipo_ruolo_id, tipo_soggetto_id, attivo)
SELECT r.id, sc.tipo_soggetto_id, false
  FROM config.tipi_ruoli r, config.tipi_soggetto_dettaglio sc
 WHERE r.codice_interno = 'CL' AND sc.codice_interno = 'SC'
   AND NOT EXISTS (SELECT 1 FROM config.tipi_ruoli_nature_ammesse m WHERE m.tipo_ruolo_id = r.id);

DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(
    pg_temp.quanti('E_MODIFICA_RISERVATA_AMMINISTRATORE') || ' ' || pg_temp.quanti('E_CAMBIO_NATURA_RUOLI_NON_AMMESSI')
        || ' ' || (pg_temp.motivi()::text ~* 'client')::text,
    '1 0 false',
    '7. A non legge che il soggetto e'' cliente di qualcuno');
DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
SELECT is(pg_temp.quanti('E_CAMBIO_NATURA_RUOLI_NON_AMMESSI'), 1, '8. B legge il motivo completo');

-- ============================================================
-- 9-11 Lo spegnimento del soggetto
-- ============================================================
CREATE FUNCTION pg_temp.spegne() RETURNS text LANGUAGE sql AS $$
    SELECT dbops.fn_pgtap_codice_errore(format(
        'UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %L', (SELECT id FROM _s)))
$$;
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(pg_temp.spegne(), 'E_MODIFICA_RISERVATA_AMMINISTRATORE', '9. A: il motivo generico');
DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
SELECT is(pg_temp.spegne(), 'E_SOGGETTO_RUOLI_ACCESI', '10. B: i ruoli accesi');
DO $$ BEGIN PERFORM pg_temp.entra('SA su A'); END $$;
SELECT is(pg_temp.spegne(), 'E_SOGGETTO_RUOLI_ACCESI', '11. il SUPER_ADMIN con A come azienda di lavoro: i ruoli accesi');

-- ============================================================
-- 12-14 L'istanza
-- ============================================================
CREATE FUNCTION pg_temp.aggancia_sql() RETURNS text LANGUAGE sql AS $$
    SELECT format('INSERT INTO anagrafiche.billing_account
                       (istanza_utility_id, soggetto_ruolo_id, utility_id, categoria_cliente_id)
                   VALUES (%s, %s, %s, %s)',
                  b.istanza_utility_id, b.cliente_soggetto_ruolo_id, s.utility_2, s.categoria_cliente_id)
      FROM _b b, _s s
$$;
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.aggancia_sql()), 'E_MODIFICA_RISERVATA_AMMINISTRATORE',
          '12. A aggancia un conto all''istanza fittizia di B: il motivo generico');

DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
UPDATE anagrafiche.istanze_utilities
   SET fittizia = false,
       indirizzo_dettaglio_id = dbops.fn_pgtap_crea_indirizzo_dettaglio('rifiuti altra azienda')
 WHERE id = (SELECT istanza_utility_id FROM _b);
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(dbops.fn_pgtap_codice_errore(pg_temp.aggancia_sql()), 'E_MODIFICA_RISERVATA_AMMINISTRATORE',
          '13. ... e all''istanza vera di B: il motivo generico');

CREATE FUNCTION pg_temp.frase(p_sql text) RETURNS text LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RETURN 'PASSA';
EXCEPTION WHEN OTHERS THEN
    RETURN SQLERRM;
END $$;
SELECT ok(
    pg_temp.frase(pg_temp.aggancia_sql()) NOT IN ('PASSA', '')
    AND strpos(pg_temp.frase(pg_temp.aggancia_sql()), (SELECT ba_codice FROM _s)) = 0,
    '14. la frase che A legge non porta il codice del conto di B');

-- ============================================================
-- 15 Il caso misto: un ruolo che A vede, e uno che non vede
-- ============================================================
DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id)
SELECT s.id, r.id FROM _s s, config.tipi_ruoli r WHERE r.codice_interno = 'VE';
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(
    pg_temp.frase(format('UPDATE anagrafiche.soggetti SET attivo = false WHERE id = %L', (SELECT id FROM _s))),
    (SELECT format(m.messaggio, '1', r.descrizione)
       FROM config.messaggi_errore m, config.tipi_ruoli r
      WHERE m.codice = 'E_SOGGETTO_RUOLI_ACCESI' AND m.lingua = 'it' AND r.codice_interno = 'VE'),
    '15. A legge un ruolo solo, il venditore: il cliente di B non si conta e non si nomina');

SELECT * FROM finish();
ROLLBACK;
