-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: script.fn_scope_email_ambito_perimetro — la regola dell'ambito delle
--   email, con chi guarda gia' calcolato dalla policy — e i due predicati che
--   le stanno accanto: script.fn_scope_email_azienda_scelta e
--   script.fn_scope_email_consulta_perimetro.
--
-- ⭐ La funzione e' PURA: non legge tabelle, quindi la regola si prova con i
--   valori, ramo per ramo e nei due versi, senza fixture. Gli argomenti:
--   (super_admin, uo di chi guarda, processo, perimetro emittenti, utente,
--    ambito, emittente della mail, reparto della mail, autore della mail).
--   Il perimetro segue la convenzione dell'operatore: NULL = tutti.
-- ⭐ Le PERSONE guardano la posta d'azienda dentro UN'azienda: un perimetro di
--   una sola azienda, che e' quella della mail. Il processo d'invio non
--   sceglie: gli basta l'azienda nel suo perimetro.
--
-- Indice test (plan 24):
--    1. SISTEMA: super admin -> vede
--    2. SISTEMA: il processo -> vede
--    3. ⛔ SISTEMA: ne' l'uno ne' l'altro -> no, anche se autore e reparto coincidono
--    4. REPARTO: stesso reparto, dentro l'azienda scelta -> vede
--    5. ⛔ REPARTO: stesso reparto ma un'altra azienda -> no
--    6. ⛔ REPARTO: altro reparto -> no
--    7. ⛔ REPARTO: chi guarda senza reparto (NULL) -> no (fail-closed)
--    8. REPARTO: super admin dentro l'azienda scelta -> vede, di ogni reparto
--    9. OPERATORE: l'autore, dentro l'azienda scelta -> vede
--   10. ⛔ OPERATORE: l'autore, un'altra azienda -> no (l'azienda resta in AND)
--   11. ⛔ OPERATORE: non l'autore -> no
--   12. OPERATORE: il processo, emittente nel perimetro -> vede
--   13. ⛔ un ambito sconosciuto -> no
--   14. ⛔ ambito NULL -> false, non NULL
--   L'azienda scelta
--   15. ⛔ REPARTO: stesso reparto, perimetro di DUE aziende -> no
--   16. ⛔ OPERATORE: l'autore, perimetro di due aziende -> no
--   17. ⛔ REPARTO e OPERATORE: super admin SENZA azienda scelta (perimetro tutti) -> no
--   18. REPARTO: il processo con due aziende nel perimetro -> vede (non sceglie)
--   19. fn_scope_email_azienda_scelta: una azienda ed e' quella -> si'
--   20. ⛔ ... tutti, nessuna, due, un'altra, mail senza azienda -> no
--   La lettura di chi consulta tutte le mail
--   21. con l'azione, REPARTO e OPERATORE dell'azienda scelta -> legge
--   22. ⛔ con l'azione, SISTEMA -> no
--   23. ⛔ con l'azione, un'altra azienda o nessuna scelta -> no
--   24. ⛔ senza l'azione (false o NULL) -> no
-- BEGIN; + rollback a fine file.
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: il test gira come gira l'applicazione (OPERATORE + RLS).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(24);

-- Chi guarda: utente 7, reparto 3, azienda scelta 10 (perimetro {10}); il
--   processo ha il perimetro {10, 11}.
-- La mail: emittente 10 (dentro) o 99 (fuori), reparto 3 o 4, autore 7 o 8.

-- SISTEMA
SELECT is(script.fn_scope_email_ambito_perimetro(true,  3, false, ARRAY[10, 11]::bigint[], 7, 'SISTEMA', 10, 3, 7), true,
          '1. SISTEMA: il super admin vede');
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, true,  ARRAY[10, 11]::bigint[], 7, 'SISTEMA', 10, 3, 7), true,
          '2. SISTEMA: il processo vede');
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10]::bigint[], 7, 'SISTEMA', 10, 3, 7), false,
          '3. SISTEMA: ne'' super admin ne'' processo: no, anche da autore e dello stesso reparto');

-- REPARTO
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10]::bigint[], 7, 'REPARTO', 10, 3, 8), true,
          '4. REPARTO: stesso reparto, dentro l''azienda scelta: vede');
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10]::bigint[], 7, 'REPARTO', 99, 3, 8), false,
          '5. REPARTO: stesso reparto ma un''altra azienda: no');
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10]::bigint[], 7, 'REPARTO', 10, 4, 7), false,
          '6. REPARTO: altro reparto: no, anche da autore');
SELECT is(script.fn_scope_email_ambito_perimetro(false, NULL, false, ARRAY[10]::bigint[], 7, 'REPARTO', 10, 3, 8), false,
          '7. REPARTO: chi guarda senza reparto: no (fail-closed)');
SELECT is(script.fn_scope_email_ambito_perimetro(true,  NULL, false, ARRAY[99]::bigint[], 7, 'REPARTO', 99, 4, 8), true,
          '8. REPARTO: super admin dentro l''azienda scelta: vede, di ogni reparto');

-- OPERATORE
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10]::bigint[], 7, 'OPERATORE', 10, 4, 7), true,
          '9. OPERATORE: l''autore, dentro l''azienda scelta: vede');
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10]::bigint[], 7, 'OPERATORE', 99, 4, 7), false,
          '10. OPERATORE: l''autore ma un''altra azienda: no');
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10]::bigint[], 7, 'OPERATORE', 10, 3, 8), false,
          '11. OPERATORE: non l''autore, anche dello stesso reparto: no');
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, true,  ARRAY[10, 11]::bigint[], 7, 'OPERATORE', 10, 4, 8), true,
          '12. OPERATORE: il processo, emittente nel perimetro: vede');

-- Bordi
SELECT is(script.fn_scope_email_ambito_perimetro(true,  3, true,  NULL::bigint[], 7, 'ALTRO', 10, 3, 7), false,
          '13. un ambito sconosciuto: no, anche per il super admin');
SELECT is(script.fn_scope_email_ambito_perimetro(true,  3, true,  NULL::bigint[], 7, NULL, 10, 3, 7), false,
          '14. ambito NULL: false, non NULL');

-- L'azienda scelta
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10, 11]::bigint[], 7, 'REPARTO', 10, 3, 8), false,
          '15. REPARTO: stesso reparto, perimetro di due aziende: no');
SELECT is(script.fn_scope_email_ambito_perimetro(false, 3, false, ARRAY[10, 11]::bigint[], 7, 'OPERATORE', 10, 4, 7), false,
          '16. OPERATORE: l''autore, perimetro di due aziende: no');
SELECT is(
    ARRAY[script.fn_scope_email_ambito_perimetro(true, 3, false, NULL::bigint[], 7, 'REPARTO',   10, 3, 7),
          script.fn_scope_email_ambito_perimetro(true, 3, false, NULL::bigint[], 7, 'OPERATORE', 10, 3, 7)],
    ARRAY[false, false],
    '17. REPARTO e OPERATORE: il super admin senza azienda scelta: no, anche da autore e dello stesso reparto');
SELECT is(script.fn_scope_email_ambito_perimetro(false, NULL, true, ARRAY[10, 11]::bigint[], 7, 'REPARTO', 11, 4, 8), true,
          '18. REPARTO: il processo con due aziende nel perimetro: vede, non sceglie');

SELECT is(script.fn_scope_email_azienda_scelta(ARRAY[10]::bigint[], 10), true,
          '19. azienda scelta: un perimetro di una azienda, che e'' quella della mail');
SELECT is(
    ARRAY[script.fn_scope_email_azienda_scelta(NULL::bigint[], 10),
          script.fn_scope_email_azienda_scelta('{}'::bigint[], 10),
          script.fn_scope_email_azienda_scelta(ARRAY[10, 11]::bigint[], 10),
          script.fn_scope_email_azienda_scelta(ARRAY[11]::bigint[], 10),
          script.fn_scope_email_azienda_scelta(ARRAY[10]::bigint[], NULL)],
    ARRAY[false, false, false, false, false],
    '20. azienda scelta: tutti, nessuna, due, un''altra, mail senza azienda: no, e mai NULL');

-- La lettura di chi consulta tutte le mail
SELECT is(
    ARRAY[script.fn_scope_email_consulta_perimetro(true, ARRAY[10]::bigint[], 'REPARTO',   10),
          script.fn_scope_email_consulta_perimetro(true, ARRAY[10]::bigint[], 'OPERATORE', 10)],
    ARRAY[true, true],
    '21. consulta tutte: con l''azione legge REPARTO e OPERATORE dell''azienda scelta');
SELECT is(script.fn_scope_email_consulta_perimetro(true, ARRAY[10]::bigint[], 'SISTEMA', 10), false,
          '22. consulta tutte: le mail di sistema restano fuori');
SELECT is(
    ARRAY[script.fn_scope_email_consulta_perimetro(true, ARRAY[11]::bigint[],     'REPARTO', 10),
          script.fn_scope_email_consulta_perimetro(true, NULL::bigint[],          'REPARTO', 10),
          script.fn_scope_email_consulta_perimetro(true, ARRAY[10, 11]::bigint[], 'REPARTO', 10)],
    ARRAY[false, false, false],
    '23. consulta tutte: un''altra azienda, o nessuna azienda scelta: no');
SELECT is(
    ARRAY[script.fn_scope_email_consulta_perimetro(false, ARRAY[10]::bigint[], 'REPARTO', 10),
          script.fn_scope_email_consulta_perimetro(NULL,  ARRAY[10]::bigint[], 'REPARTO', 10)],
    ARRAY[false, false],
    '24. consulta tutte: senza l''azione, no, e mai NULL');

SELECT * FROM finish();
ROLLBACK;
