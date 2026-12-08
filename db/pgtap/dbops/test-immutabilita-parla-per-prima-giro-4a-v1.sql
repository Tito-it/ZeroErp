-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: la porta della pubblicazione si apre con la GUC sull'id del modello E il
--   proprietario della tabella: dall'applicazione non si apre, nemmeno con la GUC giusta
--   (test-porta-pubblicazione-template-v1). Il caso che qui si prova, la chiusura a porta
--   aperta con un'altra colonna cambiata, sta solo dentro quella porta.
-- pgTAP test per Zero ERP
--
-- Test: l'immutabilita' parla per prima, giro 4a — la chiusura di una versione
--   pubblicata si confronta per complemento.
-- Brief: brief-db-immutabilita-parla-per-prima §11 (giro 4a, Q-G4-11)
-- ChangeSet: 20261207-18 (documenti.trgfn_template_documenti_versioni_protect_pubblicata,
--            regola 3 per complemento)
--
-- Elenco test (plan 3):
--  1) ⭐ a porta aperta la chiusura con il titolo cambiato e' rifiutata:
--     E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE. Il titolo non era
--     nell'elenco delle colonne ferme: col confronto per complemento lo e'
--     ogni colonna che la chiusura non cambia
--  2) a porta aperta la chiusura sola passa: le colonne d'automazione
--     (script.fn_colonne_fuori_confronto) restano fuori dal confronto
--  3) la versione e' OBSOLETA col suo titolo di prima
-- ⭐ Senza il -18 cadono tutti e tre (prova del 2026-12-08 sullo scratch: senza
--   0/3, con 3/0): l'1 passa e chiude la versione col titolo cambiato, e il 2 e
--   il 3 cadono a cascata. L'1 e' il caso che discrimina.
--
-- ⭐ GLI ALTRI CASI DEL GIRO 4a STANNO COI LORO DOMINI, dove le fixture ci sono
--   gia': ciascuno mette nella stessa scrittura la regola d'immutabilita' e una
--   di valore (chiave inesistente, transizione vietata), e risponde la prima.
--     anagrafiche/test-cliente-manuale-chiave-unica-v1 (18b): la data di
--       chiusura di un cliente chiuso
--     pratiche/test-workflow-definizioni-fase1 (5b-bis): l'intestazione di una
--       definizione pubblicata
--     vendite/test-promo-articoli-guard-data-driven-v1 (5b, 10b): i campi fermi
--       della promo scaduta o iniziata
--     pagamenti/test-sistemazione-annullo-riporto (7b): l'atto terminale
--     magazzino/test-capability-documenti-interni-v1 (3b): la porta POSTED prima
--       della matrice
--     anagrafiche/test-veste-revocata-v1 (2): la revoca dai verbi in a05, la
--       quaterna revocata in a10
--   I montaggi in a03 e a05 li presidia test-immutabilita-parla-per-prima-v1.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

-- pgtap-contesto: escluso — gira da proprietario (vedi pgtap-runner-motivo): il
--   modello e le sue versioni nascono per l'emittente della fixture.

SELECT plan(3);

-- ============================================================
-- Fixture: un modello dell'emittente della fixture, una versione pubblicata
-- ============================================================
CREATE TEMP TABLE _e ON COMMIT DROP AS
SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m;

CREATE TEMP TABLE _t ON COMMIT DROP AS
WITH ins AS (
    INSERT INTO documenti.template_documenti (
        tipo_documento_output_id, codice, codice_interno, descrizione,
        sorgente_tipo_id, context_builder_code, emittente_fiscale_id,
        is_default, attivo
    )
    SELECT (SELECT t.id FROM documenti.tipi_documento_output t WHERE t.codice_interno = 'PREVENTIVO'),
           'PGTAP-IM4A', 'PGTAP_IM4A', 'Modello per il complemento della chiusura',
           (SELECT s.id FROM config.sorgenti s WHERE s.codice_interno = 'PREVENTIVO'),
           'pgtap.builder', (SELECT emittente_fiscale_id FROM _e), false, true
    RETURNING id
)
SELECT id FROM ins;

-- ⚠️ In un'istruzione separata dal padre (guida pgTAP, «Padre e figlio»).
CREATE TEMP TABLE _v ON COMMIT DROP AS
WITH ins AS (
    INSERT INTO documenti.template_documenti_versioni (
        template_documento_id, versione, stato, titolo, html_template, render_engine_id,
        versione_contesto
    )
    SELECT (SELECT id FROM _t), 1, 'BOZZA', 'Titolo deliberato', '<p>v1</p>',
           (SELECT r.id FROM documenti.render_engine_documento r WHERE r.codice_interno = 'WEASYPRINT'),
           1
    RETURNING id
)
SELECT id FROM ins;

SELECT documenti.fn_pubblica_template_documento_versione(
    (SELECT id FROM _v), DATE '2026-01-01', 1, NULL);

-- La porta, come la apre il verbo: la GUC sull'id del modello, dal proprietario.
SELECT set_config('zeroerp.allow_template_versione_pubblicazione_override',
                  (SELECT id FROM _t)::text, true);

-- ============================================================
-- 1-3) La chiusura a porta aperta
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$UPDATE documenti.template_documenti_versioni
              SET stato = 'OBSOLETA', valido_al = script.fn_data_operativa() + 30,
                  titolo = 'Titolo di contrabbando'
            WHERE id = %s$q$,
        (SELECT id FROM _v))),
    'E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE',
    '1) a porta aperta la chiusura col titolo cambiato e'' rifiutata: si confronta per complemento');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$UPDATE documenti.template_documenti_versioni
              SET stato = 'OBSOLETA', valido_al = script.fn_data_operativa() + 30
            WHERE id = %s$q$,
        (SELECT id FROM _v))),
    NULL,
    '2) a porta aperta la chiusura sola passa: le colonne d''automazione restano fuori dal confronto');

SELECT is(
    (SELECT v.stato || ' | ' || v.titolo
       FROM documenti.template_documenti_versioni v
      WHERE v.id = (SELECT id FROM _v)),
    'OBSOLETA | Titolo deliberato',
    '3) la versione e'' OBSOLETA col titolo di prima');

SELECT set_config('zeroerp.allow_template_versione_pubblicazione_override', '', true);

SELECT * FROM finish();
ROLLBACK;
