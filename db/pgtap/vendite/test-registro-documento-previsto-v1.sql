-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP — il sezionale e la data che il documento prendera', in lista
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Piano: brief-db-registro-e-data-prevista-in-competenza §11.7 (DB-6)
--
-- Indice dei test:
--   1  fn_lookup_registro_id NON solleva con il tipo documento a NULL
--   2  fn_get_registro_id (involucro) solleva ancora, con SQLSTATE P0001
--   3  lookup e involucro danno lo STESSO registro su tutta la matrice
--   4  ⭐ i DUE ANCORAGGI, su un caso COSTRUITO: padre e figlio con utility
--      diversa -> BA di fatturazione dal PADRE, utility dalla RIGA
--   5  fn_resolve_registro_documento con billing account inesistente:
--      tutto NULL, nessun ripiego sul «registro di nessuno»
--   6  la vista attivita' SOPRAVVIVE a una riga senza tipo documento
--      (era il 500 sull'intera lista)
--      e la mostra senza sezionale
--   7  la vista non RE-IMPLEMENTA la data: coincide con fn_calcola_data_documento
--   8  D-9: dove la riga di fattura esiste, le colonne previsionali sono VUOTE
--   9  ⭐ D-2 su un caso COSTRUITO: gruppo con due sezionali -> codice e data VUOTI
--  10  ⭐ D-5 sullo stesso caso: il gruppo compare sotto ENTRAMBI i sezionali
--  11  registri_n e' sempre cardinality(registri_ids)
--  (security_invoker: presidiato da rls/test-rls-viste-security-invoker.sql,
--   non piu' qui — vedi la nota in coda al file)
--
-- rev 2026-12-29: azienda, sezionali, conti e attivita' si costruiscono (guida pgTAP, «Il
--   mondo si costruisce»). Prima 4, 9 e 10 si saltavano dove i dati non c'erano, e 3, 7, 8
--   e 11 contavano zero violazioni su zero righe. Ora ognuno dice anche quante ne guarda.
-- ------------------------------------------------------------

BEGIN;

-- Un'azienda nuova: nasce col suo sezionale standard, che copre ogni tipo di documento.
CREATE TEMP TABLE tmp_az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM tmp_az)); END $ctx$;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(11);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE tmp_m AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('registro previsto');

-- Il secondo sezionale: prende dallo standard il secondo tipo di documento, natura fattura.
CREATE TEMP TABLE tmp_reg AS
SELECT m.registro_id AS standard, min(m.tipo_doc_fiscale_id) OVER () AS tipo_uno, m.tipo_doc_fiscale_id AS tipo_due, m.id AS riga_matrice, NULL::bigint AS secondo
  FROM vendite.tipi_doc_fiscale_registri m
  JOIN vendite.registri_fatturazione r ON r.id = m.registro_id
 WHERE r.emittente_soggetto_ruolo_id = (SELECT soggetto_ruolo_id FROM tmp_az)
   AND m.natura_doc_id = config.fn_get_natura_doc_fiscale_id('FATTURA')
 ORDER BY m.tipo_doc_fiscale_id DESC LIMIT 1;
WITH ins AS (
    INSERT INTO vendite.registri_fatturazione (codice, descrizione, emittente_soggetto_ruolo_id, prefisso)
    SELECT 'PGTAP-REG-DUE', 'Fixture pgTAP: secondo sezionale', soggetto_ruolo_id, 'PG2' FROM tmp_az
    RETURNING id
)
UPDATE tmp_reg SET secondo = (SELECT id FROM ins);
UPDATE vendite.tipi_doc_fiscale_registri SET registro_id = (SELECT secondo FROM tmp_reg)
 WHERE id = (SELECT riga_matrice FROM tmp_reg);

-- Una commessa con due attivita' dello stesso preventivo (un gruppo fatturabile), una per
--   sezionale, e una terza di un altro documento, che il test 6 lascia senza tipo.
CREATE TEMP TABLE tmp_prev AS
SELECT v.n, p.preventivo_id, p.preventivo_uid, p.billing_account_id
  FROM (VALUES (1), (2)) v(n), dbops.fn_pgtap_crea_preventivo('registro previsto ' || v.n) p;
CREATE TEMP TABLE tmp_righe (caso text, n int, riga_id bigint);
DO $righe$
DECLARE k record; v_riga bigint;
BEGIN
    FOR k IN SELECT * FROM (VALUES ('UNO', 1), ('DUE', 1), ('SENZA_TIPO', 2)) v(caso, n) LOOP
        INSERT INTO vendite.preventivi_righe (preventivo_id, articolo_id, qta_operativa, prezzo_unitario, iva_id)
        SELECT p.preventivo_id, dbops.fn_pgtap_crea_articolo('PGT-RDP-' || k.caso, false), 1, 10,
               (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1)
          FROM tmp_prev p WHERE p.n = k.n
        RETURNING id INTO v_riga;
        INSERT INTO tmp_righe VALUES (k.caso, k.n, v_riga);
    END LOOP;
END
$righe$;
CREATE TEMP TABLE tmp_com AS
SELECT c.commessa_id FROM tmp_prev p,
       dbops.fn_pgtap_crea_commessa('registro previsto', NULL, p.billing_account_id) c
 WHERE p.n = 1;
CREATE TEMP TABLE tmp_att (caso text, attivita_id bigint);
DO $att$
DECLARE k record;
BEGIN
    FOR k IN SELECT * FROM tmp_righe LOOP
        INSERT INTO tmp_att
        SELECT k.caso, a.attivita_id
          FROM dbops.fn_pgtap_crea_commessa_attivita((SELECT commessa_id FROM tmp_com),
                   p_sorgente_codice  => 'PREVENTIVO',
                   p_sorgente_chiave  => (SELECT preventivo_uid::text FROM tmp_prev WHERE n = k.n),
                   p_sorgente_riga_id => k.riga_id) a;
    END LOOP;
END
$att$;
-- Il tipo si scrive a tutte e due: quello che il builder sceglie non e' una premessa.
UPDATE vendite.commesse_attivita ca
   SET tipo_doc_fiscale_id = CASE t.caso WHEN 'DUE' THEN r.tipo_due ELSE r.tipo_uno END
  FROM tmp_att t, tmp_reg r
 WHERE ca.id = t.attivita_id AND t.caso IN ('UNO', 'DUE');

-- Una seconda commessa, con l'attivita' gia' in fattura (test 8).
CREATE TEMP TABLE tmp_fatt AS
SELECT f.* FROM tmp_m m,
       dbops.fn_pgtap_crea_commessa('registro previsto, fatturata', NULL, m.billing_account_id, true, true) c,
       dbops.fn_pgtap_fattura_attivita('registro previsto', ARRAY[c.attivita_id]) f;

-- ============================================================
-- Il taglio lettore / involucro (L0, L1)
-- ============================================================

-- 1. ⛔ E' il difetto che ha fatto nascere DB-0: il CHECK ammette il tipo
--    documento a NULL su una riga non approvata, e una vista che chiamasse
--    l'involucro non mostrerebbe una colonna vuota — farebbe morire la lista.
SELECT is(
  (SELECT count(*)::int FROM vendite.fn_lookup_registro_id(NULL, NULL, NULL, NULL)),
  1,
  'lookup: con il tipo documento a NULL torna UNA riga e non solleva'
);

-- 2. L'involucro invece deve continuare a fermare chi SCRIVE.
--    ⚠️ Con lo SQLSTATE: senza, throws_ok accetterebbe anche il crash del guard.
SELECT throws_ok(
  $$ SELECT * FROM vendite.fn_get_registro_id(NULL) $$,
  'P0001',
  NULL,
  'involucro: con il tipo documento a NULL solleva ancora un errore di dominio'
);

-- 3. Equivalenza su TUTTA la matrice di configurazione (tipo x natura x
--    emittente): l'estrazione non ha cambiato nessuna risposta.
SELECT is(
  (SELECT (count(*) > 1)::text || '/' || count(*) FILTER (
              WHERE v.registro_id IS DISTINCT FROM n.registro_id
                 OR v.serie       IS DISTINCT FROM n.serie)
     FROM (SELECT DISTINCT m.tipo_doc_fiscale_id, m.natura_doc_id, r.emittente_soggetto_ruolo_id
             FROM vendite.tipi_doc_fiscale_registri m
             JOIN vendite.registri_fatturazione r ON r.id = m.registro_id) c
     CROSS JOIN LATERAL vendite.fn_get_registro_id(
              p_tipo_doc_fiscale_id         => c.tipo_doc_fiscale_id,
              p_natura_doc_id               => c.natura_doc_id,
              p_utility_id                  => NULL,
              p_emittente_soggetto_ruolo_id => c.emittente_soggetto_ruolo_id) v
     CROSS JOIN LATERAL vendite.fn_lookup_registro_id(
              p_tipo_doc_fiscale_id         => c.tipo_doc_fiscale_id,
              p_natura_doc_id               => c.natura_doc_id,
              p_utility_id                  => NULL,
              p_emittente_soggetto_ruolo_id => c.emittente_soggetto_ruolo_id) n),
  'true/0',
  'lookup e involucro rispondono identici su tutta la matrice di configurazione'
);

-- ============================================================
-- ⭐ I DUE ANCORAGGI (L2) — il caso si COSTRUISCE, non si cerca
-- ============================================================
-- ⚠️ E' il cuore della prova, e va costruito: i due ancoraggi si distinguono
--    SOLO dove parent_account_id e' valorizzato, e quella colonna e' nullable —
--    un confronto sulla popolazione esistente esercita i rami che quella
--    popolazione per caso contiene, e su un ramo opzionale non garantisce nulla.
-- ⚠️ Si fa variare la UTILITY e non l'emittente: fn_guard_albero_ba_emittente
--    impone che padre e figlio abbiano lo stesso emittente, quindi un figlio con
--    emittente diverso verrebbe RIFIUTATO e il test non partirebbe nemmeno.

CREATE TEMP TABLE tmp_albero AS
SELECT m.billing_account_id AS padre_id, m.utility_id AS utility_padre,
       (SELECT u.id FROM config.utilities u WHERE u.id <> m.utility_id ORDER BY u.id LIMIT 1) AS utility_figlio
  FROM tmp_m m;

-- Il figlio ha la sua istanza (un'istanza senza punto di prelievo tiene un servizio solo), sullo
--   stesso cliente; poi entra sotto il padre.
CREATE TEMP TABLE tmp_figlio AS
SELECT c.billing_account_id AS id
  FROM tmp_albero t, tmp_m m,
       dbops.fn_pgtap_crea_cliente_ba('registro previsto, figlio', t.utility_figlio,
                                      m.emittente_soggetto_ruolo_id, m.cliente_soggetto_ruolo_id) c;
UPDATE anagrafiche.billing_account SET parent_account_id = (SELECT padre_id FROM tmp_albero)
 WHERE id = (SELECT id FROM tmp_figlio);

-- 4. ⭐ LA PROVA: il BA di fatturazione viene dal PADRE, la utility dalla RIGA.
--    ⚠️ Scambiarli non darebbe nessun errore, solo un sezionale sbagliato.
SELECT is(
        (SELECT ARRAY[r.ba_fatturazione_id, r.utility_id::bigint]
           FROM anagrafiche.billing_account f
           CROSS JOIN LATERAL vendite.fn_resolve_registro_documento(
                    f.id,
                    (SELECT min(tipo_doc_fiscale_id) FROM vendite.tipi_doc_fiscale_registri),
                    NULL) r
          WHERE f.id = (SELECT id FROM tmp_figlio)),
        (SELECT ARRAY[t.padre_id, t.utility_figlio::bigint] FROM tmp_albero t),
        'i due ancoraggi: BA di fatturazione dal PADRE, utility dalla RIGA'
);

-- 5. Billing account non raggiungibile: tutto NULL. ⛔ Non si ripiega sul
--    livello meno specifico della gerarchia — un sezionale generico sarebbe
--    plausibile e sbagliato, e nessuno se ne accorgerebbe.
--    ℹ️ «Non trovato» e «non visibile sotto RLS» percorrono lo STESSO ramo
--    (`IF FOUND`), quindi questa asserzione copre il meccanismo di entrambi.
SELECT ok(
  (SELECT bool_and(ba_fatturazione_id IS NULL AND utility_id IS NULL
                   AND emittente_soggetto_ruolo_id IS NULL AND registro_id IS NULL)
     FROM vendite.fn_resolve_registro_documento(999999999::bigint, NULL, NULL)),
  'billing account irraggiungibile: tutto NULL, nessun ripiego sul registro generico'
);

-- ============================================================
-- La vista attivita' (L4)
-- ============================================================

-- 6. ⛔ Il difetto che DB-0 esiste per evitare, verificato dove morde: una riga
--    senza tipo documento non deve spegnere la lista da cui si fattura.
UPDATE vendite.commesse_attivita
   SET stato_approvazione = 'BOZZA', tipo_doc_fiscale_id = NULL
 WHERE id = (SELECT attivita_id FROM tmp_att WHERE caso = 'SENZA_TIPO');

SELECT is(
  (SELECT string_agg(t.caso || '=' || CASE a.registro_id WHEN r.standard THEN 'standard'
                                                         WHEN r.secondo  THEN 'secondo'
                                                         ELSE coalesce(a.registro_id::text, 'nessuno') END,
                     ' ' ORDER BY t.caso)
     FROM tmp_att t JOIN vendite.vw_dash_competenza_attivita a ON a.commessa_attivita_id = t.attivita_id, tmp_reg r),
  'DUE=secondo SENZA_TIPO=nessuno UNO=standard',
  'la vista attivita'' si legge anche con una riga senza tipo documento, che resta senza sezionale'
);

-- 7. La vista non RE-IMPLEMENTA il calcolo della data: lo delega.
--    ⚠️ E' l'asserzione che impedisce a qualcuno di «semplificare» la colonna
--    con un date_trunc scritto a mano, che il giorno del primo clamp mentirebbe.
SELECT is(
  (SELECT count(*) FILTER (WHERE a.commessa_attivita_id IN (SELECT attivita_id FROM tmp_att)) || '/' ||
          count(*) FILTER (WHERE a.data_documento_prevista IS DISTINCT FROM
          vendite.fn_calcola_data_documento(
              p_registro_id     => a.registro_id,
              p_competenza_mese => a.competenza_mese,
              p_serie           => (SELECT r.serie
                                      FROM vendite.fn_resolve_registro_documento(
                                               a.billing_account_id,
                                               (SELECT ca.tipo_doc_fiscale_id
                                                  FROM vendite.commesse_attivita ca
                                                 WHERE ca.id = a.commessa_attivita_id),
                                               (SELECT ca.natura_doc_id
                                                  FROM vendite.commesse_attivita ca
                                                 WHERE ca.id = a.commessa_attivita_id)) r),
              p_data_dichiarata => NULL))
     FROM vendite.vw_dash_competenza_attivita a
    WHERE a.registro_id IS NOT NULL),
  '2/0',
  'la data prevista e'' quella di fn_calcola_data_documento, non una riscrittura'
);

-- 8. ✅ D-9: dove il documento ESISTE GIA', nessuna previsione.
--    ⚠️ Il discriminante e' la riga di fattura, non lo stadio.
SELECT is(
  (SELECT count(*) FILTER (WHERE fattura_riga_id = (SELECT fattura_riga_id FROM tmp_fatt)) || '/' ||
          count(*) FILTER (WHERE registro_id IS NOT NULL OR data_documento_prevista IS NOT NULL)
     FROM vendite.vw_dash_competenza_attivita
    WHERE fattura_riga_id IS NOT NULL),
  '1/0',
  'D-9: con la riga di fattura gia'' esistente le colonne previsionali sono vuote'
);

-- ============================================================
-- ⭐ La vista gruppi (L5) — «uno oppure N», anche qui COSTRUITO
-- ============================================================
-- Il gruppo e' quello del preventivo 1: due attivita', un sezionale ciascuna.
CREATE TEMP TABLE tmp_multi AS
SELECT DISTINCT a.gruppo_key, a.competenza_mese, a.stadio, r.standard AS reg_uno, r.secondo AS reg_due
  FROM vendite.vw_dash_competenza_attivita a, tmp_reg r
 WHERE a.commessa_attivita_id IN (SELECT attivita_id FROM tmp_att WHERE caso IN ('UNO', 'DUE'));

-- 9. ✅ D-2: con piu' di un sezionale, codice e data restano VUOTI.
--    ⛔ Mai il primo che capita: sarebbe un valore plausibile che descrive
--    meta' di cio' che sta per succedere.
SELECT is(
  (SELECT ARRAY[g.n_attivita::text, g.registri_n::text,
                COALESCE(g.registro_codice, '<vuoto>'),
                COALESCE(g.data_documento_prevista::text, '<vuoto>')]
     FROM vendite.vw_dash_competenza_gruppi g
     JOIN tmp_multi t ON t.gruppo_key = g.gruppo_key
                     AND t.competenza_mese = g.competenza_mese
                     AND t.stadio = g.stadio),
  ARRAY['2', '2', '<vuoto>', '<vuoto>'],
  'D-2: due sezionali nel gruppo -> registri_n = 2, codice e data VUOTI'
);

-- 10. ✅ D-5: il filtro per sezionale trova il gruppo sotto ENTRAMBI.
--     ⛔ E' il motivo per cui il filtro lavora su registri_ids e non su
--     registro_codice, che li' e' NULL: filtrandoci sopra, il gruppo
--     multi-sezionale sparirebbe da tutti e due i filtri.
SELECT is(
  (SELECT ARRAY[
      (SELECT count(*)::int FROM vendite.vw_dash_competenza_gruppi g, tmp_multi t
        WHERE g.gruppo_key = t.gruppo_key AND g.competenza_mese = t.competenza_mese
          AND t.reg_uno = ANY(g.registri_ids)),
      (SELECT count(*)::int FROM vendite.vw_dash_competenza_gruppi g, tmp_multi t
        WHERE g.gruppo_key = t.gruppo_key AND g.competenza_mese = t.competenza_mese
          AND t.reg_due = ANY(g.registri_ids))]),
  ARRAY[1, 1],
  'D-5: il gruppo multi-sezionale compare sotto ENTRAMBI i filtri'
);

-- 11. registri_n non e' una seconda verita': e' cardinality(registri_ids).
--     ⚠️ E array_agg TIENE i NULL, a differenza di count(DISTINCT): e' cosi'
--     che «uno risolto + uno ignoto» conta 2 invece di mostrare un sezionale.
SELECT is(
  (SELECT count(*)::int FROM vendite.vw_dash_competenza_gruppi
    WHERE registri_n IS DISTINCT FROM cardinality(registri_ids)),
  0,
  'registri_n coincide sempre con cardinality(registri_ids)'
);

-- 12. ⛔ security_invoker e' una reloption invisibile nel corpo della vista: un
--     CREATE OR REPLACE che non la ripete la AZZERA, senza errore. Qui ci sta
--     lo scope emittente, quindi il presidio e' esplicito.
-- ⛔ QUI `security_invoker` NON SI PRESIDIA PIU' (rev 2026-09-07), e non e' una
--   rinuncia: lo fa gia' db/pgtap/rls/test-rls-viste-security-invoker.sql, su
--   TUTTE le viste che toccano dati in RLS — anche attraverso altre viste — e
--   leggendo la PROPRIETA' invece della parola. Nessun elenco di nomi.
--   ⚠️ Il doppione locale non aggiungeva copertura, e ne ha tolta: era scritto
--   come confronto di GRAFIA (`security_invoker=on`) ed e' diventato ROSSO su
--   una vista perfettamente sana, riscritta con `= true` — che significa la
--   stessa identica cosa. Due falsi allarmi il 2026-09-07, e una bisezione fra
--   due cantieri per scoprire che non era rotto niente.
--   ⭐ Una seconda sede diverge sempre; questa e' divergiata verso il FALSO
--   ALLARME, che e' il verso che fa spegnere i presidi.


SELECT finish();

ROLLBACK;
