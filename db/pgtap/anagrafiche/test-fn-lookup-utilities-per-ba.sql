-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: anagrafiche.fn_lookup_utilities_per_ba
--       Le utility proponibili per un billing account: quelle che l'azienda
--       del BA gestisce, ammesse per l'emittente fiscale e per il ruolo del
--       soggetto (la regola e' di anagrafiche.fn_utilities_emittente, D-U-2).
--
-- Elenco test (plan 7):
--  1) p_billing_account_id NULL -> throws E_PARAMETRO_INVALIDO
--  2) p_billing_account_id <= 0 -> throws E_PARAMETRO_INVALIDO
--  3) p_ruolo_codice_soggetto NULL -> throws E_PARAMETRO_INVALIDO
--  4) il BA di un'azienda che gestisce ogni utility ammessa: escono
--     esattamente le utility che la matrice config.utilities_tipi_ruolo
--     ammette oggi per l'emittente fiscale e per il ruolo CL
--  5) is_personalizzata_per_ef: vera solo per l'utility la cui riga
--     dell'azienda porta un parametro d'importo
--  6) anti-regressione: rinominare il `codice` (mutabile) dei ruoli CL/EF non
--     cambia la risposta (i ruoli si risolvono per codice_interno)
--  7) le utility che l'azienda smette di gestire non si propongono piu': resta
--     solo quella del BA (che non si puo' lasciare finche' il BA la usa)
--
-- ⭐ Il caso si COSTRUISCE (2026-12-01, brief-db-revisione-anagrafiche §32,
--   da §24.8): fino a quel giorno i casi 3-7 pescavano «un BA qualunque con un
--   emittente» con LIMIT 1 dal database di sviluppo, e i casi 6-7 passavano
--   in silenzio se non lo trovavano. Ora il mondo lo fabbrica
--   dbops.fn_pgtap_crea_mondo_cliente: un'azienda nuova
--   (dbops.fn_pgtap_crea_emittente gestisce ogni utility che la matrice ammette
--   per l'emittente, con righe senza parametri) e un cliente legato a lei.
--   L'atteso dei casi 4, 6 e 7 si legge dalla matrice, non dalla funzione
--   esaminata ne' dal suo building block.
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre dbops.fn_pgtap_crea_mondo_cliente.
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
--   Un trigger DEFERRABLE INITIALLY DEFERRED scatta al COMMIT, e qui il COMMIT
--   non arriva mai (si chiude in ROLLBACK): sarebbero saltati in silenzio, e il
--   file sarebbe verde per sottrazione. IMMEDIATE li riporta a scattare a fine
--   di ogni istruzione. In testa e non in coda: in coda scatterebbero dopo il
--   cleanup, su righe ormai cancellate.
--   Brief: brief-db-pgtap-runner-rls-baseline §19.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

-- ============================================================
-- Il mondo: azienda nuova, operatore, contesto, cliente legato all'azienda
-- ============================================================
CREATE TEMP TABLE _t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('lookup utilities per ba');

-- L'atteso: le utility che la matrice ammette oggi sia per l'emittente
-- fiscale sia per il ruolo CL. L'azienda nuova le gestisce tutte.
CREATE TEMP TABLE _t_attese AS
SELECT u.id::bigint AS utility_id
  FROM config.utilities u
 WHERE EXISTS (
           SELECT 1
             FROM config.utilities_tipi_ruolo m
             JOIN config.tipi_ruoli t ON t.id = m.tipo_ruolo_id
            WHERE m.utility_id = u.id
              AND t.codice_interno = 'EF'
              AND m.attivo IS TRUE
              AND (m.valido_dal IS NULL OR m.valido_dal <= script.fn_data_operativa())
              AND (m.valido_al  IS NULL OR m.valido_al  >= script.fn_data_operativa()))
   AND EXISTS (
           SELECT 1
             FROM config.utilities_tipi_ruolo m
             JOIN config.tipi_ruoli t ON t.id = m.tipo_ruolo_id
            WHERE m.utility_id = u.id
              AND t.codice_interno = 'CL'
              AND m.attivo IS TRUE
              AND (m.valido_dal IS NULL OR m.valido_dal <= script.fn_data_operativa())
              AND (m.valido_al  IS NULL OR m.valido_al  >= script.fn_data_operativa()));

-- ============================================================
-- 1) p_billing_account_id NULL -> throws
-- ============================================================
SELECT throws_like(
    $$ SELECT * FROM anagrafiche.fn_lookup_utilities_per_ba(NULL, 'CL') $$,
    '%p_billing_account_id%',
    'fn_lookup_utilities_per_ba(NULL, ''CL'') -> throws parametro invalido'
);

-- ============================================================
-- 2) p_billing_account_id <= 0 -> throws
-- ============================================================
SELECT throws_like(
    $$ SELECT * FROM anagrafiche.fn_lookup_utilities_per_ba(-1, 'CL') $$,
    '%p_billing_account_id%',
    'fn_lookup_utilities_per_ba(-1, ''CL'') -> throws parametro invalido'
);

-- ============================================================
-- 3) p_ruolo_codice_soggetto NULL -> throws (sul BA del mondo, che supera
--    il primo guard)
-- ============================================================
SELECT throws_like(
    format($$ SELECT * FROM anagrafiche.fn_lookup_utilities_per_ba(%s, NULL) $$,
           (SELECT billing_account_id FROM _t_mondo)),
    '%p_ruolo_codice_soggetto%',
    'fn_lookup_utilities_per_ba(BA, NULL) -> throws parametro invalido'
);

-- ============================================================
-- 4) Le utility proposte sono esattamente quelle ammesse per EF e CL
-- ============================================================
SELECT set_eq(
    format($$ SELECT utility_id FROM anagrafiche.fn_lookup_utilities_per_ba(%s, 'CL') $$,
           (SELECT billing_account_id FROM _t_mondo)),
    $$ SELECT utility_id FROM _t_attese $$,
    '4. il BA di un''azienda che gestisce ogni utility ammessa: escono quelle ammesse per EF e per CL'
);

-- ============================================================
-- 5) is_personalizzata_per_ef: la riga dell'utility del BA prende un
--    parametro d'importo (i decimali), le altre restano senza
-- ============================================================
UPDATE anagrafiche.emittenti_fiscali_utilities efu
   SET arrotondamento_importi_dec = 2
  FROM _t_mondo m
 WHERE efu.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id
   AND efu.utility_id = m.utility_id;

SELECT set_eq(
    format($$ SELECT utility_id FROM anagrafiche.fn_lookup_utilities_per_ba(%s, 'CL')
               WHERE is_personalizzata_per_ef $$,
           (SELECT billing_account_id FROM _t_mondo)),
    $$ SELECT utility_id::bigint FROM _t_mondo $$,
    '5. is_personalizzata_per_ef: vera solo per l''utility la cui riga porta un parametro'
);

-- ============================================================
-- 6) Anti-regressione: rename del `codice` (mutabile) dei ruoli CL/EF
--    -> la risposta non cambia (codice_interno, immutabile).
-- ============================================================
-- codice e' varchar(10) (EMITT_FISC e' gia' 10 char): si SOSTITUISCE con un
-- valore corto e distinto (non si appende), comunque != codice_interno.
UPDATE config.tipi_ruoli
   SET codice = 'REN' || id::text
 WHERE codice_interno IN ('CL', 'EF');

SELECT set_eq(
    format($$ SELECT utility_id FROM anagrafiche.fn_lookup_utilities_per_ba(%s, 'CL') $$,
           (SELECT billing_account_id FROM _t_mondo)),
    $$ SELECT utility_id FROM _t_attese $$,
    '6. anti-regressione: rename codice ruoli CL/EF -> la risposta non cambia (codice_interno)'
);

-- ============================================================
-- 7) Un'utility che l'azienda smette di gestire non si propone (D-U-2):
--    la riga presente vuol dire «la gestisce», e si cancella. L'azienda
--    smette di gestire tutte le utility tranne quella del BA: quella non si
--    puo' lasciare (fk_emittenti_fiscali_ba_utility_gestita, il BA la usa).
--    Le cancellate sono le altre ammesse per EF e CL: col seed della
--    matrice, quattro.
-- ============================================================
DELETE FROM anagrafiche.emittenti_fiscali_utilities efu
 USING _t_mondo m
 WHERE efu.emittente_soggetto_ruolo_id = m.emittente_soggetto_ruolo_id
   AND efu.utility_id <> m.utility_id;

SELECT set_eq(
    format($$ SELECT utility_id FROM anagrafiche.fn_lookup_utilities_per_ba(%s, 'CL') $$,
           (SELECT billing_account_id FROM _t_mondo)),
    $$ SELECT utility_id::bigint FROM _t_mondo $$,
    '7. le utility che l''azienda smette di gestire non si propongono piu'': resta quella del BA'
);

SELECT * FROM finish();
ROLLBACK;
