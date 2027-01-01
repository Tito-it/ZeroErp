-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: dbops.fn_pgtap_fattura_inviata — la fixture che rende inviata una
--   fattura, per i test che la leggono con la veste del cliente
-- Riferimento: brief-area-clienti-fatture-e-saldi §10.5; changeSet 20261230-32.
--
-- Semantica attesa (il contratto, non l'implementazione):
--   - dopo la chiamata la fattura e' inviata (vendite.fn_fattura_inviata_sdi)
--     ed e' fra quelle che il cliente legge
--     (script.fn_scope_fattura_letta_dal_cliente);
--   - se non aveva il numero lo prende, con l'anno della sua data; se lo aveva
--     lo tiene;
--   - un tentativo da inviare diventa inviato (non se ne apre un secondo);
--     senza tentativi, o con l'ultimo in un altro stato, se ne apre uno nuovo
--     col numero successivo;
--   - una fattura che non esiste solleva, col nome della fixture.
--
-- Elenco test (plan 7):
--   1) la funzione esiste, con la sua firma
--   2) prima della chiamata la fattura della fixture non e' inviata, e il
--      cliente non la legge
--   3) senza numero e senza tentativi: prende il numero e l'anno, e rende il numero
--   4) ed e' inviata, letta dal cliente, con un tentativo solo
--   5) un tentativo da inviare diventa inviato: resta uno
--   6) la seconda chiamata tiene il numero e apre il tentativo successivo
--   7) ⛔ una fattura che non esiste: solleva
-- ------------------------------------------------------------

BEGIN;
-- Contesto applicativo (preambolo, guardrail_pgtap_preambolo).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- ⚠️ Vincoli DIFFERITI: senza questa riga il test smetterebbe di verificarli.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(7);

SELECT has_function('dbops', 'fn_pgtap_fattura_inviata', ARRAY['bigint'],
    '1) dbops.fn_pgtap_fattura_inviata(fattura) esiste');

-- Due fatture dello stesso mondo: la prima senza tentativi, la seconda con un
-- tentativo da inviare.
CREATE TEMP TABLE _f AS
SELECT 1 AS nr, f.fattura_id, f.billing_account_id, NULL::bigint AS numero_reso
  FROM dbops.fn_pgtap_crea_fattura('PGTAP-FATT-INVIATA') f;

INSERT INTO _f
SELECT 2, f.fattura_id, f.billing_account_id, NULL
  FROM dbops.fn_pgtap_crea_fattura('PGTAP-FATT-INVIATA',
           p_billing_account_id => (SELECT billing_account_id FROM _f)) f;

INSERT INTO vendite.fatture_sdi (fattura_id, stato_sdi_id)
SELECT f.fattura_id, (SELECT s.id FROM config.stati_sdi s WHERE s.codice_interno = 'DA_INVIARE')
  FROM _f f WHERE f.nr = 2;

CREATE FUNCTION pg_temp.stato(p_nr int) RETURNS text LANGUAGE sql AS $$
    SELECT format('inviata=%s letta=%s numerata=%s tentativi=%s',
                  vendite.fn_fattura_inviata_sdi(f.id),
                  script.fn_scope_fattura_letta_dal_cliente(f.id),
                  f.numero IS NOT NULL AND f.anno = EXTRACT(YEAR FROM f.data)::int,
                  (SELECT count(*) FROM vendite.fatture_sdi t WHERE t.fattura_id = f.id))
      FROM vendite.fatture f
     WHERE f.id = (SELECT x.fattura_id FROM _f x WHERE x.nr = p_nr)
$$;

SELECT is(pg_temp.stato(1), 'inviata=f letta=f numerata=f tentativi=0',
    '2) prima della chiamata la fattura non e'' inviata, e il cliente non la legge');

UPDATE _f SET numero_reso = dbops.fn_pgtap_fattura_inviata(fattura_id) WHERE nr = 1;

SELECT is(
    (SELECT x.numero_reso FROM _f x WHERE x.nr = 1),
    (SELECT f.numero::bigint FROM vendite.fatture f WHERE f.id = (SELECT x.fattura_id FROM _f x WHERE x.nr = 1)),
    '3) senza numero: lo prende, e la fixture rende il numero della fattura');

SELECT is(pg_temp.stato(1), 'inviata=t letta=t numerata=t tentativi=1',
    '4) ed e'' inviata, letta dal cliente, con un tentativo solo');

UPDATE _f SET numero_reso = dbops.fn_pgtap_fattura_inviata(fattura_id) WHERE nr = 2;

SELECT is(pg_temp.stato(2), 'inviata=t letta=t numerata=t tentativi=1',
    '5) un tentativo da inviare diventa inviato: resta uno');

SELECT is(
    (SELECT dbops.fn_pgtap_fattura_inviata(x.fattura_id)::bigint = x.numero_reso FROM _f x WHERE x.nr = 1)::text
    || ' / ' || pg_temp.stato(1),
    'true / inviata=t letta=t numerata=t tentativi=2',
    '6) la seconda chiamata tiene il numero e apre il tentativo successivo');

SELECT throws_like(
    $$SELECT dbops.fn_pgtap_fattura_inviata(-1)$$,
    'fn_pgtap_fattura_inviata: la fattura -1 non esiste',
    '7) una fattura che non esiste: solleva');

SELECT * FROM finish();
ROLLBACK;
