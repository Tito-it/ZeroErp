-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: le funzioni interne di anagrafiche non le esegue l'applicazione.
-- Oggetti: le nove funzioni di anagrafiche in v_fn_riservate
--   (90_end/20261214-47): anagrafiche.fn_credenziale_di_altra_persona,
--   fn_guard_credenziale_stessa_persona, fn_guard_riuso_credenziale_confermato,
--   fn_guard_gestione_veste, fn_iscrizione_cliente_proposto,
--   fn_crea_indirizzi_operatore,
--   fn_check_ba_coppia_emittente_omogenea, fn_aziende_dei_conti_del_soggetto,
--   fn_get_storia_emittente_ba; la decima, fn_soggetto_ha_documento_fiscale, e'
--   ritirata (90_end/20261226-77); le controprove
--   anagrafiche.fn_utility_aperte_iscrizione (90_end/20261214-64),
--   anagrafiche.fn_check_decisione_iscrizione e le tre funzioni dei lucchetti
--   della catena.
-- Brief: brief-db-revisione-anagrafiche-fix §2 F8, §5 D1, D8 e D12, §7.6.
--
-- ⭐ Il censimento (§7.6): interne sono le funzioni che l'app raggiunge solo dai
--   verbi DEFINER o da madri gia' riservate. Le INVOKER, chiamate dall'app,
--   risponderebbero sotto la RLS; le due DEFINER leggono oltre la RLS.
-- ⭐ E' il pgTAP di postura delle tre sedi di linee-guida-sql §11.8 (il forward,
--   il loop 20260205-41, il provisioning): l'elenco 1-9 e' lo stesso.
-- ⭐ Controprove: fn_utility_aperte_iscrizione e' dell'app, perche' la legge per
--   nome il modulo d'iscrizione della porta: il catalogo non lo mostra (11);
--   fn_check_decisione_iscrizione resta dell'app, perche' la legge
--   anagrafiche.vw_iscrizioni_azioni, security_invoker (12); le tre funzioni dei
--   lucchetti restano dell'app per D8: non leggono tabelle (13).
-- ⭐ has_function_privilege interroga il ruolo nominato, non quello connesso:
--   il test dice lo stesso come app e come proprietario.
--
-- Elenco test (plan 13):
--   1-9)  la funzione non e' eseguibile da zeroerp_app ne' da PUBLIC
--   10)   fn_soggetto_ha_documento_fiscale e' ritirata
--   11)   controprova: fn_utility_aperte_iscrizione e' dell'app, non di PUBLIC
--   12)   controprova: fn_check_decisione_iscrizione e' dell'app, perche' la
--         legge una vista security_invoker
--   13)   controprova: le tre funzioni dei lucchetti della catena sono dell'app (D8)
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(13);

-- 'app|public' di una firma: t/f per ciascuno.
CREATE OR REPLACE FUNCTION pg_temp.eseguibile(p regprocedure) RETURNS text
LANGUAGE sql AS $$
    SELECT format('%s|%s', has_function_privilege('zeroerp_app', p, 'EXECUTE'),
                           has_function_privilege('public', p, 'EXECUTE'))
$$;

SELECT is(pg_temp.eseguibile('anagrafiche.fn_credenziale_di_altra_persona(integer, uuid, text)'),
          'f|f', '1) fn_credenziale_di_altra_persona: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_guard_credenziale_stessa_persona(integer, uuid, text, text, text)'),
          'f|f', '2) fn_guard_credenziale_stessa_persona: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_guard_riuso_credenziale_confermato(text, integer, integer, text)'),
          'f|f', '3) fn_guard_riuso_credenziale_confermato: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_guard_gestione_veste(integer, config.ruolo_applicativo, bigint)'),
          'f|f', '4) fn_guard_gestione_veste: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_iscrizione_cliente_proposto(bigint)'),
          'f|f', '5) fn_iscrizione_cliente_proposto: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_crea_indirizzi_operatore(uuid, jsonb, jsonb)'),
          'f|f', '6) fn_crea_indirizzi_operatore: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_check_ba_coppia_emittente_omogenea(bigint, bigint)'),
          'f|f', '7) fn_check_ba_coppia_emittente_omogenea: ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_aziende_dei_conti_del_soggetto(uuid)'),
          'f|f', '8) fn_aziende_dei_conti_del_soggetto (DEFINER): ne'' dell''app ne'' di PUBLIC');
SELECT is(pg_temp.eseguibile('anagrafiche.fn_get_storia_emittente_ba(bigint)'),
          'f|f', '9) fn_get_storia_emittente_ba (DEFINER): ne'' dell''app ne'' di PUBLIC');
SELECT hasnt_function('anagrafiche', 'fn_soggetto_ha_documento_fiscale',
          '10) fn_soggetto_ha_documento_fiscale e'' ritirata');

SELECT is(pg_temp.eseguibile('anagrafiche.fn_utility_aperte_iscrizione(bigint)'),
          't|f', '11) controprova: fn_utility_aperte_iscrizione e'' dell''app, la legge il modulo d''iscrizione');

SELECT is(
    (SELECT has_function_privilege('zeroerp_app', 'anagrafiche.fn_check_decisione_iscrizione(bigint)', 'EXECUTE')
        AND 'security_invoker=true' = ANY (c.reloptions)
       FROM pg_class c WHERE c.oid = 'anagrafiche.vw_iscrizioni_azioni'::regclass),
    true,
    '12) controprova: fn_check_decisione_iscrizione e'' dell''app, la legge una vista security_invoker');

SELECT is(
    pg_temp.eseguibile('anagrafiche.fn_chiave_lucchetto_catena_pdp(bigint)') || ' ' ||
    pg_temp.eseguibile('anagrafiche.fn_chiave_lucchetto_catena_chiave(bigint, integer, bigint)') || ' ' ||
    pg_temp.eseguibile('anagrafiche.fn_prendi_lucchetti_catena(bigint[])'),
    't|t t|t t|t',
    '13) controprova (D8): le tre funzioni dei lucchetti della catena restano dell''app');

SELECT * FROM finish();
ROLLBACK;
