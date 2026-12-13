-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: dbops.fn_pgtap_crea_soggetto_pg — il soggetto PG della fixture nasce dalle madri
-- Riferimento: brief-db-revisione-dbops D63 (giro 8, blocco 8b); changeSet
--   20261108-46. Il soggetto di un altro stato: brief-db-accessi-area-clienti-residui,
--   R-RS-1; changeSet 20261212-06.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - testata, contatto di default e dati societari li scrive la madre
--     anagrafiche.fn_crea_soggetto_pg: il contatto ha il nominativo e l'email
--     che scrive la madre, non una forma della fixture;
--   - gli indirizzi li scrive la madre anagrafiche.fn_crea_indirizzi_soggetto:
--     ogni tipo obbligatorio della matrice ha la sua riga;
--   - una natura senza tipi obbligatori nasce senza indirizzi (il guard non ne
--     pretende): il caso si COSTRUISCE togliendo l'obbligo alla matrice della
--     natura dentro la transazione, perche' il seed non ne ha una;
--   - al ritorno i vincoli sono IMMEDIATE e il soggetto e' completo;
--   - in un altro stato la forma giuridica e' una di quello stato: una natura
--     che ammette i dati societari facoltativi nasce senza, dove lo stato non ha
--     una forma per lei; una che li pretende li' non si costruisce, e la fixture
--     lo dice con un errore suo. San Marino non ha forme giuridiche per le
--     nature della configurazione (le forme del seed sono italiane): e' la
--     premessa dei test 5 e 6, la stessa del padre estero di
--     vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1.
--
-- Elenco test (plan 6):
--   1) il contatto di default e' quello della madre (nominativo = ragione sociale)
--   2) ogni tipo obbligatorio della matrice ha il suo indirizzo
--   3) i dati societari ci sono, per una natura che li pretende (REQUIRED)
--   4) natura senza tipi obbligatori: nessun indirizzo
--   5) in un altro stato, natura coi dati societari facoltativi: nasce, nello
--      stato, senza dati societari e con gli indirizzi obbligatori
--   6) in un altro stato, natura che li pretende: l'errore della fixture
-- ------------------------------------------------------------

BEGIN;
-- Contesto applicativo (preambolo, guardrail_pgtap_preambolo).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(6);

-- La natura del default (3, PG con i dati societari obbligatori).
CREATE TEMP TABLE t_spg AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Soggetto PG madri pgTAP') AS id;

-- Il soggetto di San Marino, natura 4 (dati societari facoltativi). Si costruisce
--   qui, prima che il test 4 tolga gli obblighi alla matrice della natura 4.
CREATE TEMP TABLE t_spg_estero AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Soggetto PG estero pgTAP', 4,
                                       (SELECT st.id FROM config.stati st WHERE st.codice_iso2 = 'SM')) AS id;

SELECT is(
    (SELECT string_agg(format('%s|%s|%s', c.nominativo, c.email, c.is_default), ',')
       FROM anagrafiche.contatti c
      WHERE c.soggetto_id = (SELECT id FROM t_spg)
        AND c.soggetto_ruolo_id IS NULL),
    -- format() rende il booleano come t/f.
    'Soggetto PG madri pgTAP|pgtap@example.com|t',
    '1) il contatto di default e'' quello della madre: nominativo = ragione sociale');

SELECT is(
    (SELECT count(*)::integer
       FROM anagrafiche.soggetti s
       JOIN config.tipi_soggetto_dettaglio_tipi_indirizzo m
         ON m.tipo_soggetto_dettaglio_id = s.tipo_soggetto_dettaglio_id
        AND m.attivo AND m.obbligatorio
      WHERE s.id = (SELECT id FROM t_spg)
        AND NOT EXISTS (SELECT 1 FROM anagrafiche.indirizzi_soggetti i
                         WHERE i.soggetto_id = s.id
                           AND i.tipo_indirizzo_id = m.tipo_indirizzo_id)),
    0,
    '2) ogni tipo obbligatorio della matrice ha il suo indirizzo');

SELECT ok(
    EXISTS (SELECT 1 FROM anagrafiche.dati_societari d
             WHERE d.soggetto_id = (SELECT id FROM t_spg)),
    '3) i dati societari ci sono: la natura li pretende');

-- 4) Il caso costruito: una natura PG senza tipi obbligatori. Si toglie
--   l'obbligo alla matrice della natura 4 (PG, dati societari facoltativi).
UPDATE config.tipi_soggetto_dettaglio_tipi_indirizzo
   SET obbligatorio = false
 WHERE tipo_soggetto_dettaglio_id = 4
   AND obbligatorio;

CREATE TEMP TABLE t_spg_senza AS
SELECT dbops.fn_pgtap_crea_soggetto_pg('Soggetto PG senza obbligatori pgTAP', 4) AS id;

SELECT is(
    (SELECT count(*)::integer FROM anagrafiche.indirizzi_soggetti i
      WHERE i.soggetto_id = (SELECT id FROM t_spg_senza)),
    0,
    '4) natura senza tipi obbligatori: il soggetto nasce senza indirizzi (nessun ripiego)');

-- 5-6) Un altro stato.
SELECT is(
    (SELECT format('%s|%s|%s',
                   st.codice_iso2,
                   EXISTS (SELECT 1 FROM anagrafiche.dati_societari d WHERE d.soggetto_id = s.id),
                   -- ha i suoi indirizzi, nella forma dello stato: il conteggio per
                   -- tipo non si rifa' qui, il test 4 ha cambiato la matrice dopo
                   (SELECT count(*) FROM anagrafiche.indirizzi_soggetti i WHERE i.soggetto_id = s.id) > 0)
       FROM anagrafiche.soggetti s
       JOIN config.stati st ON st.id = s.stato_id
      WHERE s.id = (SELECT id FROM t_spg_estero)),
    -- format() rende il booleano come t/f.
    'SM|f|t',
    '5) in un altro stato, natura coi dati societari facoltativi: nasce nello stato, senza dati societari, con gli indirizzi');

SELECT throws_like(
    $$SELECT dbops.fn_pgtap_crea_soggetto_pg('Soggetto PG estero REQUIRED pgTAP', 3,
                                             (SELECT st.id FROM config.stati st WHERE st.codice_iso2 = 'SM'))$$,
    '%natura 3 pretende i dati societari, e lo stato SM non ha una forma giuridica%',
    '6) in un altro stato, natura che pretende i dati societari: l''errore della fixture, che nomina la via');

SELECT * FROM finish();
ROLLBACK;
