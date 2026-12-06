-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: il soggetto del test e' la separazione fra DUE emittenti,
--   e nessun operatore ne vede due: config.user_emittenti_fiscali ha
--   `uq_user_emittenti_fiscali_auth_user`, cioe' UNIQUE su auth_user_id — «un
--   operatore, un emittente; multiemittente e' solo il super admin». La
--   proprieta' sotto esame (due contatori distinti) e' quindi INOSSERVABILE da
--   dentro un perimetro, per costruzione e non per configurazione. E' una
--   proprieta' del MODELLO — l'emittente sta nella chiave — non del percorso
--   applicativo, che ha il suo presidio in
--   db/pgtap/anagrafiche/test-soggetti-titoli-iva.sql (23 asserzioni, runner app).
-- pgtap-contesto: escluso — discende dal marcatore qui sopra: un contesto
--   operatore restringerebbe la vista a UN emittente e la fixture non
--   potrebbe nemmeno costruire il caso.
-- pgTAP test per Zero ERP
-- Test: I7 / D10-bis — lo stesso soggetto verso DUE emittenti ha DUE plafond,
--       e il consumo dell'uno non intacca l'altro.
--       Piano: brief-db-be-iva-risolutore-e-regime-cliente.md
--       D10-bis · §6 «pgTAP su I7, ed e' quello che nessuno penserebbe di scrivere»
-- ------------------------------------------------------------
-- Elenco test (plan 6):
-- 0) riferimenti minimi presenti                     (la fixture non mente)
-- 1) ⭐ due titoli dello STESSO tipo e periodo, verso due emittenti: si registrano
--       ENTRAMBI — e' l'emittente in chiave che lo permette
-- 2) il consumo sul titolo del primo emittente si registra
-- 3) ⭐ il titolo del SECONDO emittente resta a zero: due contatori, non uno
-- 4) ⭐ e la sua capienza e' ancora INTERA: consumando il plafond pieno lo copre
--       tutto, invece di spezzarsi sul residuo dell'altro
-- 5) ⭐ il titolo del secondo emittente su una fattura del primo: rifiutato
--       (D-T10-4 di brief-db-titoli-iva-restituzione-plafond)
--
-- Scopo:
--   D10-bis e' la decisione meno ovvia di questo cantiere: il titolo APPARTIENE
--   al soggetto — e' lui l'esportatore abituale — ma si PRESENTA a un fornitore
--   preciso, con un protocollo suo e un importo suo. Lo stesso esportatore che
--   compra da due societa' emittenti presenta DUE dichiarazioni.
--
--   ⛔ Senza la colonna dell'emittente in chiave, i due plafond si
--   consumerebbero da UN SOLO contatore. Il difetto non darebbe nessun errore:
--   si vedrebbe soltanto su un plafond esaurito prima del dovuto, cioe' su
--   precisamente il numero che l'Agenzia delle Entrate verifica.
--
--   ⭐ IL TEST 1 E IL TEST 4 PROVANO DUE COSE DIVERSE, e servono tutti e due:
--     * il test 1 guarda il VINCOLO — se l'emittente uscisse dalla chiave di
--       `ex_soggetti_titoli_iva_no_overlap`, il secondo titolo verrebbe
--       rifiutato e il difetto si vedrebbe subito;
--     * il test 4 guarda l'ARITMETICA — se il consumo cercasse il residuo per
--       (soggetto, tipo) invece che per riga di titolo, i due titoli
--       esisterebbero ma condividerebbero la capienza, e il secondo si
--       spezzerebbe su un residuo che non e' il suo. E' il difetto silenzioso,
--       ed e' quello che il test 3 da solo non prenderebbe.
--
--   ⚠️ LA FIXTURE COSTRUISCE I DUE EMITTENTI, non li cerca: un test che
--   iterasse su quelli che ci sono passerebbe a vuoto su un database
--   ricostruito da zero, cioe' in CI — la forma classica del «verde per
--   sottrazione».
--
--   ⛔ E IL PRIMO TENTATIVO E' STATO SCRITTO COME RUNNER APP, con la fixture
--   che aggiungeva i due emittenti alla whitelist dell'operatore. Non regge, e
--   la ragione e' nel modello: `config.user_emittenti_fiscali` ha una UNIQUE su
--   `auth_user_id`. Un operatore ha UN emittente — e' la regola di dominio che
--   `script.fn_pgtap_set_contesto_operatore` cita per esteso. Percio' questo
--   file gira come owner, dichiarato in testa: la RLS delle tre tabelle e'
--   esercitata dall'altro file, quello con le 23 asserzioni.
--
-- ⭐ rev 2026-12-02 (brief-db-titoli-iva-restituzione-plafond, D-T10-4): il
--   registro rifiuta un titolo che non e' del cliente e dell'emittente della
--   fattura (20261201-36). Prima i due titoli si consumavano con UNA fattura
--   di un terzo cliente, verso un terzo emittente: il caso che il guard ferma.
--   Ora il cliente titolare ha un billing account per emittente, e ogni titolo
--   si consuma con una fattura del suo emittente. Il caso che il guard ferma
--   diventa il test 5: un operatore vede un emittente solo, quindi questo e'
--   l'unico file che lo sa costruire.
-- ------------------------------------------------------------

-- ⚠️ 1. TRANSAZIONE.
BEGIN;

-- ⚠️ 3. VINCOLI DIFFERITI: qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

-- ============================================================
-- FIXTURE: due aziende con un operatore ciascuna, un cliente titolare con un
-- billing account per azienda, una fattura per azienda.
-- ============================================================
CREATE TEMP TABLE tmp_2ef_emittenti AS
SELECT e.emittente_fiscale_id AS id, e.soggetto_ruolo_id AS sr_id, e.auth_user_id, 1 AS n
  FROM dbops.fn_pgtap_crea_emittente_operatore() e;
INSERT INTO tmp_2ef_emittenti
SELECT e.emittente_fiscale_id, e.soggetto_ruolo_id, e.auth_user_id, 2
  FROM dbops.fn_pgtap_crea_emittente_operatore() e;

-- Il cliente titolare, legato alla prima azienda.
CREATE TEMP TABLE tmp_2ef_cli AS
SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba(
           'Esportatore abituale 2EF', NULL,
           (SELECT sr_id FROM tmp_2ef_emittenti WHERE n = 1)) c;

-- ⭐ Il SECONDO billing account dello stesso cliente, legato alla seconda
--   azienda: lo stesso esportatore compra da tutte e due. Lo scrive il BB
--   anagrafiche.fn_crea_billing_account, con le scelte del builder
--   (utility gestita dall'azienda, codice libero, categoria, valuta).
--   ⛔ Finestra differita: l'istanza vuole il suo BA al COMMIT.
SET CONSTRAINTS ALL DEFERRED;
CREATE TEMP TABLE tmp_2ef_ba2 AS
SELECT b.billing_account_id
  FROM anagrafiche.fn_crea_billing_account(
           p_soggetto_ruolo_id           := (SELECT soggetto_ruolo_id FROM tmp_2ef_cli),
           p_utility_id                  := (SELECT ue.utility_id
                                               FROM anagrafiche.fn_utilities_emittente(
                                                        (SELECT sr_id FROM tmp_2ef_emittenti WHERE n = 2), 'CL') ue
                                              WHERE ue.gestita
                                              ORDER BY ue.utility_id LIMIT 1),
           p_campi                       := jsonb_build_object(
               'codice',               'PGTAP2EF' || (SELECT sr_id FROM tmp_2ef_emittenti WHERE n = 2),
               'categoria_cliente_id', (SELECT cc.id FROM anagrafiche.categorie_clienti cc ORDER BY cc.id LIMIT 1),
               'valuta_id',            dbops.fn_pgtap_valuta()),
           p_istanza                     := jsonb_build_object(
               'codice', 'PGTAP2EF' || (SELECT sr_id FROM tmp_2ef_emittenti WHERE n = 2)),
           p_emittente_soggetto_ruolo_id := (SELECT sr_id FROM tmp_2ef_emittenti WHERE n = 2)) b;
SET CONSTRAINTS ALL IMMEDIATE;

-- Una fattura per azienda, ciascuna dal contesto del suo operatore: il
-- builder scrive per l'azienda di chi agisce e verifica il billing account.
SELECT script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM tmp_2ef_emittenti WHERE n = 1));
CREATE TEMP TABLE tmp_2ef_fattura AS
SELECT 1 AS n, f.fattura_id AS id
  FROM dbops.fn_pgtap_crea_fattura('titoli IVA 2EF uno', 'DRAFT',
           (SELECT billing_account_id FROM tmp_2ef_cli)) f;
SELECT script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM tmp_2ef_emittenti WHERE n = 2));
INSERT INTO tmp_2ef_fattura
SELECT 2, f.fattura_id
  FROM dbops.fn_pgtap_crea_fattura('titoli IVA 2EF due', 'DRAFT',
           (SELECT billing_account_id FROM tmp_2ef_ba2)) f;

CREATE TEMP TABLE tmp_2ef_refs AS
SELECT
    (SELECT soggetto_id FROM tmp_2ef_cli)               AS soggetto_id,
    (SELECT i.id FROM config.iva i
      WHERE i.attivo IS TRUE ORDER BY i.id LIMIT 1)     AS iva_id,
    (SELECT t.id FROM config.tipi_titolo_iva t
      WHERE t.codice_interno = 'INTENTO')               AS tipo_intento_id,
    (SELECT e.id FROM tmp_2ef_emittenti e WHERE e.n = 1) AS emittente_1_id,
    (SELECT e.id FROM tmp_2ef_emittenti e WHERE e.n = 2) AS emittente_2_id,
    dbops.fn_pgtap_crea_articolo('PGTAP-2EF-ART')       AS articolo_id;

SELECT ok(
    (SELECT soggetto_id IS NOT NULL
        AND iva_id           IS NOT NULL
        AND tipo_intento_id  IS NOT NULL
        AND emittente_1_id   IS NOT NULL
        AND emittente_2_id   IS NOT NULL
        AND emittente_1_id  <> emittente_2_id
       FROM tmp_2ef_refs)
    AND (SELECT count(*) = 2 FROM tmp_2ef_fattura),
    'Due emittenti fiscali COSTRUITI dalla fixture, distinti, con una fattura ciascuno allo stesso cliente'
  );

-- Le righe: 400 e 50 sulla fattura del primo emittente, 1000 su quella del secondo.
CREATE TEMP TABLE tmp_2ef_righe AS
WITH u AS (SELECT u.id FROM catalogo.unita_misura u WHERE u.attivo IS TRUE ORDER BY u.id LIMIT 1),
     ins AS (
  INSERT INTO vendite.fatture_righe (fattura_id, riga_nr, articolo_id, descrizione, uom_id,
         qta, prezzo_unitario, iva_id, competenza_dal, competenza_al)
  SELECT (SELECT id FROM tmp_2ef_fattura WHERE n = v.f), v.nr, (SELECT articolo_id FROM tmp_2ef_refs),
         'Riga ' || v.nr, (SELECT id FROM u), 1, v.imp, (SELECT iva_id FROM tmp_2ef_refs),
         script.fn_data_operativa(), script.fn_data_operativa()
    FROM (VALUES (1, 1, 400.00), (1, 2, 50.00), (2, 1, 1000.00)) v(f, nr, imp)
  RETURNING id, fattura_id, riga_nr)
SELECT max(id) FILTER (WHERE fattura_id = (SELECT id FROM tmp_2ef_fattura WHERE n = 1) AND riga_nr = 1) AS r400,
       max(id) FILTER (WHERE fattura_id = (SELECT id FROM tmp_2ef_fattura WHERE n = 1) AND riga_nr = 2) AS r50,
       max(id) FILTER (WHERE fattura_id = (SELECT id FROM tmp_2ef_fattura WHERE n = 2))                AS r1000
  FROM ins;

-- ============================================================
-- 1) ⭐ Stesso soggetto, stesso tipo, stesso periodo, DUE emittenti
-- ============================================================
CREATE TEMP TABLE tmp_2ef_titoli AS
WITH ins AS (
  INSERT INTO anagrafiche.soggetti_titoli_iva
      (soggetto_id, emittente_fiscale_id, tipo_titolo_iva_id, iva_id,
       ambito, valido_dal, valido_al, protocollo, plafond)
  SELECT r.soggetto_id, e.id, r.tipo_intento_id, r.iva_id,
         'TUTTO', DATE '2026-01-01', DATE '2026-12-31',
         'PGTAP-2EF-PROT-' || e.n, 1000.00
    FROM tmp_2ef_refs r, tmp_2ef_emittenti e
  RETURNING id, emittente_fiscale_id
)
SELECT i.id, i.emittente_fiscale_id, e.n
  FROM ins i JOIN tmp_2ef_emittenti e ON e.id = i.emittente_fiscale_id;

SELECT is(
    (SELECT count(*)::int FROM tmp_2ef_titoli),
    2,
    'Stesso soggetto, stesso tipo, stesso periodo, DUE emittenti: si registrano entrambi'
  );

-- ============================================================
-- 2-4) Due contatori, non uno
-- ============================================================
SELECT is(
    (SELECT c.quota_coperta
       FROM anagrafiche.fn_consuma_plafond_titolo_iva_righe(
                (SELECT id FROM tmp_2ef_titoli WHERE n = 1),
                (SELECT id FROM tmp_2ef_fattura WHERE n = 1),
                ARRAY[(SELECT r400 FROM tmp_2ef_righe)], ARRAY[400.00], DATE '2026-06-15') c),
    400.00::numeric,
    'Il titolo del primo emittente consuma 400 della sua capienza'
  );

SELECT is(
    (SELECT t.imponibile_utilizzato
       FROM anagrafiche.soggetti_titoli_iva t
      WHERE t.id = (SELECT id FROM tmp_2ef_titoli WHERE n = 2)),
    0::numeric,
    'Il titolo del SECONDO emittente resta a zero: due contatori distinti, non uno'
  );

-- ============================================================
-- 5) ⭐ Il titolo del secondo emittente su una fattura del primo (D-T10-4)
--    ⚠️ Prima del test 4, che esaurisce quel titolo: a capienza zero la madre
--    non scrive movimenti, e il guard del registro non avrebbe niente da vedere.
-- ============================================================
SELECT throws_like(
    format($$SELECT * FROM anagrafiche.fn_consuma_plafond_titolo_iva_righe(%s, %s, ARRAY[%s]::bigint[], ARRAY[50.00], DATE '2026-06-15')$$,
           (SELECT id FROM tmp_2ef_titoli WHERE n = 2),
           (SELECT id FROM tmp_2ef_fattura WHERE n = 1),
           (SELECT r50 FROM tmp_2ef_righe)),
    '%emittente diverso%',
    'Il titolo presentato al secondo emittente non consuma su una fattura del primo'
  );

SELECT is(
    (SELECT (c.quota_coperta, c.quota_ordinaria)::text
       FROM anagrafiche.fn_consuma_plafond_titolo_iva_righe(
                (SELECT id FROM tmp_2ef_titoli WHERE n = 2),
                (SELECT id FROM tmp_2ef_fattura WHERE n = 2),
                ARRAY[(SELECT r1000 FROM tmp_2ef_righe)], ARRAY[1000.00], DATE '2026-06-15') c),
    '(1000.00,0.00)',
    'Il secondo emittente ha capienza INTERA: copre 1000, non 600'
  );

SELECT * FROM finish();
ROLLBACK;
