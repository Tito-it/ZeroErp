-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Un rifiuto che rimanda a un amministratore dice su quale oggetto e' avvenuto
--   20261227-49 … -53. Brief: brief-db-richiesta-all-amministratore §7.3, passo 5.
--
-- ⭐ L'INSIEME SI DERIVA. Il pulsante «Chiedi all'amministratore» legge l'oggetto
--   dal bersaglio dell'errore: chi solleva un motivo passato da
--   script.fn_motivo_fuori_perimetro, da se' o da una check che lo chiama, deve
--   portarlo. Un guard nuovo senza bersaglio fa rosso il test 2 da solo.
--   Le check non sollevano: le trova il test 1, e da loro si arriva a chi solleva.
--
--   1  la derivazione vede: le check che passano dalla sede unica ci sono
--   2  ogni funzione che solleva quei motivi porta un bersaglio
--   3  il caso: lo spegnimento di un soggetto cliente di un'altra azienda, a un
--      operatore, da' il codice generico
--   4  col soggetto come bersaglio, e solo lui
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

-- Un cliente di un'altra azienda, e l'operatore di questa.
CREATE TEMP TABLE _altra AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('altra');
CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az));
END $ctx$;

SELECT plan(4);

CREATE TEMP TABLE _fn AS
SELECT p.oid, n.nspname || '.' || p.proname AS nome, p.prosrc,
       p.prosrc ~ 'fn_motivo_fuori_perimetro\('                       AS passa,
       p.prosrc ~ 'fn_(raise_primo_motivo_se_presente|log_and_raise_error)\(' AS solleva
  FROM pg_proc p
  JOIN pg_namespace n ON n.oid = p.pronamespace
 WHERE n.nspname IN ('anagrafiche', 'catalogo', 'script', 'vendite', 'magazzino', 'acquisti', 'pagamenti', 'config')
   AND p.prokind = 'f'
   AND p.proname <> 'fn_motivo_fuori_perimetro';

-- Le check: passano dalla sede unica e rendono i motivi a chi le chiama.
CREATE TEMP TABLE _check AS
SELECT nome FROM _fn WHERE passa AND nome ~ '\.fn_check_';

SELECT cmp_ok((SELECT count(*)::int FROM _check), '>=', 3,
    '1. le check che passano dalla sede unica dei motivi si trovano nel catalogo');

SELECT is_empty(
    $$SELECT f.nome
        FROM _fn f
       WHERE f.solleva
         AND f.nome !~ '\.fn_check_'
         AND (f.passa OR EXISTS (SELECT 1 FROM _check c
                                  WHERE f.prosrc ~ ('fn_raise_primo_motivo_se_presente\(')
                                    AND strpos(f.prosrc, c.nome || '(') > 0))
         AND f.prosrc !~ '''bersaglio'''
       ORDER BY 1$$,
    '2. chi solleva un motivo fuori perimetro porta un bersaglio');

CREATE TEMP TABLE _esito (messaggio text, bersaglio text);
DO $caso$
DECLARE
    v_messaggio text;
    v_bersaglio text;
BEGIN
    UPDATE anagrafiche.soggetti s
       SET attivo = false
     WHERE s.id = (SELECT cliente_soggetto_id FROM _altra);
    INSERT INTO _esito VALUES ('PASSATA', NULL);
EXCEPTION WHEN raise_exception THEN
    GET STACKED DIAGNOSTICS v_messaggio = MESSAGE_TEXT, v_bersaglio = PG_DATATYPE_NAME;
    INSERT INTO _esito VALUES (v_messaggio, v_bersaglio);
END
$caso$;

SELECT is(
    (SELECT messaggio FROM _esito),
    (SELECT m.messaggio FROM config.messaggi_errore m
      WHERE m.codice = 'E_MODIFICA_RISERVATA_AMMINISTRATORE' AND m.lingua = 'it'),
    '3. a un operatore il rifiuto non dice che c''entra un''altra azienda');
SELECT is(
    (SELECT bersaglio FROM _esito),
    (SELECT 'SOGGETTO:' || cliente_soggetto_id FROM _altra),
    '4. il bersaglio e'' il soggetto che stava modificando, e solo lui');

SELECT * FROM finish();

ROLLBACK;
