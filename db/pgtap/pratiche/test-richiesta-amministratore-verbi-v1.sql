-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- I verbi della richiesta all'amministratore, e lo step riservato a un profilo
--   20261227-42 … -48. Brief: brief-db-richiesta-all-amministratore §7.3.
--
--   1-6   l'invio: pratica aperta dell'azienda di chi chiede, scadenza oggi,
--         uno step da eseguire, la richiesta com'e' stata scritta
--   7-8   la stessa richiesta riporta a quella aperta; un campo diverso no
--   9-12  i rifiuti dell'invio: oggetto sconosciuto, scadenza passata, nessun
--         utente, SUPER_ADMIN senza un'azienda scelta
--   13-14 lo step lo ha in carico solo un SUPER_ADMIN, anche assegnandolo
--   15-18 chi ha chiesto non chiude; esito e risposta obbligatori; un'altra
--         azienda scelta non la trova
--   19-22 la chiusura: esito, risposta, assegnatario, pratica chiusa da se'
--   23-24 una richiesta chiusa non si richiude e non si ritira
--   25-28 la risposta letta: non dal collega, non prima della risposta, e
--         ripeterla non sposta la data
--   29-33 il ritiro: non dal collega, non a lavorazione cominciata; step e
--         pratica annullati; dopo il ritiro si puo' chiedere di nuovo
--   34    il fork di un'edizione conserva il profilo richiesto
--   35-37 chi l'aveva in carico non e' piu' amministratore: un altro
--         SUPER_ADMIN chiude lo stesso
--   38    un flusso in carico a un operatore non passa a uno step riservato
--   39    una richiesta sospesa resta nella lettura dell'amministratore
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true);
CREATE TEMP TABLE _altra AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
CREATE TEMP TABLE _collega AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('collega', false);
DO $ctx$ BEGIN
    PERFORM dbops.fn_pgtap_sposta_scope_operatore(
        (SELECT auth_user_id FROM _collega), (SELECT emittente_fiscale_id FROM _az));
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az));
END $ctx$;

SELECT plan(39);

CREATE FUNCTION pg_temp.io() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.current_emittente_id', '', true);
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az));
END $$;
CREATE FUNCTION pg_temp.collega() RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.current_emittente_id', '', true);
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _collega));
END $$;
-- Il SUPER_ADMIN, con l'azienda scelta (NULL: nessuna).
CREATE FUNCTION pg_temp.sa(p_ef bigint) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.current_emittente_id', '', true);
    PERFORM dbops.fn_pgtap_entra_come_super_admin('richiesta');
    PERFORM set_config('app.current_emittente_id', coalesce(p_ef::text, ''), true);
END $$;
-- Una richiesta su una chiave, e il suo id.
CREATE FUNCTION pg_temp.invia(p_chiave text) RETURNS bigint LANGUAGE sql AS $$
    SELECT pratica_id FROM pratiche.fn_invia_richiesta_amministratore(
        'SOGGETTO', p_chiave, 'E_MODIFICA_RISERVATA_AMMINISTRATORE', 'natura',
        '{"natura": "PRIVATO"}'::jsonb, ' Serve per la fattura ') $$;

-- ============================================================
-- L'invio
-- ============================================================
CREATE TEMP TABLE _r AS SELECT pg_temp.invia('chiave-1') AS pratica_id;

SELECT results_eq(
    $$SELECT aperta, emittente_fiscale_id, richiedente_auth_user_id
        FROM pratiche.vw_richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)$$,
    $$SELECT true, emittente_fiscale_id, auth_user_id FROM _az$$,
    '1. la richiesta nasce aperta, dell''azienda e a nome di chi chiede');
SELECT is(
    (SELECT data_scadenza FROM pratiche.vw_richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)),
    script.fn_data_operativa(), '2. senza una data, scade oggi');
SELECT is(
    (SELECT stato_flusso || ' ' || ritirabile FROM pratiche.vw_richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)),
    'DA_ESEGUIRE true', '3. con lo step da eseguire, ritirabile');
SELECT results_eq(
    $$SELECT target_tipo, target_chiave, codice_rifiuto, campo, modifica_voluta, nota
        FROM pratiche.richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)$$,
    $$VALUES ('SOGGETTO', 'chiave-1', 'E_MODIFICA_RISERVATA_AMMINISTRATORE', 'natura',
              '{"natura": "PRIVATO"}'::jsonb, 'Serve per la fattura')$$,
    '4. oggetto, rifiuto, modifica voluta e nota sono quelli di chi chiede');
SELECT is(
    (SELECT p.soggetto_id IS NULL AND p.riservata FROM pratiche.pratiche p WHERE p.id = (SELECT pratica_id FROM _r)),
    true, '5. e'' una pratica interna e riservata');
CREATE TEMP TABLE _data AS
SELECT pratica_id FROM pratiche.fn_invia_richiesta_amministratore(
    'PSP', '1', 'E_MODIFICA_RISERVATA_AMMINISTRATORE', p_data_scadenza := script.fn_data_operativa() + 7);
SELECT is(
    (SELECT data_scadenza FROM pratiche.pratiche WHERE id = (SELECT pratica_id FROM _data)),
    script.fn_data_operativa() + 7, '6. con una data, scade quel giorno');

SELECT results_eq(
    $$SELECT pratica_id, gia_aperta FROM pratiche.fn_invia_richiesta_amministratore(
          'SOGGETTO', 'chiave-1', 'E_MODIFICA_RISERVATA_AMMINISTRATORE', 'natura')$$,
    $$SELECT pratica_id, true FROM _r$$,
    '7. la stessa richiesta riporta a quella aperta');
SELECT is(
    (SELECT gia_aperta FROM pratiche.fn_invia_richiesta_amministratore(
          'SOGGETTO', 'chiave-1', 'E_MODIFICA_RISERVATA_AMMINISTRATORE', 'attivo')),
    false, '8. su un altro campo e'' un''altra richiesta');

SELECT throws_like(
    $$SELECT * FROM pratiche.fn_invia_richiesta_amministratore('NON_ESISTE', '1', 'E_X')$$,
    '%il tipo dell''oggetto%', '9. un tipo di oggetto fuori catalogo e'' rifiutato');
SELECT throws_like(
    $$SELECT * FROM pratiche.fn_invia_richiesta_amministratore('SOGGETTO', '1', 'E_X',
          p_data_scadenza := script.fn_data_operativa() - 1)$$,
    '%già passata%', '10. una scadenza passata e'' rifiutata');
SELECT set_config('app.current_user_id', '', true);
SELECT throws_like(
    $$SELECT * FROM pratiche.fn_invia_richiesta_amministratore('SOGGETTO', '1', 'E_X')$$,
    '%Non hai i permessi%', '11. senza un utente non si chiede');
SELECT pg_temp.sa(NULL);
SELECT throws_ok(
    $$SELECT * FROM pratiche.fn_invia_richiesta_amministratore('SOGGETTO', '1', 'E_X')$$,
    'P0001', NULL, '12. senza un''azienda di lavoro nemmeno');

-- ============================================================
-- Lo step riservato
-- ============================================================
CREATE TEMP TABLE _f AS
SELECT v.flusso_id FROM pratiche.fn_richieste_amministratore_di_tutte_le_aziende() v
 WHERE v.pratica_id = (SELECT pratica_id FROM _r);
CREATE TEMP TABLE _ru AS
SELECT ru.id FROM anagrafiche.risorse_umane ru
 WHERE script.fn_get_auth_user_id_for_risorsa_umana(ru.id) = (SELECT auth_user_id FROM _collega);

SELECT pg_temp.sa((SELECT emittente_fiscale_id FROM _az));
SELECT throws_like(
    format('SELECT pratiche.fn_prendi_in_carico_flusso(%s, %s)', (SELECT flusso_id FROM _f), (SELECT id FROM _ru)),
    '%solo un amministratore%', '13. un operatore non prende in carico lo step');
SELECT throws_like(
    format('UPDATE pratiche.flussi SET risorsa_umana_id = %s WHERE id = %s', (SELECT id FROM _ru), (SELECT flusso_id FROM _f)),
    '%solo un amministratore%', '14. e nemmeno un SUPER_ADMIN glielo assegna');

-- ============================================================
-- La chiusura
-- ============================================================
SELECT pg_temp.io();
SELECT throws_like(
    format($$SELECT pratiche.fn_chiudi_richiesta_amministratore(%s, 'ESEGUITA', 'ok')$$, (SELECT pratica_id FROM _r)),
    '%Non hai i permessi%', '15. chi ha chiesto non chiude la sua richiesta');
SELECT pg_temp.sa((SELECT emittente_fiscale_id FROM _az));
SELECT throws_like(
    format($$SELECT pratiche.fn_chiudi_richiesta_amministratore(%s, 'POSITIVO', 'ok')$$, (SELECT pratica_id FROM _r)),
    '%eseguita, sbloccata o rifiutata%', '16. solo i tre esiti della richiesta');
SELECT throws_like(
    format($$SELECT pratiche.fn_chiudi_richiesta_amministratore(%s, 'ESEGUITA', '  ')$$, (SELECT pratica_id FROM _r)),
    '%la risposta%', '17. la risposta e'' obbligatoria');
SELECT pg_temp.sa((SELECT emittente_fiscale_id FROM _altra));
SELECT throws_like(
    format($$SELECT pratiche.fn_chiudi_richiesta_amministratore(%s, 'ESEGUITA', 'ok')$$, (SELECT pratica_id FROM _r)),
    '%Pratica non trovata%', '18. si chiude dentro l''azienda della richiesta');

SELECT pg_temp.sa((SELECT emittente_fiscale_id FROM _az));
SELECT lives_ok(
    format($$SELECT pratiche.fn_chiudi_richiesta_amministratore(%s, 'SBLOCCATA', ' Ora puoi riprovare ')$$, (SELECT pratica_id FROM _r)),
    '19. il SUPER_ADMIN chiude una richiesta che non ha preso in carico');
SELECT results_eq(
    $$SELECT esito::text, risposta, stato_flusso::text, risposta_da_leggere
        FROM pratiche.vw_richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)$$,
    $$VALUES ('SBLOCCATA', 'Ora puoi riprovare', 'COMPLETATO', true)$$,
    '20. esito e risposta sono sullo step, e la risposta e'' da leggere');
SELECT is(
    (SELECT stato_pratica::text FROM pratiche.vw_richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)),
    'CHIUSA', '21. la pratica si e'' chiusa da se''');
SELECT is(
    (SELECT script.fn_get_auth_user_id_for_risorsa_umana(in_carico_risorsa_umana_id)
       FROM pratiche.vw_richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)),
    script.fn_utente_di_sessione('pgtap'), '22. l''assegnatario e'' chi ha chiuso');
SELECT throws_like(
    format($$SELECT pratiche.fn_chiudi_richiesta_amministratore(%s, 'ESEGUITA', 'ok')$$, (SELECT pratica_id FROM _r)),
    '%non è aperta%', '23. una richiesta chiusa non si richiude');
SELECT pg_temp.io();
SELECT throws_like(
    format('SELECT pratiche.fn_ritira_richiesta_amministratore(%s)', (SELECT pratica_id FROM _r)),
    '%non è aperta%', '24. e non si ritira');

-- ============================================================
-- La risposta letta
-- ============================================================
SELECT pg_temp.collega();
SELECT throws_like(
    format('SELECT pratiche.fn_segna_letta_risposta_amministratore(%s)', (SELECT pratica_id FROM _r)),
    '%Pratica non trovata%', '25. un collega non segna come letta la risposta');
SELECT pg_temp.io();
SELECT throws_like(
    format('SELECT pratiche.fn_segna_letta_risposta_amministratore(%s)', (SELECT pratica_id FROM _data)),
    '%non ha una risposta%', '26. senza risposta non c''e'' niente da segnare');
SELECT isnt(pratiche.fn_segna_letta_risposta_amministratore((SELECT pratica_id FROM _r)), NULL,
    '27. chi ha chiesto la segna come letta');
SELECT is(
    pratiche.fn_segna_letta_risposta_amministratore((SELECT pratica_id FROM _r)),
    (SELECT risposta_letta_il FROM pratiche.richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)),
    '28. ripeterlo rende la stessa data');

-- ============================================================
-- Il ritiro
-- ============================================================
SELECT pg_temp.collega();
SELECT throws_like(
    format('SELECT pratiche.fn_ritira_richiesta_amministratore(%s)', (SELECT pratica_id FROM _data)),
    '%Pratica non trovata%', '29. un collega non ritira la richiesta');
SELECT pg_temp.io();
SELECT lives_ok(
    format('SELECT pratiche.fn_ritira_richiesta_amministratore(%s)', (SELECT pratica_id FROM _data)),
    '30. chi ha chiesto la ritira');
SELECT is(
    (SELECT stato_pratica || ' ' || stato_flusso FROM pratiche.vw_richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _data)),
    'ANNULLATA ANNULLATO', '31. pratica e step annullati');
SELECT is(
    (SELECT gia_aperta FROM pratiche.fn_invia_richiesta_amministratore('PSP', '1', 'E_MODIFICA_RISERVATA_AMMINISTRATORE')),
    false, '32. dopo il ritiro la stessa domanda e'' una richiesta nuova');

CREATE TEMP TABLE _lav AS SELECT pg_temp.invia('chiave-2') AS pratica_id;
SELECT pg_temp.sa((SELECT emittente_fiscale_id FROM _az));
UPDATE pratiche.flussi SET stato_id = (SELECT id FROM config.stati_flussi_pratiche WHERE codice_interno = 'IN_CORSO')
 WHERE pratica_id = (SELECT pratica_id FROM _lav);
SELECT pg_temp.io();
SELECT throws_like(
    format('SELECT pratiche.fn_ritira_richiesta_amministratore(%s)', (SELECT pratica_id FROM _lav)),
    '%già in lavorazione%', '33. a lavorazione cominciata non si ritira');

-- ============================================================
-- La copia dell'edizione
-- ============================================================
SELECT pg_temp.sa(NULL);
CREATE TEMP TABLE _fork AS
SELECT pratiche.fn_fork_definizione(
           (SELECT p.definizione_id FROM pratiche.pratiche p WHERE p.id = (SELECT pratica_id FROM _r)),
           (SELECT emittente_fiscale_id FROM _altra)) AS definizione_id;
SELECT is(
    (SELECT tf.profilo_richiesto::text
       FROM pratiche.template_flussi tf
      WHERE tf.codice = 'RISPOSTA_AMMINISTRATORE'
        AND tf.definizione_id = (SELECT definizione_id FROM _fork)),
    'SUPER_ADMIN', '34. il fork di un''edizione conserva il profilo richiesto dello step');

-- ============================================================
-- Chi l'aveva in carico non e' piu' amministratore
-- ============================================================
SELECT pg_temp.io();
CREATE TEMP TABLE _orfana AS SELECT pg_temp.invia('chiave-3') AS pratica_id;
CREATE TEMP TABLE _sa2 AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('ex amministratore', true);
SELECT pg_temp.sa((SELECT emittente_fiscale_id FROM _az));
SELECT lives_ok(
    format('SELECT pratiche.fn_prendi_in_carico_flusso(%s, %s)',
           (SELECT id FROM pratiche.flussi WHERE pratica_id = (SELECT pratica_id FROM _orfana)),
           (SELECT risorsa_umana_id FROM _sa2)),
    '35. un SUPER_ADMIN ha in carico lo step');
-- Dal verbo: l'applicazione non scrive i legami dei profili.
DO $slega$ BEGIN
    PERFORM config.fn_slega_profilo_identita(b.profilo_accesso_id, b.identita_digitale_id)
       FROM config.profili_accesso_bindings b
      WHERE b.identita_digitale_id = (SELECT identita_id FROM _sa2);
END $slega$;
SELECT is(script.fn_is_super_admin_account((SELECT auth_user_id FROM _sa2)), false,
    '36. poi smette di essere SUPER_ADMIN');
SELECT lives_ok(
    format($$SELECT pratiche.fn_chiudi_richiesta_amministratore(%s, 'RIFIUTATA', 'No')$$, (SELECT pratica_id FROM _orfana)),
    '37. e un altro SUPER_ADMIN chiude lo stesso la richiesta');

-- ============================================================
-- Un flusso assegnato che passa a uno step riservato
-- ============================================================
SELECT pg_temp.io();
CREATE TEMP TABLE _normale AS
SELECT pratiche.fn_crea_pratica(
    (SELECT emittente_fiscale_id FROM _az),
    (SELECT id FROM pratiche.tipi_prestazione WHERE codice_interno = 'PREVENTIVI')) AS pratica_id;
INSERT INTO pratiche.flussi (pratica_id, template_flusso_id, stato_id, risorsa_umana_id)
SELECT p.id, (SELECT tf.id FROM pratiche.template_flussi tf WHERE tf.definizione_id = p.definizione_id
               ORDER BY tf.sequenza LIMIT 1), sf.id, (SELECT id FROM _ru)
  FROM pratiche.pratiche p, config.stati_flussi_pratiche sf
 WHERE p.id = (SELECT pratica_id FROM _normale) AND sf.codice_interno = 'DA_ESEGUIRE';
SELECT throws_like(
    format('UPDATE pratiche.flussi SET template_flusso_id = %s WHERE pratica_id = %s',
           (SELECT f.template_flusso_id FROM pratiche.flussi f WHERE f.pratica_id = (SELECT pratica_id FROM _r)),
           (SELECT pratica_id FROM _normale)),
    '%solo un amministratore%', '38. un flusso in carico a un operatore non passa a uno step riservato');

-- ============================================================
-- Una richiesta sospesa
-- ============================================================
CREATE TEMP TABLE _sosp AS SELECT pg_temp.invia('chiave-4') AS pratica_id;
SELECT pg_temp.sa((SELECT emittente_fiscale_id FROM _az));
UPDATE pratiche.pratiche SET stato_id = (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'SOSPESA')
 WHERE id = (SELECT pratica_id FROM _sosp);
SELECT is(
    (SELECT count(*)::int FROM pratiche.fn_richieste_amministratore_di_tutte_le_aziende()
      WHERE pratica_id = (SELECT pratica_id FROM _sosp)),
    1, '39. una richiesta sospesa aspetta ancora: resta nella lettura dell''amministratore');

SELECT * FROM finish();

ROLLBACK;
