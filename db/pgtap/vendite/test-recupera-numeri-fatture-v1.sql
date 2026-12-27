-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: il VERBO della procedura di recupero dei numeri di fattura —
--       vendite.fn_recupera_numeri_fatture, le sue porte e cio' che lascia
-- ChangeSet: 20_code/vendite/20261223-87 (la porta), -88 e -89 (i guard del
--            numero e del contatore), 20_code/anagrafiche/20261223-90 (la sola
--            aggiunta del plafond), 00_schema/documenti/20261223-91 (l'evento
--            SUPERATO), 20_code/vendite/20261223-92 … -95 (i due nuclei e i
--            verbi che li chiamano), -96 (il verbo), -97 (la testata vuota esce
--            dal lotto), 90_end/20261223-98 (i nuclei riservati); le cinque
--            righe della matrice, i due codici E_RECUPERO_* e i due codici
--            evento dei CSV; 20261227-10 … -12 (la dichiarazione, D-RF-6 di
--            brief-db-be-residui-fattura-numerata)
-- Brief: brief-db-fattura-numerata-non-inviata, §2.2 e §11 (R-1 … R-5)
--
-- Gira come l'applicazione (runner di default): le porte si provano da chi
--   non le deve aprire.
--
-- Il mondo si FABBRICA: un'azienda col suo operatore e un cliente; un'altra
--   azienda col suo operatore, per il perimetro. Tre lotti portati a
--   DEFINITIVA come li porta il giro (vendite.fn_lotto_proietta_stato_step e
--   vendite.fn_sync_lotto_fatture_stato), numerati a EMESSA dal motore, su
--   due registri (RB delle fatture della fixture, RA della fattura di commessa):
--     RB  LC  FC1 = 1   il lotto sotto la soglia
--         LB  FB1 = 2   con una riga, un movimento di plafond e un PDF
--             FB2 = 3   con un tentativo SDI ancora da inviare
--     RA  LA  FA1 = 1   la fattura di un'attivita' di commessa: riga,
--                       lucchetto, aggancio (dbops.fn_pgtap_fattura_attivita)
--
-- ⚠️ I test 8-10 dicono qualcosa solo come APPLICAZIONE: dal proprietario la
--   porta si apre, ed e' il disegno. scripts/prova_changeset.py gira da
--   proprietario e li da' rossi; la loro scrittura torna comunque indietro
--   (pg_temp.senza_effetto), cosi' il resto del file non ne dipende.
--
-- ⚠️ Non provati qui, e dichiarati: le due regole che i guard tengono anche a
--   porta aperta (una fattura numerata non si cancella; il contatore non
--   scende sotto il seme). La porta la apre solo il proprietario della
--   tabella, e questo file gira come applicazione: il verbo non fa mai
--   ne' l'una ne' l'altra scrittura.
--
-- Elenco test (plan 31):
--    1) fixture: tre numeri su un contatore e uno sull'altro, tre lotti DEFINITIVA
--    2) il verbo e' DEFINER ed eseguibile dall'app; i due nuclei e la porta no/si
--    3) ⛔ senza l'azione recupera_numeri_fatture: E_PERMESSO_NEGATO
--    4) ⛔ senza motivo: E_RECUPERO_MOTIVO_OBBLIGATORIO
--    5) ⛔ senza l'elenco atteso: E_VENDITE_CHIAMATA_NON_VALIDA
--    6) ⛔ R-2: l'elenco atteso non e' l'insieme: E_RECUPERO_INSIEME_CAMBIATO
--    7) ⛔ dall'altra azienda, col permesso: E_RECUPERO_CONTATORE_NON_TROVATO
--    8) ⛔ D-9: con la GUC accesa dall'app il numero non si toglie
--    9) ⛔ D-9: con la GUC accesa dall'app il contatore non scende
--   10) ⛔ D-9: con la GUC accesa dall'app il movimento di plafond non si cancella
--   11) ⭐ il recupero dal numero 2: un lotto, due fatture
--   12) le fatture: senza numero, in bozza, vuote, ancora nel loro lotto
--   13) il contatore scende a 1, con la data della fattura che resta
--   14) il lotto liberato e' in bozza e aperto; l'altro non e' toccato
--   15) la traccia: chi, perche', i numeri liberati
--   16) il PDF resta, e prende l'evento SUPERATO col numero che portava
--   17) il tentativo SDI da inviare e' cancellato
--   18) il movimento di plafond e' cancellato, e copiato nella traccia
--   19) il giornale del lotto: LOTTO_NUMERI_RECUPERATI col recupero
--   20) il verbo esce a porte chiuse
--   21) ⭐ R-1: il lotto riparte; la testata rimasta vuota esce dal lotto
--   22) R-1: l'atto nel giornale, e la testata resta una bozza
--   23) il numero liberato si rida'
--   24) ⭐ un lotto a meta' (EMESSA, numerato) e uno DEFINITIVA, insieme; la stampa
--       gia' superata dal primo recupero non prende un secondo evento
--   25) ⛔ D-RF-6: il PDF e' uscito e manca la dichiarazione:
--       E_RECUPERO_COPIA_NON_DICHIARATA, e niente e' cambiato
--   26) sull'altro registro, con la dichiarazione: la fattura di commessa torna in
--       bozza, vuota
--   27) la dichiarazione sta nella traccia solo dove era richiesta
--   28) ⭐ l'uscita di prima del recupero non conta piu'; quella di dopo si', e cosi'
--       quella di una stampa superata da una correzione, se dopo non c'e' stato un
--       recupero. ⚠️ Qui now() e' fermo: le uscite «di dopo» portano clock_timestamp()
--   29) l'attivita' della fattura svuotata torna libera
--   30) i tre codici d'errore a catalogo, e i due codici evento dichiarati
--   31) la matrice: cinque passaggi del solo verbo, senza pulsante
-- ------------------------------------------------------------
BEGIN;

-- ⚠️ Vincoli DIFFERITI: in un test che chiude in ROLLBACK non scatterebbero mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- L'ALTRA azienda, col suo operatore: serve al test 7. Prima del mondo: con un
-- contesto aperto il builder del mondo riusa l'azienda di chi agisce.
CREATE TEMP TABLE t_altro AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE TEMP TABLE t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('pgTAP recupero verbo');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT plan(31);

-- L'esito di un'istruzione: 'ok', il codice di dominio, oppure SQLSTATE e
-- messaggio per un errore che non e' di dominio.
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
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME,
                            v_stato = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice;
    END IF;
    RETURN v_stato || ': ' || v_msg;
END;
$f$;

-- Come esito(), nell'unita' di lavoro del verbo: i controlli differiti (la
-- coerenza fra lo stato del lotto e quello delle sue fatture) scattano alla
-- fine della chiamata, come al COMMIT, e non a meta'.
CREATE FUNCTION pg_temp.esito_del_verbo(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
    v_stato  text;
    v_msg    text;
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    EXECUTE p_sql;
    SET CONSTRAINTS ALL IMMEDIATE;
    RETURN 'ok';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME,
                            v_stato = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
    SET CONSTRAINTS ALL IMMEDIATE;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice;
    END IF;
    RETURN v_stato || ': ' || v_msg;
END;
$f$;

-- Come esito(), ma la scrittura riuscita torna indietro: il blocco esce con un
-- errore suo (PGT01) e risponde 'ok'. Serve ai test delle porte, che non devono
-- lasciare niente nemmeno quando la scrittura passa.
CREATE FUNCTION pg_temp.senza_effetto(p_sql text) RETURNS text
LANGUAGE plpgsql AS $f$
DECLARE
    v_codice text;
    v_stato  text;
    v_msg    text;
BEGIN
    EXECUTE p_sql;
    RAISE EXCEPTION 'pgTAP: scrittura riuscita, annullata' USING ERRCODE = 'PGT01';
EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS v_codice = CONSTRAINT_NAME,
                            v_stato = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
    IF v_stato = 'PGT01' THEN
        RETURN 'ok';
    END IF;
    IF v_stato = 'P0001' AND v_codice <> '' THEN
        RETURN v_codice;
    END IF;
    RETURN v_stato || ': ' || v_msg;
END;
$f$;

-- ============================================================
-- La fixture
-- ============================================================
-- LA: la commessa con un'attivita', il lotto del suo cliente, la fattura in
-- bozza nel lotto con riga, lucchetto e aggancio.
CREATE TEMP TABLE t_comm AS
SELECT c.*
  FROM dbops.fn_pgtap_crea_commessa('recupero verbo', 'PRONTA_FATTURAZIONE',
                                    (SELECT billing_account_id FROM t_mondo),
                                    p_con_sorgente_root => true) c;

CREATE TEMP TABLE t_l (k text PRIMARY KEY, lotto_id bigint, lock_batch_id uuid);

INSERT INTO t_l
SELECT 'LA', l.lotto_id, l.lock_batch_id
  FROM t_comm c
  JOIN vendite.commesse_attivita ca ON ca.id = c.attivita_id,
       dbops.fn_pgtap_crea_lotto('recupero LA', 'DRAFT', c.billing_account_id,
                                 ca.tipo_doc_fiscale_id, p_del_cliente => true) l;

CREATE TEMP TABLE t_att AS
SELECT * FROM dbops.fn_pgtap_fattura_attivita('recupero verbo',
         ARRAY[(SELECT attivita_id FROM t_comm)], (SELECT lotto_id FROM t_l WHERE k = 'LA'));

CREATE TEMP TABLE t_f (k text PRIMARY KEY, l text, fattura_id bigint);

INSERT INTO t_f SELECT 'FA1', 'LA', fattura_id FROM t_att;

-- LB e LC: tre fatture dalla loro fixture, e i lotti col loro tipo di documento.
CREATE TEMP TABLE t_fb AS
SELECT v.k, v.l, f.fattura_id, f.tipo_doc_fiscale_id
  FROM (VALUES ('FB1', 'LB'), ('FB2', 'LB'), ('FC1', 'LC')) v(k, l)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_fattura(
           'recupero ' || v.k, 'DRAFT', (SELECT billing_account_id FROM t_mondo)) f;

INSERT INTO t_f SELECT k, l, fattura_id FROM t_fb;

INSERT INTO t_l
SELECT v.k, l.lotto_id, l.lock_batch_id
  FROM (VALUES ('LB'), ('LC')) v(k)
 CROSS JOIN LATERAL dbops.fn_pgtap_crea_lotto(
           'recupero ' || v.k, 'DRAFT', (SELECT billing_account_id FROM t_mondo),
           (SELECT tipo_doc_fiscale_id FROM t_fb WHERE k = 'FB1'),
           p_del_cliente => true) l;

INSERT INTO vendite.fatturazione_lotti_fatture (lotto_id, fattura_id, stato_doc_fiscale_id)
SELECT l.lotto_id, f.id, f.stato_doc_fiscale_id
  FROM t_f t
  JOIN t_l l ON l.k = t.l
  JOIN vendite.fatture f ON f.id = t.fattura_id
 WHERE t.l IN ('LB', 'LC');

-- L'articolo delle righe scritte a mano.
CREATE TEMP TABLE t_art AS
SELECT dbops.fn_pgtap_crea_articolo('PGTAP-RNF-ART') AS id;

-- FB1: una riga, e su quella riga un consumo di plafond (cio' che lascia il
-- task consuma_plafond_lotto).
CREATE TEMP TABLE t_riga AS
WITH ins AS (
  INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, articolo_id, descrizione, uom_id,
         qta, prezzo_unitario, iva_id, competenza_dal, competenza_al)
  SELECT (SELECT fattura_id FROM t_f WHERE k = 'FB1'), 1, (SELECT id FROM t_art),
         'Riga recupero verbo',
         (SELECT u.id FROM catalogo.unita_misura u WHERE u.attivo IS TRUE ORDER BY u.id LIMIT 1),
         1, 100,
         (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
         script.fn_data_operativa(), script.fn_data_operativa()
  RETURNING id)
SELECT id FROM ins;

CREATE TEMP TABLE t_titolo AS
WITH ins AS (
  INSERT INTO anagrafiche.soggetti_titoli_iva
      (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id,
       ambito, valido_dal, valido_al, protocollo, plafond)
  SELECT (SELECT cliente_soggetto_id FROM t_mondo),
         (SELECT emittente_fiscale_id FROM t_mondo),
         (SELECT t.id FROM config.tipi_titolo_iva t WHERE t.codice_interno = 'INTENTO'),
         (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
         'TUTTO', DATE '2050-01-01', DATE '2050-12-31', 'PGTAP-RNF-2050', 1000.00
  RETURNING id)
SELECT id FROM ins;

CREATE TEMP TABLE t_mov AS
WITH ins AS (
  INSERT INTO anagrafiche.soggetti_titoli_iva_movimenti
      (titolo_iva_id, tipo_movimento, imponibile, data_movimento, fattura_id, fattura_riga_id)
  SELECT (SELECT id FROM t_titolo), 'FATTURA', 100.00, DATE '2050-06-15',
         (SELECT fattura_id FROM t_f WHERE k = 'FB1'), (SELECT id FROM t_riga)
  RETURNING id)
SELECT id FROM ins;

-- Indirizzi e intestazione dai building block, come la pipeline: senza, una
-- fattura non esce dalla bozza.
CREATE FUNCTION pg_temp.completa(p_k text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
    PERFORM vendite.fn_snapshot_indirizzi_fattura(t.fattura_id),
            vendite.fn_snapshot_intestazione_fattura(t.fattura_id)
       FROM t_f t
      WHERE t.k = p_k;
END $f$;

SELECT pg_temp.completa(k) FROM t_f ORDER BY k;

-- Il lotto avanza come nel giro: lotto e fatture nella stessa unita' di
-- lavoro, il controllo di coerenza a fine passo.
CREATE FUNCTION pg_temp.porta_lotto(p_k text, p_codice text) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_lotto bigint := (SELECT lotto_id FROM t_l WHERE k = p_k);
    v_stato bigint := (SELECT s.id FROM config.stati_doc_fiscale s WHERE s.codice_interno = p_codice);
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    PERFORM vendite.fn_lotto_proietta_stato_step(v_lotto, v_stato);
    PERFORM vendite.fn_sync_lotto_fatture_stato(v_lotto, v_stato);
    SET CONSTRAINTS ALL IMMEDIATE;
END $f$;

-- Numera come il numeratore: il numero dal MOTORE, che muove il contatore, poi
-- anno e numero sulla fattura, da NULL.
CREATE FUNCTION pg_temp.numera(p_k text) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE
    v_id     bigint := (SELECT fattura_id FROM t_f WHERE k = p_k);
    v_numero bigint;
BEGIN
    SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA')
      INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = v_id;
    UPDATE vendite.fatture f
       SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
     WHERE f.id = v_id;
    RETURN v_numero;
END;
$f$;

SELECT pg_temp.porta_lotto(k, 'EMESSA') FROM t_l ORDER BY k;
SELECT pg_temp.numera(v.k) FROM (VALUES (1, 'FC1'), (2, 'FB1'), (3, 'FB2'), (4, 'FA1')) v(ord, k) ORDER BY v.ord;
SELECT pg_temp.porta_lotto(k, 'DEFINITIVA') FROM t_l ORDER BY k;

-- Il PDF di FB1 e il tentativo SDI, ancora da inviare, di FB2.
CREATE TEMP TABLE t_pdf AS
SELECT s.documento_generato_id
  FROM dbops.fn_pgtap_crea_stampa('FATTURA', (SELECT fattura_id FROM t_f WHERE k = 'FB1'), NULL,
           (SELECT emittente_fiscale_id FROM t_mondo)) s;

INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
SELECT (SELECT fattura_id FROM t_f WHERE k = 'FB2'), 1, s.id
  FROM config.stati_sdi s
 WHERE s.codice_interno = 'DA_INVIARE';

-- I due contatori: registro e anno, e la data della fattura che restera' numerata.
CREATE TEMP TABLE t_r AS
SELECT v.r, f.registro_id, f.anno,
       (SELECT c.data FROM vendite.fatture c WHERE c.id = (SELECT fattura_id FROM t_f WHERE k = 'FC1')) AS data_fc1
  FROM (VALUES ('RB', 'FB1'), ('RA', 'FA1')) v(r, k)
  JOIN t_f t ON t.k = v.k
  JOIN vendite.fatture f ON f.id = t.fattura_id;

CREATE FUNCTION pg_temp.fatture(p_ids bigint[]) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(string_agg(COALESCE(f.k, '?' || u.id), ',' ORDER BY f.k), '-')
      FROM unnest(p_ids) AS u(id)
      LEFT JOIN t_f f ON f.fattura_id = u.id
$f$;

CREATE FUNCTION pg_temp.lotti(p_ids bigint[]) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(string_agg(COALESCE(l.k, '?' || u.id), ',' ORDER BY l.k), '-')
      FROM unnest(p_ids) AS u(id)
      LEFT JOIN t_l l ON l.lotto_id = u.id
$f$;

-- La chiamata del verbo: numero di partenza, motivo, le fatture attese per
-- nome, il contatore (RB se non si dice altro) e la dichiarazione (NULL: non si
-- passa, la chiamata coi sei argomenti).
CREATE FUNCTION pg_temp.chiama(p_numero bigint, p_motivo text, p_attese text[], p_r text DEFAULT 'RB',
                               p_dichiarata boolean DEFAULT NULL) RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT format('SELECT * FROM vendite.fn_recupera_numeri_fatture(%s, %s::smallint, %L, %s, %L, %L::bigint[]%s)',
                  r.registro_id, r.anno, '', p_numero, p_motivo,
                  ARRAY(SELECT t.fattura_id FROM t_f t WHERE t.k = ANY (p_attese) ORDER BY 1),
                  COALESCE(', ' || p_dichiarata, ''))
      FROM t_r r
     WHERE r.r = p_r
$f$;

-- Lo stato di fatture e lotti, in una riga che si legge.
CREATE FUNCTION pg_temp.stato_fatture() RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT string_agg(t.k || '=' || COALESCE(f.numero::text, '-') || '/' || s.codice_interno
                      || '/' || COALESCE((SELECT l.k FROM vendite.fatturazione_lotti_fatture lf
                                            JOIN t_l l ON l.lotto_id = lf.lotto_id
                                           WHERE lf.fattura_id = f.id), '-'),
                      ' ' ORDER BY t.k)
      FROM t_f t
      JOIN vendite.fatture f ON f.id = t.fattura_id
      JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
$f$;

CREATE FUNCTION pg_temp.stato_lotti() RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT string_agg(t.k || '=' || s.codice_interno, ' ' ORDER BY t.k)
      FROM t_l t
      JOIN vendite.fatturazione_lotti l ON l.id = t.lotto_id
      JOIN config.stati_doc_fiscale s ON s.id = l.stato_doc_fiscale_id
$f$;

CREATE FUNCTION pg_temp.contatore(p_r text DEFAULT 'RB') RETURNS text
LANGUAGE sql STABLE AS $f$
    SELECT rp.last_numero || '/' || COALESCE(rp.ultima_data::text, '-')
      FROM vendite.registri_fatturazione_progressivi rp
      JOIN t_r r ON r.registro_id = rp.registro_id AND r.anno = rp.anno
     WHERE rp.serie = ''
       AND r.r = p_r
$f$;

SELECT is(
    pg_temp.stato_fatture() || ' | ' || pg_temp.stato_lotti()
        || ' | RB=' || pg_temp.contatore() || ' RA=' || split_part(pg_temp.contatore('RA'), '/', 1)
        || ' | registri=' || (SELECT count(DISTINCT registro_id) FROM t_r),
    'FA1=1/DEFINITIVA/LA FB1=2/DEFINITIVA/LB FB2=3/DEFINITIVA/LB FC1=1/DEFINITIVA/LC'
        || ' | LA=DEFINITIVA LB=DEFINITIVA LC=DEFINITIVA'
        || ' | RB=3/' || (SELECT max(f.data) FROM vendite.fatture f JOIN t_f t ON t.fattura_id = f.id WHERE t.l IN ('LB', 'LC'))
        || ' RA=1 | registri=2',
    '1) fixture: tre numeri su un contatore e uno sull''altro, tre lotti DEFINITIVA con le loro fatture');

-- ============================================================
-- 2) Struttura
-- ============================================================
SELECT is(
    (SELECT string_agg(p.proname || '=' || p.prosecdef || '/' || has_function_privilege('zeroerp_app', p.oid, 'EXECUTE'),
                       ' ' ORDER BY p.proname)
       FROM pg_proc p
      WHERE p.oid IN (to_regprocedure('vendite.fn_recupera_numeri_fatture(bigint,smallint,character varying,bigint,text,bigint[],boolean)'),
                      to_regprocedure('vendite.fn_svuota_fatture_by_ids(bigint[],uuid[],text)'),
                      to_regprocedure('vendite.fn_lotto_riapri_in_bozza(bigint,text,text,jsonb)'),
                      to_regprocedure('vendite.fn_porta_recupero_numeri_aperta(regclass)'))),
    'fn_lotto_riapri_in_bozza=false/false fn_porta_recupero_numeri_aperta=false/true'
        || ' fn_recupera_numeri_fatture=true/true fn_svuota_fatture_by_ids=false/false',
    '2) il verbo e'' DEFINER ed eseguibile dall''app; i due nuclei sono riservati al proprietario');

-- ============================================================
-- 3-7) I rifiuti del verbo
-- ============================================================
SELECT is(
    pg_temp.esito(pg_temp.chiama(2, 'pgTAP: prova', ARRAY['FB1', 'FB2'])),
    'E_PERMESSO_NEGATO',
    '3) senza l''azione recupera_numeri_fatture: E_PERMESSO_NEGATO');

SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_mondo), 'recupera_numeri_fatture');

SELECT is(
    pg_temp.esito(pg_temp.chiama(2, '   ', ARRAY['FB1', 'FB2'])),
    'E_RECUPERO_MOTIVO_OBBLIGATORIO',
    '4) un motivo di soli spazi: E_RECUPERO_MOTIVO_OBBLIGATORIO');

SELECT is(
    pg_temp.esito(pg_temp.chiama(2, 'pgTAP: prova', ARRAY[]::text[])),
    'E_VENDITE_CHIAMATA_NON_VALIDA',
    '5) senza l''elenco delle fatture attese: E_VENDITE_CHIAMATA_NON_VALIDA');

SELECT is(
    pg_temp.esito(pg_temp.chiama(2, 'pgTAP: prova', ARRAY['FB2']))
        || ' | ' || pg_temp.stato_fatture() || ' | ' || pg_temp.contatore(),
    'E_RECUPERO_INSIEME_CAMBIATO | FA1=1/DEFINITIVA/LA FB1=2/DEFINITIVA/LB FB2=3/DEFINITIVA/LB FC1=1/DEFINITIVA/LC | 3/'
        || (SELECT max(f.data) FROM vendite.fatture f JOIN t_f t ON t.fattura_id = f.id WHERE t.l IN ('LB', 'LC')),
    '6) R-2: l''elenco atteso non e'' l''insieme da liberare: E_RECUPERO_INSIEME_CAMBIATO, e niente e'' cambiato');

-- L'operatore dell'altra azienda, col permesso: il registro non e' suo.
SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM t_altro), 'recupera_numeri_fatture');
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_altro)); END $ctx$;

CREATE TEMP TABLE t_fuori AS
SELECT pg_temp.esito(pg_temp.chiama(2, 'pgTAP: prova', ARRAY['FB1', 'FB2'])) AS esito;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_mondo)); END $ctx$;

SELECT is(
    (SELECT esito FROM t_fuori),
    'E_RECUPERO_CONTATORE_NON_TROVATO',
    '7) dall''altra azienda, col permesso: il contatore «non c''e''» (E_RECUPERO_CONTATORE_NON_TROVATO)');

-- ============================================================
-- 8-10) D-9: la GUC, accesa dall'applicazione, non apre niente
-- ============================================================
SELECT set_config('zeroerp.recupero_numeri_fatture', 'on', true);

SELECT is(
    pg_temp.senza_effetto(format('UPDATE vendite.fatture SET numero = NULL WHERE id = %s',
                         (SELECT fattura_id FROM t_f WHERE k = 'FB2'))),
    'E_FATTURA_NUMERO_NON_MODIFICABILE',
    '8) D-9: con la GUC accesa dall''app il numero non si toglie');

SELECT is(
    pg_temp.senza_effetto(format('UPDATE vendite.registri_fatturazione_progressivi SET last_numero = 1 WHERE registro_id = %s AND anno = %s AND serie = %L',
                                 (SELECT registro_id FROM t_r WHERE r = 'RB'), (SELECT anno FROM t_r WHERE r = 'RB'), '')),
    'E_CONTATORE_NON_ARRETRA',
    '9) D-9: con la GUC accesa dall''app il contatore non scende');

SELECT is(
    pg_temp.senza_effetto(format('DELETE FROM anagrafiche.soggetti_titoli_iva_movimenti WHERE id = %s',
                         (SELECT id FROM t_mov))),
    'E_TITOLO_IVA_MOVIMENTO_IMMUTABILE',
    '10) D-9: con la GUC accesa dall''app il movimento di plafond non si cancella');

SELECT set_config('zeroerp.recupero_numeri_fatture', '', true);

-- ============================================================
-- 11-20) Il recupero dal numero 2
-- ============================================================
CREATE TEMP TABLE t_rec (recupero_id bigint, numero_da bigint, lotti_ids bigint[], fatture_ids bigint[],
                         contatori jsonb, avvisi jsonb);

SELECT is(
    pg_temp.esito_del_verbo('INSERT INTO t_rec ' || pg_temp.chiama(2, '  pgTAP: lotto numerato per errore  ', ARRAY['FB1', 'FB2'])),
    'ok',
    '11) il recupero dal numero 2 riesce');

SELECT is(
    (SELECT 'da=' || r.numero_da || ' lotti=' || pg_temp.lotti(r.lotti_ids)
            || ' fatture=' || pg_temp.fatture(r.fatture_ids) FROM t_rec r)
        || ' | ' || pg_temp.stato_fatture()
        || ' | righe=' || (SELECT count(*) FROM vendite.fatture_righe fr
                            WHERE fr.fattura_id IN (SELECT fattura_id FROM t_f WHERE l = 'LB'))
        || ' indirizzi=' || (SELECT count(*) FROM vendite.fatture_indirizzi fi
                              WHERE fi.fattura_id IN (SELECT fattura_id FROM t_f WHERE l = 'LB'))
        || ' ponte=' || (SELECT string_agg(lf.stato_esecuzione || '/' || COALESCE(lf.stato_doc_fiscale_id::text, '-')
                                           || '/' || COALESCE(lf.stato_sdi_id::text, '-'), ',' ORDER BY lf.fattura_id)
                           FROM vendite.fatturazione_lotti_fatture lf
                          WHERE lf.lotto_id = (SELECT lotto_id FROM t_l WHERE k = 'LB')),
    'da=2 lotti=LB fatture=FB1,FB2 | FA1=1/DEFINITIVA/LA FB1=-/DRAFT/LB FB2=-/DRAFT/LB FC1=1/DEFINITIVA/LC'
        || ' | righe=0 indirizzi=0 ponte=PENDING/-/-,PENDING/-/-',
    '12) le fatture liberate: senza numero, in bozza, vuote, ancora nel loro lotto col ponte come alla nascita');

SELECT is(
    pg_temp.contatore(),
    '1/' || (SELECT data_fc1 FROM t_r WHERE r = 'RB'),
    '13) il contatore scende a 1, con la data della fattura che resta numerata');

SELECT is(
    pg_temp.stato_lotti()
        || (SELECT ' LB: operativo=' || l.stato_operativo || ' riaperto=' || (l.riaperto_il IS NOT NULL)
              FROM vendite.fatturazione_lotti l
             WHERE l.id = (SELECT lotto_id FROM t_l WHERE k = 'LB')),
    'LA=DEFINITIVA LB=DRAFT LC=DEFINITIVA LB: operativo=APERTO riaperto=true',
    '14) il lotto liberato e'' in bozza e aperto; il lotto sotto la soglia e quello dell''altro registro non sono toccati');

SELECT is(
    (SELECT rn.motivo || '|' || (rn.auth_user_id = (SELECT auth_user_id FROM t_mondo)) || '|' || rn.numero_da
            || '|' || (rn.emittente_soggetto_ruolo_id = (SELECT emittente_soggetto_ruolo_id FROM t_mondo))
            || '|' || (SELECT string_agg(pg_temp.fatture(ARRAY[rf.fattura_id]) || '=' || rf.numero
                                         || '/' || pg_temp.lotti(ARRAY[rf.lotto_id]), ',' ORDER BY rf.numero)
                         FROM vendite.recuperi_numeri_fatture rf
                        WHERE rf.recupero_id = rn.id)
       FROM vendite.recuperi_numeri rn
      WHERE rn.id = (SELECT recupero_id FROM t_rec)),
    'pgTAP: lotto numerato per errore|true|2|true|FB1=2/LB,FB2=3/LB',
    '15) la traccia: il motivo ripulito, chi, da che numero, e le fatture coi numeri liberati');

SELECT is(
    (SELECT string_agg(e.evento_tipo || '/' || e.esito || '/' || (e.detail ->> 'numero')
                       || '/' || ((e.detail ->> 'recupero_id')::bigint = (SELECT recupero_id FROM t_rec)), ',')
       FROM documenti.documenti_generati_eventi e
      WHERE e.documento_generato_id = (SELECT documento_generato_id FROM t_pdf)
        AND e.evento_tipo = 'SUPERATO')
        || ' pdf=' || (SELECT count(*) FROM documenti.documenti_generati d
                        WHERE d.id = (SELECT documento_generato_id FROM t_pdf)),
    'SUPERATO/OK/2/true pdf=1',
    '16) il PDF resta, e prende l''evento SUPERATO col numero che portava e il recupero');

SELECT is(
    (SELECT count(*) FROM vendite.fatture_sdi t
      WHERE t.fattura_id IN (SELECT fattura_id FROM t_f WHERE l = 'LB')),
    0::bigint,
    '17) il tentativo SDI ancora da inviare e'' cancellato');

SELECT is(
    (SELECT count(*) FROM anagrafiche.soggetti_titoli_iva_movimenti m WHERE m.titolo_iva_id = (SELECT id FROM t_titolo))
        || ' traccia=' || (SELECT jsonb_array_length(rn.plafond_movimenti) || '/'
                                  || ((rn.plafond_movimenti -> 0 ->> 'id')::bigint = (SELECT id FROM t_mov))
                             FROM vendite.recuperi_numeri rn
                            WHERE rn.id = (SELECT recupero_id FROM t_rec)),
    '0 traccia=1/true',
    '18) il movimento di plafond e'' cancellato dal registro, e copiato intero nella traccia');

SELECT is(
    (SELECT string_agg(e.severity || '/' || (e.payload ->> 'stato_precedente')
                       || '/' || ((e.payload ->> 'recupero_id')::bigint = (SELECT recupero_id FROM t_rec)), ',')
       FROM vendite.event_log e
      WHERE e.entity_type = 'LOTTO'
        AND e.entity_id = (SELECT lotto_id FROM t_l WHERE k = 'LB')
        AND e.event_code = 'LOTTO_NUMERI_RECUPERATI'),
    'WARN/DEFINITIVA/true',
    '19) il giornale del lotto: LOTTO_NUMERI_RECUPERATI, con lo stato di prima e il recupero');

SELECT is(
    COALESCE(current_setting('zeroerp.recupero_numeri_fatture', true), '') || '|'
        || COALESCE(current_setting('zeroerp.maintenance_reset_lotto_draft', true), ''),
    '|',
    '20) il verbo esce a porte chiuse');

-- ============================================================
-- 21-23) R-1: il lotto riparte
-- ============================================================
-- La rigenerazione ritrova FB1 e la riempie; FB2 non la ritrova, e resta vuota.
INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, articolo_id, descrizione, uom_id,
       qta, prezzo_unitario, iva_id, competenza_dal, competenza_al)
SELECT (SELECT fattura_id FROM t_f WHERE k = 'FB1'), 1, (SELECT id FROM t_art),
       'Riga rigenerata',
       (SELECT u.id FROM catalogo.unita_misura u WHERE u.attivo IS TRUE ORDER BY u.id LIMIT 1),
       1, 100,
       (SELECT i.id FROM config.iva i WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1),
       script.fn_data_operativa(), script.fn_data_operativa();

SELECT pg_temp.completa('FB1');

-- L'esito in un'istruzione sua: nella stessa istruzione le letture (funzioni
-- STABLE, sottoquery) vedrebbero i dati di prima della chiamata.
CREATE TEMP TABLE t_e21 AS SELECT pg_temp.esito($$SELECT pg_temp.porta_lotto('LB', 'EMESSA')$$) AS e;

SELECT is(
    (SELECT e FROM t_e21)
        || ' | ' || pg_temp.stato_fatture() || ' | ' || pg_temp.stato_lotti(),
    'ok | FA1=1/DEFINITIVA/LA FB1=-/EMESSA/LB FB2=-/DRAFT/- FC1=1/DEFINITIVA/LC'
        || ' | LA=DEFINITIVA LB=EMESSA LC=DEFINITIVA',
    '21) R-1: il lotto lascia la bozza; la fattura rigenerata lo segue, la testata rimasta vuota esce dal lotto');

SELECT is(
    (SELECT string_agg(e.severity || '/' || pg_temp.fatture(ARRAY(SELECT jsonb_array_elements_text(e.payload -> 'fatture_ids')::bigint)), ',')
       FROM vendite.event_log e
      WHERE e.entity_type = 'LOTTO'
        AND e.entity_id = (SELECT lotto_id FROM t_l WHERE k = 'LB')
        AND e.event_code = 'LOTTO_TESTATE_SGANCIATE')
        || ' testata=' || (SELECT count(*) FROM vendite.fatture f
                            WHERE f.id = (SELECT fattura_id FROM t_f WHERE k = 'FB2')),
    'WARN/FB2 testata=1',
    '22) R-1: l''atto e'' nel giornale del lotto, e la testata resta (una bozza fuori da ogni lotto)');

SELECT is(
    pg_temp.numera('FB1'),
    2::bigint,
    '23) il numero liberato si rida'': la fattura rigenerata prende il 2');

-- ============================================================
-- 24) Un lotto a meta' e uno definitivo, insieme
-- ============================================================
-- LB e' EMESSA con FB1 numerata (il lotto fermo a meta' della numerazione);
-- LC e' DEFINITIVA.
-- FB1 passa dal suo SECONDO recupero, e la sua stampa e' quella del primo: e'
-- gia' superata, e portava il numero di allora. Non prende un altro evento.
TRUNCATE t_rec;

CREATE TEMP TABLE t_e24 AS SELECT pg_temp.esito_del_verbo('INSERT INTO t_rec ' || pg_temp.chiama(1, 'pgTAP: secondo recupero', ARRAY['FC1', 'FB1'])) AS e;

SELECT is(
    (SELECT e FROM t_e24)
        || ' | ' || (SELECT 'lotti=' || pg_temp.lotti(r.lotti_ids) || ' fatture=' || pg_temp.fatture(r.fatture_ids) FROM t_rec r)
        || ' | ' || pg_temp.stato_fatture() || ' | ' || pg_temp.stato_lotti() || ' | ' || pg_temp.contatore()
        || ' | superato=' || (SELECT count(*) FROM documenti.documenti_generati_eventi e
                               WHERE e.documento_generato_id = (SELECT documento_generato_id FROM t_pdf)
                                 AND e.evento_tipo = 'SUPERATO'),
    'ok | lotti=LB,LC fatture=FB1,FC1 | FA1=1/DEFINITIVA/LA FB1=-/DRAFT/LB FB2=-/DRAFT/- FC1=-/DRAFT/LC'
        || ' | LA=DEFINITIVA LB=DRAFT LC=DRAFT | 0/- | superato=1',
    '24) un lotto a meta'' (EMESSA, numerato) e uno DEFINITIVA si liberano insieme: tutto in bozza, contatore a zero; la stampa gia'' superata non prende un secondo evento');

-- ============================================================
-- 25-29) L'altro registro: la fattura con riga, lucchetto e aggancio, e il PDF uscito
-- ============================================================
CREATE TEMP TABLE t_pdf_fa AS
SELECT s.documento_generato_id
  FROM dbops.fn_pgtap_crea_stampa('FATTURA', (SELECT fattura_id FROM t_f WHERE k = 'FA1'), NULL,
           (SELECT emittente_fiscale_id FROM t_mondo)) s;

INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, messaggio)
SELECT documento_generato_id, 'SCARICATO', 'OK', 'Fixture pgTAP: scaricato' FROM t_pdf_fa;

-- Un'altra stampa della stessa fattura, scaricata e poi superata da una CORREZIONE: il
-- recupero non le da' un secondo SUPERATO, e la sua uscita non deve contare dopo.
CREATE TEMP TABLE t_pdf_fa_corr AS
SELECT s.documento_generato_id
  FROM dbops.fn_pgtap_crea_stampa('FATTURA', (SELECT fattura_id FROM t_f WHERE k = 'FA1'), NULL,
           (SELECT emittente_fiscale_id FROM t_mondo)) s;
INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, messaggio)
SELECT documento_generato_id, 'SCARICATO', 'OK', 'Fixture pgTAP: scaricato' FROM t_pdf_fa_corr;
INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, detail)
SELECT documento_generato_id, 'SUPERATO', 'OK', jsonb_build_object('correzione_id', 0) FROM t_pdf_fa_corr;

SELECT is(
    pg_temp.esito_del_verbo(pg_temp.chiama(1, 'pgTAP: prova', ARRAY['FA1'], 'RA'))
        || ' ' || pg_temp.esito_del_verbo(pg_temp.chiama(1, 'pgTAP: prova', ARRAY['FA1'], 'RA', false))
        || ' | ' || split_part(pg_temp.stato_fatture(), ' ', 1) || ' ' || split_part(pg_temp.contatore('RA'), '/', 1),
    'E_RECUPERO_COPIA_NON_DICHIARATA E_RECUPERO_COPIA_NON_DICHIARATA | FA1=1/DEFINITIVA/LA 1',
    '25) D-RF-6: il PDF e'' uscito e la dichiarazione manca o e'' falsa: rifiutato, e niente e'' cambiato');

TRUNCATE t_rec;

CREATE TEMP TABLE t_e25 AS SELECT pg_temp.esito_del_verbo('INSERT INTO t_rec ' || pg_temp.chiama(1, 'pgTAP: terzo recupero', ARRAY['FA1'], 'RA', true)) AS e;

SELECT is(
    (SELECT e FROM t_e25)
        || ' | ' || pg_temp.stato_fatture() || ' | ' || pg_temp.stato_lotti()
        || ' | ' || split_part(pg_temp.contatore('RA'), '/', 1)
        || ' righe=' || (SELECT count(*) FROM vendite.fatture_righe fr
                          WHERE fr.fattura_id = (SELECT fattura_id FROM t_f WHERE k = 'FA1')),
    'ok | FA1=-/DRAFT/LA FB1=-/DRAFT/LB FB2=-/DRAFT/- FC1=-/DRAFT/LC | LA=DRAFT LB=DRAFT LC=DRAFT | 0 righe=0',
    '26) sull''altro registro, con la dichiarazione: la fattura di commessa torna in bozza nel suo lotto, senza righe');

SELECT is(
    (SELECT string_agg(rn.motivo || '=' || rn.dichiarata_nessuna_copia, ' | ' ORDER BY rn.id)
       FROM vendite.recuperi_numeri rn
      WHERE rn.registro_id IN (SELECT registro_id FROM t_r)),
    'pgTAP: lotto numerato per errore=false | pgTAP: secondo recupero=false | pgTAP: terzo recupero=true',
    '27) la dichiarazione sta nella traccia, e solo dove era richiesta');

-- Gli avvisi dopo il recupero. FC1 ha una stampa scaricata e poi superata da una
-- CORREZIONE: porta ancora il numero, e conta.
CREATE FUNCTION pg_temp.usciti() RETURNS text
LANGUAGE sql VOLATILE AS $f$
    SELECT COALESCE((SELECT pg_temp.fatture(ARRAY(SELECT jsonb_array_elements_text(a.a -> 'fatture')::bigint))
                       FROM jsonb_array_elements(script.fn_check_fatture_recupero_avvisi(
                                ARRAY(SELECT fattura_id FROM t_f))) a(a)
                      WHERE a.a ->> 'avviso' = 'PDF_USCITO'), '-')
$f$;

CREATE TEMP TABLE t_usciti (n int, chi text);
INSERT INTO t_usciti SELECT 1, pg_temp.usciti();

INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, messaggio, evento_at)
SELECT documento_generato_id, 'SCARICATO', 'OK', 'Fixture pgTAP: scaricato dopo il recupero', clock_timestamp() FROM t_pdf_fa;
INSERT INTO t_usciti SELECT 2, pg_temp.usciti();

CREATE TEMP TABLE t_pdf_fc AS
SELECT s.documento_generato_id
  FROM dbops.fn_pgtap_crea_stampa('FATTURA', (SELECT fattura_id FROM t_f WHERE k = 'FC1'), NULL,
           (SELECT emittente_fiscale_id FROM t_mondo)) s;
INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, messaggio, evento_at)
SELECT documento_generato_id, 'SCARICATO', 'OK', 'Fixture pgTAP: scaricato', clock_timestamp() FROM t_pdf_fc;
INSERT INTO documenti.documenti_generati_eventi (documento_generato_id, evento_tipo, esito, detail)
SELECT documento_generato_id, 'SUPERATO', 'OK', jsonb_build_object('correzione_id', 0) FROM t_pdf_fc;
INSERT INTO t_usciti SELECT 3, pg_temp.usciti();

SELECT is(
    (SELECT string_agg(chi, ' > ' ORDER BY n) FROM t_usciti),
    '- > FA1 > FA1,FC1',
    '28) l''uscita di prima del recupero non conta piu''; quella di dopo si'', e cosi'' quella superata da una correzione');

SELECT is(
    (SELECT string_agg((af.fattura_riga_id IS NULL) || '/' || af.lock_in_fatturazione
                       || '/' || (af.lock_batch_id IS NULL), ',')
       FROM vendite.attivita_fatturabili af
      WHERE af.id IN (SELECT attivita_fatturabile_id FROM t_att)),
    'true/false/true',
    '29) l''attivita'' della fattura svuotata torna libera: senza riga, senza lucchetto, senza il marchio del lotto');

-- ============================================================
-- 30-31) Catalogo e matrice
-- ============================================================
SELECT is(
    (SELECT string_agg(c.codice || '=' || c.classe || '/' || (m.messaggio IS NOT NULL), ' ' ORDER BY c.codice)
       FROM config.codici_errore c
       LEFT JOIN config.messaggi_errore m ON m.codice = c.codice AND m.lingua = 'it'
      WHERE c.codice IN ('E_RECUPERO_COPIA_NON_DICHIARATA', 'E_RECUPERO_INSIEME_CAMBIATO', 'E_RECUPERO_MOTIVO_OBBLIGATORIO'))
        -- I due codici evento li scrive il database: il rubinetto dei codici
        -- evento, che legge il Python, non li vede. Si presidiano dove nascono.
        || ' | eventi=' || (SELECT string_agg(ed.codice, ',' ORDER BY ed.codice)
                              FROM config.eventi_dominio ed
                             WHERE ed.codice IN ('LOTTO_NUMERI_RECUPERATI', 'LOTTO_TESTATE_SGANCIATE')
                               AND (ed.obsoleto_dal IS NULL OR ed.obsoleto_dal > script.fn_data_operativa())),
    'E_RECUPERO_COPIA_NON_DICHIARATA=DATO_ERRATO/true E_RECUPERO_INSIEME_CAMBIATO=CONFLITTO_STATO/true E_RECUPERO_MOTIVO_OBBLIGATORIO=DATO_ERRATO/true'
        || ' | eventi=LOTTO_NUMERI_RECUPERATI,LOTTO_TESTATE_SGANCIATE',
    '30) i tre codici d''errore sono a catalogo con classe e frase, e i due codici evento sono dichiarati');

SELECT is(
    (SELECT string_agg(CASE WHEN t.solo_lotto THEN 'lotto' ELSE 'fattura' END || ':' || da.codice_interno
                       || '>' || a.codice_interno, ' ' ORDER BY t.solo_lotto DESC, da.codice_interno)
            || ' | pulsanti=' || count(*) FILTER (WHERE t.meta ? 'action_key')
            || ' manuali=' || count(*) FILTER (WHERE (t.meta ->> 'manuale')::boolean)
       FROM config.stati_doc_fiscale_transizioni t
       JOIN config.stati_doc_fiscale da ON da.id = t.stato_from_id
       JOIN config.stati_doc_fiscale a ON a.id = t.stato_to_id
      WHERE t.azione_processo_codename = 'recupera_numeri_fatture'
        AND t.ammesso),
    'lotto:DEFINITIVA>DRAFT lotto:INVIATA>DRAFT fattura:DEFINITIVA>DRAFT fattura:EMESSA>DRAFT fattura:INVIATA>DRAFT'
        || ' | pulsanti=0 manuali=5',
    '31) la matrice: cinque passaggi verso la bozza con l''azione del recupero, manuali e senza pulsante');

SELECT * FROM finish();
ROLLBACK;
