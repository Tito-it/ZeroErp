-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: seed DEF-8 — lista configurabile anagrafiche.fornitori
-- Scope: verifica che migration 20260524-11/12 + aggiornamenti CSV
--        abbiano prodotto lo stato atteso nel DB.
--
-- Indice test (1..15):
--   1.  Vista vw_fornitori_dettaglio ha id_fiscale_univoco_cf_piva
--   2.  Lista anagrafiche.fornitori presente in lista_definizione
--   3.  vista_sql della lista = vw_fornitori_dettaglio
--   4.  Esattamente 11 colonne attive nel catalogo fornitori
--   5.  Colonna id_fiscale ha campo_sorgente = id_fiscale_univoco_cf_piva
--   6.  Colonne con tipo_dato='boolean' hanno formato='yesno' (solo ritenuta_acconto)
--   7.  Preset fornitori_default presente e acceso
--   8.  Preset fornitori_default: pagina_dimensione NULL (lo standard dell'uso), ambito=sistema
--   9.  Esattamente 8 colonne nel preset fornitori_default
--   10. Tutte le 8 colonne del preset hanno visibile=true
--   11. Colonna codice ha fissata=true nel preset
--   12. Il preset mostra id_fiscale (CF/PIVA unificato), NON codice_fiscale
--   13. Le tre colonne dei doppioni del soggetto (pec_email, canale_fe,
--       split_payment) non sono nel catalogo, nemmeno spente (20261121-01)
--   14. La colonna regime_fiscale legge regime_fiscale_rf, il codice RF della
--       vista (20261121-03/-05)
--   15. Il bollino multi-emittente e' acceso, e il preset mostra l'azienda di ogni riga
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

SELECT plan(15);

-- =========================================================
-- 1. Vista vw_fornitori_dettaglio ha id_fiscale_univoco_cf_piva
-- =========================================================
SELECT ok(
    EXISTS (
        SELECT 1
          FROM information_schema.columns
         WHERE table_schema = 'anagrafiche'
           AND table_name   = 'vw_fornitori_dettaglio'
           AND column_name  = 'id_fiscale_univoco_cf_piva'
    ),
    '1. Vista vw_fornitori_dettaglio espone id_fiscale_univoco_cf_piva'
);

-- =========================================================
-- 2. Lista anagrafiche.fornitori presente in lista_definizione
-- =========================================================
SELECT ok(
    EXISTS (
        SELECT 1
          FROM ui.lista_definizione
         WHERE codice = 'anagrafiche.fornitori'
           AND attivo = TRUE
    ),
    '2. Lista anagrafiche.fornitori presente e attiva in lista_definizione'
);

-- =========================================================
-- 3. vista_sql della lista = vw_fornitori_dettaglio
-- =========================================================
SELECT is(
    (SELECT vista_sql FROM ui.lista_definizione WHERE codice = 'anagrafiche.fornitori'),
    'vw_fornitori_dettaglio',
    '3. Lista fornitori: vista_sql = vw_fornitori_dettaglio'
);

-- =========================================================
-- 4. Esattamente 11 colonne attive nel catalogo fornitori
-- =========================================================
SELECT is(
    (
        SELECT COUNT(*)::INTEGER
          FROM ui.lista_colonna lc
          JOIN ui.lista_definizione ld ON ld.id = lc.lista_id
         WHERE ld.codice = 'anagrafiche.fornitori'
           AND lc.attivo = TRUE
    ),
    -- ⚠️ 13, non 15, e il 15 non e' mai stato vero rispetto al seed.
    --    Il commit che ha parametrizzato questa lista (2000d8261) ha introdotto
    --    `id_fiscale` — che UNISCE codice fiscale e partita IVA, vedi il test 5
    --    qui sotto — e ha disattivato le due colonne che rimpiazza
    --    (`codice_fiscale` e `partita_iva`, entrambe `attivo=f` nel CSV dallo
    --    stesso commit). Il conto pero' e' rimasto a quello di prima.
    --    15 colonne attive erano ottenibili solo con un database DIVERGENTE dal
    --    seed: il test passava per la divergenza, non nonostante.
    --    Emerso il 2026-08-02, quando una modifica non correlata allo stesso
    --    CSV ha fatto ri-girare il loader `runOnChange` e riallineato il DB.
    -- Da 13 a 10 il 2026-11-21 (20261121-01): escono pec_email, canale_fe e
    --    split_payment, doppioni del soggetto (brief-db-fornitore-doppioni-
    --    del-soggetto, giro A).
    -- Da 10 a 11 il 2026-12-27: entra emittente_fiscale, l'azienda del fornitore.
    11,
    '4. Catalogo fornitori: esattamente 11 colonne attive (id_fiscale unisce CF e P.IVA)'
);

-- =========================================================
-- 5. Colonna id_fiscale punta a id_fiscale_univoco_cf_piva
-- =========================================================
SELECT is(
    (
        SELECT lc.campo_sorgente
          FROM ui.lista_colonna lc
          JOIN ui.lista_definizione ld ON ld.id = lc.lista_id
         WHERE ld.codice  = 'anagrafiche.fornitori'
           AND lc.codice  = 'id_fiscale'
    ),
    'id_fiscale_univoco_cf_piva',
    '5. Colonna id_fiscale: campo_sorgente = id_fiscale_univoco_cf_piva'
);

-- =========================================================
-- 6. Colonne boolean hanno formato='yesno' (resta ritenuta_acconto:
--    split_payment e' uscito il 2026-11-21, 20261121-01)
-- =========================================================
SELECT is(
    (
        SELECT COUNT(*)::INTEGER
          FROM ui.lista_colonna lc
          JOIN ui.lista_definizione ld ON ld.id = lc.lista_id
         WHERE ld.codice    = 'anagrafiche.fornitori'
           AND lc.tipo_dato = 'boolean'
           AND lc.formato   = 'yesno'
    ),
    1,
    '6. Colonne boolean (ritenuta_acconto): formato = yesno'
);

-- =========================================================
-- 7. Preset fornitori_default presente e acceso
-- =========================================================
SELECT ok(
    EXISTS (
        SELECT 1
          FROM ui.lista_preset lp
          JOIN ui.lista_definizione ld ON ld.id = lp.lista_id
         WHERE ld.codice   = 'anagrafiche.fornitori'
           AND lp.codice   = 'fornitori_default'
           AND lp.attivo   = TRUE
    ),
    '7. Preset fornitori_default presente e acceso'
);

-- =========================================================
-- 8. Preset: pagina_dimensione NULL, ambito=sistema
-- =========================================================
-- ⚠️ Rev 2026-11-22 (brief-db-revisione-ui, giro 3, U15 con Q9; 20261120-37): il seed
--   dei preset porta la misura NULL, cioe' lo standard: il default dell'uso della
--   lista. Il 50 scritto sul preset era una seconda sede della misura.
SELECT ok(
    EXISTS (
        SELECT 1
          FROM ui.lista_preset lp
          JOIN ui.lista_definizione ld ON ld.id = lp.lista_id
         WHERE ld.codice          = 'anagrafiche.fornitori'
           AND lp.codice          = 'fornitori_default'
           AND lp.pagina_dimensione IS NULL
           AND lp.ambito::TEXT    = 'sistema'
    ),
    '8. Preset fornitori_default: pagina_dimensione NULL (lo standard dell''uso), ambito=sistema'
);

-- =========================================================
-- 9. Esattamente 8 colonne nel preset fornitori_default
-- =========================================================
SELECT is(
    (
        SELECT COUNT(*)::INTEGER
          FROM ui.lista_preset_colonna lpc
          JOIN ui.lista_preset lp ON lp.id = lpc.preset_id
          JOIN ui.lista_definizione ld ON ld.id = lp.lista_id
         WHERE ld.codice  = 'anagrafiche.fornitori'
           AND lp.codice  = 'fornitori_default'
    ),
    8,
    '9. Preset fornitori_default: esattamente 8 colonne'
);

-- =========================================================
-- 10. Tutte le 8 colonne del preset hanno visibile=true
-- =========================================================
SELECT is(
    (
        SELECT COUNT(*)::INTEGER
          FROM ui.lista_preset_colonna lpc
          JOIN ui.lista_preset lp ON lp.id = lpc.preset_id
          JOIN ui.lista_definizione ld ON ld.id = lp.lista_id
         WHERE ld.codice    = 'anagrafiche.fornitori'
           AND lp.codice    = 'fornitori_default'
           AND lpc.visibile = TRUE
    ),
    8,
    '10. Tutte le 8 colonne del preset hanno visibile=true'
);

-- =========================================================
-- 11. Colonna codice fissata nel preset (identificatore)
-- =========================================================
SELECT ok(
    (
        SELECT lpc.fissata
          FROM ui.lista_preset_colonna lpc
          JOIN ui.lista_colonna lc ON lc.id = lpc.colonna_id
          JOIN ui.lista_preset lp ON lp.id = lpc.preset_id
          JOIN ui.lista_definizione ld ON ld.id = lp.lista_id
         WHERE ld.codice = 'anagrafiche.fornitori'
           AND lp.codice = 'fornitori_default'
           AND lc.codice = 'codice'
    ),
    '11. Colonna codice: fissata=true nel preset fornitori_default'
);

-- =========================================================
-- 12. Il preset mostra id_fiscale (CF/PIVA unificato), NON codice_fiscale
--     Verifica fix migration 20260524-12: riga stale codice_fiscale rimossa.
-- =========================================================
SELECT ok(
    EXISTS (
        SELECT 1
          FROM ui.lista_preset_colonna lpc
          JOIN ui.lista_colonna lc    ON lc.id = lpc.colonna_id
          JOIN ui.lista_preset lp     ON lp.id = lpc.preset_id
          JOIN ui.lista_definizione ld ON ld.id = lp.lista_id
         WHERE ld.codice = 'anagrafiche.fornitori'
           AND lp.codice = 'fornitori_default'
           AND lc.codice = 'id_fiscale'
    )
    AND NOT EXISTS (
        SELECT 1
          FROM ui.lista_preset_colonna lpc
          JOIN ui.lista_colonna lc    ON lc.id = lpc.colonna_id
          JOIN ui.lista_preset lp     ON lp.id = lpc.preset_id
          JOIN ui.lista_definizione ld ON ld.id = lp.lista_id
         WHERE ld.codice = 'anagrafiche.fornitori'
           AND lp.codice = 'fornitori_default'
           AND lc.codice = 'codice_fiscale'
    ),
    '12. Preset fornitori_default: colonna id_fiscale presente, codice_fiscale assente (fix 20260524-12)'
);

-- =========================================================
-- 13. I doppioni del soggetto non sono nel catalogo (20261121-01)
--     Ne' accesi ne' spenti: una riga spenta col campo_sorgente su una
--     colonna che la vista perde (giro B) renderebbe il CSV irriscrivibile.
-- =========================================================
SELECT is(
    (
        SELECT COALESCE(array_agg(lc.codice::text ORDER BY lc.codice), '{}'::text[])
          FROM ui.lista_colonna lc
          JOIN ui.lista_definizione ld ON ld.id = lc.lista_id
         WHERE ld.codice = 'anagrafiche.fornitori'
           AND lc.codice IN ('pec_email', 'canale_fe', 'split_payment')
    ),
    '{}'::text[],
    '13. Catalogo fornitori: pec_email, canale_fe e split_payment assenti, anche spente'
);

-- =========================================================
-- 14. La colonna regime_fiscale legge il codice RF (20261121-03/-05)
--     Il codice della colonna resta (preferenze e chiave i18n lo nominano),
--     cambia il campo, che segue la colonna rinominata.
-- =========================================================
SELECT is(
    (
        SELECT lc.campo_sorgente::text
          FROM ui.lista_colonna lc
          JOIN ui.lista_definizione ld ON ld.id = lc.lista_id
         WHERE ld.codice = 'anagrafiche.fornitori'
           AND lc.codice = 'regime_fiscale'
    ),
    'regime_fiscale_rf',
    '14. Colonna regime_fiscale: campo_sorgente = regime_fiscale_rf'
);

-- =========================================================
-- 15. Il bollino multi-emittente, con l'azienda a video nel preset
-- =========================================================
SELECT is(
    (
        SELECT format('%s|%s|%s', ld.multi_emittente, lc.campo_sorgente, lpc.visibile)
          FROM ui.lista_definizione ld
          JOIN ui.lista_colonna lc ON lc.lista_id = ld.id AND lc.codice = 'emittente_fiscale' AND lc.attivo
          JOIN ui.lista_preset lp ON lp.lista_id = ld.id AND lp.codice = 'fornitori_default'
          JOIN ui.lista_preset_colonna lpc ON lpc.preset_id = lp.id AND lpc.colonna_id = lc.id
         WHERE ld.codice = 'anagrafiche.fornitori'
    ),
    't|emittente_ragione_sociale|t',
    '15. Lista fornitori: bollino multi-emittente, e l''azienda visibile nel preset'
);

SELECT * FROM finish();
ROLLBACK;
