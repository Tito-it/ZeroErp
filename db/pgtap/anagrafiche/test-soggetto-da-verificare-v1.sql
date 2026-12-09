-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il soggetto da verificare: il segno, i freni dei documenti fiscali, la verifica.
--   anagrafiche.soggetti.da_verificare                          (20261204-40)
--   anagrafiche.trgfn_soggetti_guard_da_verificare              (-41)
--   anagrafiche.fn_soggetto_da_verificare_del_billing_account   (-42; porta del nucleo: 20261208-51)
--   anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile (20261208-51, il nucleo INVOKER)
--   script.fn_check_fattura_emettibile, il motivo nuovo         (-43)
--   shop.trgfn_ricevute_guard_soggetto_da_verificare            (-44)
--   anagrafiche.fn_check_verifica_soggetto                      (-45)
--   anagrafiche.fn_verifica_soggetto                            (-46)
--   dbops.fn_pgtap_segna_da_verificare                          (-47)
--   Brief: brief-db-accessi-area-clienti §5.6.5 punto 3 (D-P1, D-P6, D-P10, D-P12), §5.15 (L3);
--          §5.15.16, R-F-2 (Q-RF-1: il nucleo INVOKER e la porta DEFINER).
--
-- ⭐ Il caso si COSTRUISCE (regola zero): una fattura in bozza col suo mondo
--   (azienda A, operatore, cliente: dbops.fn_pgtap_crea_fattura) e un'azienda
--   B col suo operatore. Il segno lo accende la fixture, come fara' la conferma
--   dell'iscrizione.
-- ⭐ La ricevuta vera (10-bis, 16-bis; brief §5.15.15, P-8): la ricevuta vuole
--   un conto del canale SHOP, e dal lotto L8 anagrafiche.fn_crea_billing_account
--   lo crea (canale_origine fra i campi ammessi). L'operatore di A apre un
--   conto SHOP sullo stesso ruolo della fattura.
-- ⚠️ Dopo la verifica (16-bis) la ricevuta passa i guard; nasce solo da
--   proprietario (PGTAP_RUNNER=owner, la prova dei changeSet). Dall'app la
--   ferma la RLS (42501): shop.ricevute ha una sola policy, in lettura per il
--   cliente, perche' la ricevuta non ha ancora un verbo che la scriva. I guard
--   BEFORE parlano prima della RLS, quindi il 10-bis e' lo stesso coi due
--   runner, e il 16-bis prova che il guard del soggetto non frena piu'.
--
-- Elenco test (plan 23):
--   La forma
--    1) la colonna: NOT NULL, default false
--    2) i due guard montati: sui soggetti e sulle ricevute
--    3) le quattro funzioni: il BB (la porta) e la check STABLE DEFINER, il nucleo
--       STABLE INVOKER, il verbo DEFINER
--    3-bis) la porta chiama il nucleo (pg_depend): la regola ha un corpo solo
--   Il segno si scrive solo dai verbi
--    4) ⛔ l'app accende il segno: E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO
--    5) l'app riscrive il segno com'era: passa
--    6) la fixture lo accende; il BB del conto rende il soggetto
--    7) ⛔ l'app spegne il segno da se': E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO
--   I freni
--    8) la check della fattura: il primo motivo, coi valori
--    9) ⛔ DRAFT -> EMESSA: E_FATTURA_SOGGETTO_DA_VERIFICARE
--   10) il guard della ricevuta: BEFORE INSERT per riga, dopo il guard del canale
--   10-bis) ⛔ la ricevuta vera, sul conto SHOP: E_RICEVUTA_SOGGETTO_DA_VERIFICARE
--   La verifica
--   11) ⛔ l'operatore senza il livello TUTTO: E_PERMESSO_NEGATO
--   12) la check per l'operatore di B, senza conti del soggetto: il motivo
--   12-bis) per l'operatore di B il nucleo tace (il conto e' fuori dal suo
--       perimetro) e la porta no; da proprietario la RLS non c'e': skip
--   13) ⛔ l'operatore di B verifica: E_SOGGETTO_VERIFICA_FUORI_AZIENDA
--   14) l'operatore di A verifica: true, e il segno e' spento
--   15) di nuovo: false, niente da fare
--   16) dopo la verifica la fattura non ha motivi e il BB del conto non frena
--   16-bis) dopo la verifica la ricevuta passa i guard (nasce, o la ferma la RLS dell'app)
--   La chiamata
--   17) ⛔ id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA
--   18) ⛔ soggetto inesistente: E_SOGGETTO_NOT_FOUND
--   Il segno alla nascita
--   19) ⛔ l'app crea un soggetto col segno acceso: E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: in testa. Gli helper aprono e RICHIUDONO da se' la
--   finestra dove serve (e' il loro contratto).
SET CONSTRAINTS ALL IMMEDIATE;

-- pgtap-contesto: escluso — il contesto lo apre il builder della fattura, e
--   il test lo sposta fra gli operatori delle due aziende.

SELECT plan(23);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE t_f AS
SELECT * FROM dbops.fn_pgtap_crea_fattura('soggetto da verificare');

-- Una riga con l'aliquota: la fattura e' completa, e all'emissione parla solo
--   il soggetto. Nessuna funzione DB scrive le righe della fattura.
INSERT INTO vendite.fatture_righe (
    fattura_id, riga_nr, descrizione, qta, prezzo_unitario, imponibile_riga,
    competenza_dal, competenza_al, iva_id)
SELECT f.fattura_id, 1, 'Riga pgTAP', 1, 10.00, 10.00,
       script.fn_data_operativa(), script.fn_data_operativa(),
       (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1)
  FROM t_f f;

CREATE TEMP TABLE t_s AS
SELECT sr.soggetto_id
  FROM anagrafiche.billing_account ba
  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ba.soggetto_ruolo_id
 WHERE ba.id = (SELECT billing_account_id FROM t_f);

CREATE TEMP TABLE t_b AS
SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();

-- ============================================================
-- La forma
-- ============================================================
SELECT ok(
  (SELECT a.attnotnull AND pg_get_expr(d.adbin, d.adrelid) = 'false'
     FROM pg_attribute a
     JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
    WHERE a.attrelid = 'anagrafiche.soggetti'::regclass
      AND a.attname = 'da_verificare'
      AND NOT a.attisdropped),
  '1) da_verificare: NOT NULL, default false');

SELECT is(
  (SELECT array_agg(format('%I.%I', n.nspname, c.relname) ORDER BY n.nspname, c.relname)
     FROM pg_trigger t
     JOIN pg_class c ON c.oid = t.tgrelid
     JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE NOT t.tgisinternal
      AND t.tgfoid IN ('anagrafiche.trgfn_soggetti_guard_da_verificare()'::regprocedure,
                       'shop.trgfn_ricevute_guard_soggetto_da_verificare()'::regprocedure)),
  ARRAY['anagrafiche.soggetti', 'shop.ricevute'],
  '2) i due guard montati, uno sui soggetti e uno sulle ricevute');

SELECT is(
  (SELECT array_agg(p.proname::text || ':' || p.provolatile::text || ':' || p.prosecdef::text ORDER BY p.proname)
     FROM pg_proc p
    WHERE p.oid IN ('anagrafiche.fn_soggetto_da_verificare_del_billing_account(bigint)'::regprocedure,
                    'anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile(bigint)'::regprocedure,
                    'anagrafiche.fn_check_verifica_soggetto(uuid)'::regprocedure,
                    'anagrafiche.fn_verifica_soggetto(uuid)'::regprocedure)),
  ARRAY['fn_check_verifica_soggetto:s:true',
        'fn_soggetto_da_verificare_del_billing_account:s:true',
        'fn_soggetto_da_verificare_del_billing_account_visibile:s:false',
        'fn_verifica_soggetto:v:true'],
  '3) la porta e la check STABLE e DEFINER, il nucleo STABLE e INVOKER, il verbo DEFINER');

-- La porta non ripete la regola: la sua sola dipendenza fra le funzioni e' il
--   nucleo (BEGIN ATOMIC: la chiamata sta in pg_depend).
SELECT is(
  (SELECT array_agg(d.refobjid ORDER BY d.refobjid)
     FROM pg_depend d
    WHERE d.classid = 'pg_proc'::regclass
      AND d.objid = 'anagrafiche.fn_soggetto_da_verificare_del_billing_account(bigint)'::regprocedure
      AND d.refclassid = 'pg_proc'::regclass),
  ARRAY['anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile(bigint)'::regprocedure::oid],
  '3-bis) la porta chiama il nucleo, e nient''altro: la regola ha un corpo solo');

-- ============================================================
-- Il segno si scrive solo dai verbi
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET da_verificare = true WHERE id = %L$$,
    (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO',
  '4) l''app accende il segno da se'': rifiutato');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET da_verificare = false WHERE id = %L$$,
    (SELECT soggetto_id FROM t_s))),
  NULL,
  '5) l''app riscrive il segno com''era: passa');

SELECT dbops.fn_pgtap_segna_da_verificare((SELECT soggetto_id FROM t_s));

SELECT is(
  anagrafiche.fn_soggetto_da_verificare_del_billing_account((SELECT billing_account_id FROM t_f)),
  (SELECT soggetto_id FROM t_s),
  '6) la fixture accende il segno, e il BB del conto rende il soggetto');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$UPDATE anagrafiche.soggetti SET da_verificare = false WHERE id = %L$$,
    (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO',
  '7) l''app spegne il segno da se'': rifiutato');

-- Da proprietario (PGTAP_RUNNER=owner, la prova dei changeSet) il 7 passa e
--   spegne il segno: lo si riaccende, e i test dopo non dipendono dal runner.
SELECT dbops.fn_pgtap_segna_da_verificare((SELECT soggetto_id FROM t_s));

-- ============================================================
-- I freni
-- ============================================================
SELECT is(
  (SELECT jsonb_build_array(m -> 0 ->> 'codice', m -> 0 -> 'valori' -> 0, m -> 0 -> 'valori' -> 1)
     FROM (SELECT script.fn_check_fattura_emettibile((SELECT fattura_id FROM t_f)) AS m) x),
  jsonb_build_array('E_FATTURA_SOGGETTO_DA_VERIFICARE',
                    (SELECT fattura_id FROM t_f)::text,
                    (SELECT s.ragione_sociale_completa FROM anagrafiche.soggetti s
                      WHERE s.id = (SELECT soggetto_id FROM t_s))),
  '8) la check della fattura: primo motivo E_FATTURA_SOGGETTO_DA_VERIFICARE, con la fattura e il cliente');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$SELECT vendite.fn_fattura_proietta_stato(%s, (SELECT s.id FROM config.stati_doc_fiscale s
                                                      WHERE s.codice_interno = 'EMESSA'))$$,
    (SELECT fattura_id FROM t_f))),
  'E_FATTURA_SOGGETTO_DA_VERIFICARE',
  '9) DRAFT -> EMESSA per un cliente da verificare: rifiutata');

-- Il guard della ricevuta parla dopo quello del canale: una ricevuta su un
--   conto che non e' dello shop resta E_SHOP_RICEVUTA_BA_CANALE_INVALIDO.
SELECT ok(
  (SELECT (t.tgtype & 1) = 1            -- FOR EACH ROW
          AND (t.tgtype & 2) = 2        -- BEFORE
          AND (t.tgtype & 28) = 4       -- solo INSERT
          AND t.tgname COLLATE "C" > (SELECT c.tgname FROM pg_trigger c
                                       WHERE c.tgrelid = 'shop.ricevute'::regclass
                                         AND c.tgfoid = 'shop.trgfn_ricevute_guard_ba_canale()'::regprocedure)
     FROM pg_trigger t
    WHERE t.tgrelid = 'shop.ricevute'::regclass
      AND t.tgfoid = 'shop.trgfn_ricevute_guard_soggetto_da_verificare()'::regprocedure),
  '10) il guard della ricevuta: BEFORE INSERT per riga, dopo il guard del canale');

-- ============================================================
-- La verifica
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$SELECT anagrafiche.fn_verifica_soggetto(%L)$$, (SELECT soggetto_id FROM t_s))),
  'E_PERMESSO_NEGATO',
  '11) l''operatore di A senza il livello TUTTO sul cliente: rifiutato');

SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_f), 'anagrafiche', 'TUTTO');
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM t_b), 'anagrafiche', 'TUTTO');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_b)); END $ctx$;

SELECT is(
  (SELECT m -> 0 ->> 'codice' FROM (SELECT anagrafiche.fn_check_verifica_soggetto((SELECT soggetto_id FROM t_s)) AS m) x),
  'E_SOGGETTO_VERIFICA_FUORI_AZIENDA',
  '12) la check per l''operatore di B, che non ha conti del soggetto: il motivo');

-- Il conto della fattura e' dell'azienda A: per l'operatore di B e' fuori dal
--   perimetro. Il nucleo legge con i suoi diritti e tace; la porta legge come
--   il proprietario e risponde. E' la differenza che il cruscotto eredita.
-- ⚠️ Da proprietario (la prova dei changeSet) la RLS non si applica e il conto
--   si vede: il caso si prova solo come applicazione, e li' non scatta lo skip.
SELECT CASE
  WHEN EXISTS (SELECT 1 FROM anagrafiche.billing_account ba
                WHERE ba.id = (SELECT billing_account_id FROM t_f))
  THEN skip('12-bis) il conto di A si vede da B: RLS non applicata a questo ruolo (owner o BYPASSRLS)', 1)
  ELSE is(
    jsonb_build_array(
      anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile((SELECT billing_account_id FROM t_f)),
      anagrafiche.fn_soggetto_da_verificare_del_billing_account((SELECT billing_account_id FROM t_f))),
    jsonb_build_array(NULL::uuid, (SELECT soggetto_id FROM t_s)),
    '12-bis) per l''operatore di B il nucleo tace sul conto di A, la porta no')
END;

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$SELECT anagrafiche.fn_verifica_soggetto(%L)$$, (SELECT soggetto_id FROM t_s))),
  'E_SOGGETTO_VERIFICA_FUORI_AZIENDA',
  '13) l''operatore di B verifica: rifiutato');

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM t_f)); END $ctx$;

-- Il conto dello shop, sullo stesso ruolo della fattura (un'istanza nuova:
--   un'istanza ha un conto per utility), aperto dall'operatore di A col verbo.
--   L'istanza nasce un'istruzione prima del suo conto: la creazione sta in
--   una finestra DEFERRED, come al COMMIT del backend.
CREATE TEMP TABLE t_shop (billing_account_id bigint);
DO $shop$
BEGIN
    SET CONSTRAINTS ALL DEFERRED;
    INSERT INTO t_shop
    SELECT b.billing_account_id
      FROM t_f f
      JOIN anagrafiche.billing_account ba ON ba.id = f.billing_account_id
     CROSS JOIN LATERAL anagrafiche.fn_crea_billing_account(
               f.cliente_soggetto_ruolo_id, f.utility_id,
               jsonb_build_object('canale_origine', 'SHOP', 'categoria_cliente_id', ba.categoria_cliente_id),
               p_emittente_soggetto_ruolo_id := f.emittente_soggetto_ruolo_id) b;
    SET CONSTRAINTS ALL IMMEDIATE;
END
$shop$;

-- La ricevuta del conto dello shop.
CREATE OR REPLACE FUNCTION pg_temp.ricevuta(p_numero text) RETURNS text
LANGUAGE sql AS $$
    SELECT format(
        $q$INSERT INTO shop.ricevute (numero, soggetto_ruolo_id, billing_account_id, totale_lordo, pagamento_metodo)
           VALUES (%L, %s, %s, 12.20, 'CARTA')$q$,
        p_numero || '-' || (SELECT billing_account_id FROM t_shop),
        (SELECT cliente_soggetto_ruolo_id FROM t_f), (SELECT billing_account_id FROM t_shop))
$$;

SELECT is(
  dbops.fn_pgtap_codice_errore(pg_temp.ricevuta('PGTAP-R1')),
  'E_RICEVUTA_SOGGETTO_DA_VERIFICARE',
  '10-bis) la ricevuta vera, sul conto dello shop, di un soggetto da verificare: rifiutata');

-- ⚠️ La chiamata e la lettura in due istruzioni: dentro una sola, la lettura
--   vede la fotografia di prima del verbo.
CREATE TEMP TABLE t_v AS
SELECT anagrafiche.fn_verifica_soggetto((SELECT soggetto_id FROM t_s)) AS era;

SELECT is(
  (SELECT era::text FROM t_v) || ' '
    || (SELECT s.da_verificare::text FROM anagrafiche.soggetti s WHERE s.id = (SELECT soggetto_id FROM t_s)),
  'true false',
  '14) l''operatore di A verifica: true, e il segno e'' spento');

SELECT is(
  anagrafiche.fn_verifica_soggetto((SELECT soggetto_id FROM t_s)),
  false,
  '15) verificato di nuovo: false, niente da fare');

SELECT is(
  jsonb_build_array(
    script.fn_check_fattura_emettibile((SELECT fattura_id FROM t_f)),
    anagrafiche.fn_soggetto_da_verificare_del_billing_account((SELECT billing_account_id FROM t_f))),
  '[[], null]'::jsonb,
  '16) dopo la verifica la fattura non ha motivi e il BB del conto non frena');

SELECT ok(
  COALESCE(dbops.fn_pgtap_codice_errore(pg_temp.ricevuta('PGTAP-R2')), 'ok') IN ('ok', '42501'),
  '16-bis) dopo la verifica la ricevuta passa i guard: nasce da proprietario, dall''app la ferma la RLS');

-- ============================================================
-- La chiamata
-- ============================================================
SELECT is(
  dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_verifica_soggetto(NULL)$$),
  'E_SCRIPT_CHIAMATA_NON_VALIDA',
  '17) soggetto NULL: chiamata non valida');

SELECT is(
  dbops.fn_pgtap_codice_errore(format(
    $$SELECT anagrafiche.fn_verifica_soggetto(%L)$$, uuidv7())),
  'E_SOGGETTO_NOT_FOUND',
  '18) soggetto inesistente: E_SOGGETTO_NOT_FOUND');

-- ============================================================
-- Il segno alla nascita
-- ============================================================
-- La riga si copia da quella del cliente, tranne l'id (lo da' il default) e le
--   colonne generate; il segno si scrive acceso. Il guard e' in a05: parla
--   prima dei guard di valore e dell'unicita' del codice fiscale copiato, che
--   la riga non raggiunge.
-- ⚠️ Da proprietario (la prova dei changeSet) il guard passa per costruzione e
--   la copia la ferma un altro vincolo: rosso solo li', come il 4 e il 7.
SELECT is(
  dbops.fn_pgtap_codice_errore((
    SELECT format(
             $$INSERT INTO anagrafiche.soggetti (%1$s, da_verificare)
               SELECT %1$s, true FROM anagrafiche.soggetti WHERE id = %2$L$$,
             string_agg(quote_ident(a.attname), ', ' ORDER BY a.attnum),
             (SELECT soggetto_id FROM t_s))
      FROM pg_attribute a
     WHERE a.attrelid = 'anagrafiche.soggetti'::regclass
       AND a.attnum > 0
       AND NOT a.attisdropped
       AND a.attgenerated = ''
       AND a.attname NOT IN ('id', 'da_verificare'))),
  'E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO',
  '19) l''app crea un soggetto col segno acceso: rifiutato');

SELECT * FROM finish();
ROLLBACK;
