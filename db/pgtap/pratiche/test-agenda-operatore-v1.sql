-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- L'agenda dell'operatore: voci, fasce, conteggi, vista del reparto, richieste
--   20261227-62 … -66. Brief: brief-db-agenda-operatore-e-avvisi §5, §7.
--
--   Un'azienda, un albero di reparti (PADRE > MIO > FIGLIO > NIPOTE, e ACCANTO
--   sotto PADRE), chi guarda in MIO, un collega in NIPOTE. Ogni caso e' una
--   pratica col nome del caso nella descrizione. Le date sono contate da oggi.
--
--   1     la vista personale: ogni caso nella sua fascia, e nessun altro
--   2     i giorni che mancano, dalla data dello step o della pratica
--   3     l'ordine: per data, poi per priorita', le senza data dopo, le sospese in fondo
--   4-5   i conteggi sono le righe; ogni fascia c'e' sempre; da prendere
--   6-7   le soglie sono dell'azienda; una seconda sotto la prima lascia vuota la fascia
--   8-9   la vista del reparto: rifiutata senza l'azione; una vista che non esiste
--   10-12 il reparto: quali casi, una volta sola, con assegnatario e reparto
--   13    la riga «da prendere» non c'e' nella vista del reparto
--   14    un ciclo nell'albero non la blocca
--   15    chi non ha un reparto la vede vuota
--   16-19 le richieste: in attesa per chi ha chiesto, da chiudere una volta
--         sola per il SUPER_ADMIN che l'ha in carico, con ogni azienda scelta
--   20    nemmeno il SUPER_ADMIN le vede nella vista del reparto
--   21    la propria richiesta un SUPER_ADMIN la vede una volta
--   22-23 sospesa: fra le sospese dell'amministratore, in attesa per chi ha chiesto
--   24-25 la risposta da leggere, che sparisce quando e' letta
--   26-27 chi non puo' leggere le pratiche ha le sole richieste, e niente da prendere
--   28    l'operatore di un'altra azienda, senza risorsa umana: agenda vuota, nessun errore
--   29    senza un utente in sessione: rifiutata
--   30-32 una richiesta con lo step sospeso, con lo step annullato e la pratica
--         in carico, o gia' risposta su una pratica ancora viva: una voce sola
--   33-34 quando uno step e' aperto lo dice la matrice: tolte le uscite a uno
--         stato, l'agenda e la chiusura della pratica cambiano insieme
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true);
CREATE TEMP TABLE _altra AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
CREATE TEMP TABLE _collega AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('agenda collega', false);
CREATE TEMP TABLE _sa AS SELECT * FROM dbops.fn_pgtap_crea_operatore_umano('agenda amministratore', true);
DO $ctx$ BEGIN
    PERFORM dbops.fn_pgtap_sposta_scope_operatore(
        (SELECT auth_user_id FROM _collega), (SELECT emittente_fiscale_id FROM _az));
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _az), 'pratiche', 'LETTURA');
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az));
END $ctx$;

SELECT plan(34);

CREATE TEMP TABLE _chi AS
SELECT 'io'::text AS chi, script.fn_get_risorsa_umana_id_for_user(auth_user_id) AS ru FROM _az
UNION ALL SELECT 'collega', risorsa_umana_id FROM _collega
UNION ALL SELECT 'sa', risorsa_umana_id FROM _sa;

-- Entra come uno dei tre, con l'azienda scelta (NULL: nessuna).
CREATE FUNCTION pg_temp.entra(p_utente integer, p_ef bigint DEFAULT NULL) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.current_emittente_id', coalesce(p_ef::text, ''), true);
    PERFORM script.fn_pgtap_set_contesto_operatore(p_utente);
END $$;
CREATE FUNCTION pg_temp.oggi() RETURNS date LANGUAGE sql STABLE AS $$ SELECT script.fn_data_operativa() $$;

-- ============================================================
-- Il mondo
-- ============================================================
CREATE TEMP TABLE _uo (nome text, id integer);
DO $uo$
DECLARE r record; v_id integer;
BEGIN
    FOR r IN SELECT * FROM (VALUES (1, 'PADRE', NULL), (2, 'MIO', 'PADRE'), (3, 'FIGLIO', 'MIO'),
                                   (4, 'NIPOTE', 'FIGLIO'), (5, 'ACCANTO', 'PADRE')) t(n, nome, padre) ORDER BY n LOOP
        INSERT INTO config.unita_organizzative (codice, codice_interno, descrizione, attivo, parent_id)
        VALUES ('TEST_AG_' || r.nome, 'TEST_AG_' || r.nome, r.nome, true, (SELECT u.id FROM _uo u WHERE u.nome = r.padre))
        RETURNING id INTO v_id;
        INSERT INTO _uo VALUES (r.nome, v_id);
    END LOOP;
END $uo$;
UPDATE anagrafiche.risorse_umane ru
   SET unita_organizzativa_id = (SELECT u.id FROM _uo u WHERE u.nome = CASE c.chi WHEN 'collega' THEN 'NIPOTE' ELSE 'MIO' END)
  FROM _chi c WHERE c.ru = ru.id;

CREATE TEMP TABLE _tp AS
WITH ins AS (
    INSERT INTO pratiche.tipi_prestazione (codice, codice_interno, descrizione, attivo)
    VALUES ('TEST_AG', 'TEST_AG', 'Tipo test agenda', true) RETURNING id)
SELECT id FROM ins;
CREATE TEMP TABLE _step AS
WITH ins AS (
    INSERT INTO pratiche.template_flussi (tipo_prestazione_id, codice, descrizione, sequenza, obbligatorio, attivo)
    VALUES ((SELECT id FROM _tp), 'PASSO', 'Passo test agenda', 10, false, true) RETURNING id)
SELECT id FROM ins;

-- I casi. Pratica: in carico, reparto, scadenza. Step (se c'e'): assegnatario,
--   reparto, scadenza, stato. Le scadenze sono giorni da oggi.
CREATE TEMP TABLE _caso (
    nome text, p_chi text, p_uo text, p_gg int, urgente boolean,
    step boolean, f_chi text, f_uo text, f_gg int, f_stato text, id bigint, flusso_id bigint);
INSERT INTO _caso (nome, p_chi, p_uo, p_gg, urgente, step, f_chi, f_uo, f_gg, f_stato) VALUES
    ('ieri',            NULL,      NULL,      NULL, false, true,  'io',      NULL,      -1,   'DA_ESEGUIRE'),
    ('oggi',            NULL,      NULL,      NULL, false, true,  'io',      NULL,      0,    'IN_CORSO'),
    ('soglia1',         NULL,      NULL,      NULL, false, true,  'io',      NULL,      5,    'DA_ESEGUIRE'),
    ('soglia1_piu1',    NULL,      NULL,      NULL, false, true,  'io',      NULL,      6,    'DA_ESEGUIRE'),
    ('soglia2',         NULL,      NULL,      NULL, false, true,  'io',      NULL,      10,   'DA_ESEGUIRE'),
    ('soglia2_piu1',    NULL,      NULL,      NULL, false, true,  'io',      NULL,      11,   'DA_ESEGUIRE'),
    ('soglia2_urgente', NULL,      NULL,      NULL, true,  true,  'io',      NULL,      10,   'DA_ESEGUIRE'),
    ('eredita',         NULL,      NULL,      -2,   false, true,  'io',      NULL,      NULL, 'DA_ESEGUIRE'),
    ('vince_step',      NULL,      NULL,      -9,   false, true,  'io',      NULL,      20,   'DA_ESEGUIRE'),
    ('senza_data',      NULL,      NULL,      NULL, false, true,  'io',      NULL,      NULL, 'DA_ESEGUIRE'),
    ('errore',          NULL,      NULL,      NULL, false, true,  'io',      NULL,      -3,   'ERRORE'),
    ('step_sospeso',    NULL,      NULL,      NULL, false, true,  'io',      NULL,      -4,   'SOSPESO'),
    ('step_annullato',  'io',      NULL,      -5,   false, true,  'io',      NULL,      -5,   'ANNULLATO'),
    ('sola',            'io',      NULL,      -6,   false, false, NULL,      NULL,      NULL, NULL),
    ('mia_da_prendere', 'io',      NULL,      -7,   false, true,  NULL,      NULL,      NULL, 'DA_ESEGUIRE'),
    ('mia_step_altrui', 'io',      NULL,      -7,   false, true,  'collega', 'ACCANTO', -7,   'DA_ESEGUIRE'),
    ('terminale',       'io',      'MIO',     -8,   false, true,  'io',      'MIO',     -8,   'DA_ESEGUIRE'),
    ('pratica_sospesa', NULL,      NULL,      -8,   false, false, NULL,      NULL,      NULL, NULL),
    ('rep_mio',         NULL,      NULL,      NULL, false, true,  NULL,      'MIO',     1,    'DA_ESEGUIRE'),
    ('rep_doppio',      NULL,      'MIO',     NULL, false, true,  'collega', 'MIO',     1,    'DA_ESEGUIRE'),
    ('rep_nipote',      NULL,      NULL,      NULL, false, true,  NULL,      'NIPOTE',  1,    'DA_ESEGUIRE'),
    ('rep_ereditato',   NULL,      'FIGLIO',  NULL, false, true,  NULL,      NULL,      1,    'DA_ESEGUIRE'),
    ('rep_sola',        NULL,      'FIGLIO',  1,    false, false, NULL,      NULL,      NULL, NULL),
    ('no_padre',        NULL,      NULL,      NULL, false, true,  NULL,      'PADRE',   1,    'DA_ESEGUIRE'),
    ('no_accanto',      NULL,      NULL,      NULL, false, true,  NULL,      'ACCANTO', 1,    'DA_ESEGUIRE'),
    ('no_step_altrove', NULL,      'MIO',     NULL, false, true,  NULL,      'ACCANTO', 1,    'DA_ESEGUIRE'),
    ('no_nessuno',      NULL,      NULL,      NULL, false, true,  NULL,      NULL,      1,    'DA_ESEGUIRE');

CREATE FUNCTION pg_temp.stato(p_flusso bigint, p_stato text) RETURNS void LANGUAGE sql AS $$
    UPDATE pratiche.flussi SET stato_id = (SELECT id FROM config.stati_flussi_pratiche WHERE codice_interno = p_stato)
     WHERE id = p_flusso $$;
CREATE FUNCTION pg_temp.passo(p_pratica bigint, p_chi text, p_uo text, p_gg int) RETURNS bigint LANGUAGE sql AS $$
    INSERT INTO pratiche.flussi (pratica_id, template_flusso_id, stato_id, risorsa_umana_id, unita_organizzativa_id, data_scadenza)
    SELECT p_pratica, (SELECT id FROM _step), sf.id, (SELECT ru FROM _chi WHERE chi = p_chi),
           (SELECT id FROM _uo WHERE nome = p_uo), pg_temp.oggi() + p_gg
      FROM config.stati_flussi_pratiche sf WHERE sf.codice_interno = 'DA_ESEGUIRE'
    RETURNING id $$;
DO $casi$
DECLARE r record; v_p bigint; v_f bigint;
BEGIN
    FOR r IN SELECT * FROM _caso LOOP
        v_p := pratiche.fn_crea_pratica((SELECT emittente_fiscale_id FROM _az), (SELECT id FROM _tp),
                   p_priorita_id := (SELECT id FROM config.priorita_pratiche
                                      WHERE codice_interno = CASE WHEN r.urgente THEN 'URGENTE' ELSE 'NORMALE' END),
                   p_descrizione := r.nome);
        UPDATE pratiche.pratiche SET data_scadenza = pg_temp.oggi() + r.p_gg,
               risorsa_umana_id = (SELECT ru FROM _chi WHERE chi = r.p_chi),
               unita_organizzativa_id = (SELECT id FROM _uo WHERE nome = r.p_uo)
         WHERE id = v_p;
        v_f := NULL;
        IF r.step THEN
            v_f := pg_temp.passo(v_p, r.f_chi, r.f_uo, r.f_gg);
            IF r.f_stato = 'ERRORE' THEN PERFORM pg_temp.stato(v_f, 'IN_CORSO'); END IF;
            IF r.f_stato <> 'DA_ESEGUIRE' THEN PERFORM pg_temp.stato(v_f, r.f_stato); END IF;
        END IF;
        UPDATE _caso SET id = v_p, flusso_id = v_f WHERE nome = r.nome;
    END LOOP;
    UPDATE pratiche.pratiche p SET stato_id = (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'ANNULLATA')
     WHERE p.id = (SELECT id FROM _caso WHERE nome = 'terminale');
    -- La pratica si sospende, e poi le si aggiunge uno step: nasce DA_ESEGUIRE.
    UPDATE pratiche.pratiche p SET stato_id = (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'SOSPESA')
     WHERE p.id = (SELECT id FROM _caso WHERE nome = 'pratica_sospesa');
    PERFORM pg_temp.passo((SELECT id FROM _caso WHERE nome = 'pratica_sospesa'), 'io', NULL, NULL);
END $casi$;
-- Una pratica riservata che non e' una richiesta, del reparto di chi guarda e
--   aperta da lui: la row level security gliela mostra, la vista del reparto no.
CREATE TEMP TABLE _tp_ris AS
WITH ins AS (
    INSERT INTO pratiche.tipi_prestazione (codice, codice_interno, descrizione, attivo, riservata)
    VALUES ('TEST_AG_RIS', 'TEST_AG_RIS', 'Tipo test agenda riservato', true, true) RETURNING id)
SELECT id FROM ins;
INSERT INTO pratiche.pratiche (emittente_fiscale_id, tipo_prestazione_id, stato_id, priorita_id, descrizione, unita_organizzativa_id)
SELECT (SELECT emittente_fiscale_id FROM _az), (SELECT id FROM _tp_ris), sp.id, pp.id, 'no_riservata', (SELECT id FROM _uo WHERE nome = 'MIO')
  FROM config.stati_pratiche sp, config.priorita_pratiche pp
 WHERE sp.codice_interno = 'APERTA' AND pp.codice_interno = 'NORMALE';

-- ============================================================
-- La vista personale
-- ============================================================
SELECT results_eq(
    $$SELECT pratica_descrizione, tipo, fascia FROM pratiche.fn_agenda_voci() ORDER BY 1$$,
    $$SELECT * FROM (VALUES
        ('ieri', 'ATTIVITA', 'SCADUTA'), ('oggi', 'ATTIVITA', 'OGGI'),
        ('soglia1', 'ATTIVITA', 'PRESTO'), ('soglia1_piu1', 'ATTIVITA', 'PROSSIMA'),
        ('soglia2', 'ATTIVITA', 'PROSSIMA'), ('soglia2_piu1', 'ATTIVITA', 'OLTRE'),
        ('soglia2_urgente', 'ATTIVITA', 'PROSSIMA'),
        ('eredita', 'ATTIVITA', 'SCADUTA'), ('vince_step', 'ATTIVITA', 'OLTRE'),
        ('senza_data', 'ATTIVITA', 'SENZA_DATA'), ('errore', 'ATTIVITA', 'SCADUTA'),
        ('step_sospeso', 'ATTIVITA', 'SOSPESA'), ('pratica_sospesa', 'ATTIVITA', 'SOSPESA'),
        ('step_annullato', 'PRATICA', 'SCADUTA'), ('sola', 'PRATICA', 'SCADUTA')) t(a, b, c) ORDER BY 1$$,
    '1. ogni caso sta nella sua fascia; fuori la terminale, gli step altrui e quelli da prendere');
SELECT results_eq(
    $$SELECT pratica_descrizione, giorni_mancanti FROM pratiche.fn_agenda_voci()
       WHERE pratica_descrizione IN ('eredita', 'vince_step', 'senza_data', 'sola') ORDER BY 1$$,
    $$SELECT * FROM (VALUES ('eredita', -2), ('vince_step', 20), ('senza_data', NULL), ('sola', -6)) t(a, b) ORDER BY 1$$,
    '2. la data e'' dello step, o della pratica se manca');
SELECT is(
    (SELECT array_agg(v.pratica_descrizione ORDER BY v.ordinality) FROM pratiche.fn_agenda_voci() WITH ORDINALITY v),
    ARRAY['sola', 'step_annullato', 'errore', 'eredita', 'ieri', 'oggi', 'soglia1', 'soglia1_piu1',
          'soglia2_urgente', 'soglia2', 'soglia2_piu1', 'vince_step', 'senza_data', 'pratica_sospesa', 'step_sospeso'],
    '3. in ordine di data, poi di priorita''; dopo le senza data, e in fondo le sospese');
SELECT results_eq(
    $$SELECT fascia, giorni, numero::int FROM pratiche.fn_agenda_conteggi()$$,
    $$VALUES ('RISPOSTA', NULL::int, 0), ('SCADUTA', NULL, 5), ('OGGI', 0, 1), ('PRESTO', 5, 1), ('PROSSIMA', 10, 3),
             ('OLTRE', NULL, 2), ('SENZA_DATA', NULL, 1), ('IN_ATTESA', NULL, 0), ('SOSPESA', NULL, 2), ('DA_PRENDERE', NULL, 2)$$,
    '4. i conteggi, con ogni fascia; da prendere: quella della mia pratica e quella del mio reparto');
SELECT is(
    (SELECT sum(numero)::int FROM pratiche.fn_agenda_conteggi() WHERE fascia <> 'DA_PRENDERE'),
    (SELECT count(*)::int FROM pratiche.fn_agenda_voci()),
    '5. la somma dei conteggi e'' il numero delle voci');

-- Le soglie dell'azienda: 11 e 7.
INSERT INTO config.parameter_overrides (parameter_id, overridden_value, emittente_fiscale_id)
SELECT p.id, CASE p.code WHEN 'AGENDA_SCADENZA_PRESTO_GG' THEN '11' ELSE '7' END, (SELECT emittente_fiscale_id FROM _az)
  FROM config.parameters p WHERE p.code IN ('AGENDA_SCADENZA_PRESTO_GG', 'AGENDA_SCADENZA_PROSSIMA_GG');
SELECT is(
    (SELECT fascia FROM pratiche.fn_agenda_voci() WHERE pratica_descrizione = 'soglia2_piu1'),
    'PRESTO', '6. la soglia e'' quella dell''azienda');
SELECT results_eq(
    $$SELECT fascia, giorni, numero::int FROM pratiche.fn_agenda_conteggi() WHERE fascia IN ('PRESTO', 'PROSSIMA', 'OLTRE')$$,
    $$VALUES ('PRESTO', 11, 5), ('PROSSIMA', 11, 0), ('OLTRE', NULL::int, 1)$$,
    '7. una seconda soglia sotto la prima lascia vuota la sua fascia');

-- ============================================================
-- La vista del reparto
-- ============================================================
SELECT throws_like(
    $$SELECT * FROM pratiche.fn_agenda_voci('REPARTO')$$, '%Non hai i permessi%',
    '8. senza l''azione il database rifiuta la vista del reparto');
SELECT throws_like(
    $$SELECT * FROM pratiche.fn_agenda_voci('DIREZIONE')$$, '%la vista dell''agenda%',
    '9. una vista che non esiste e'' rifiutata');
SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _az), 'vedi_agenda_reparto');
SELECT results_eq(
    $$SELECT pratica_descrizione FROM pratiche.fn_agenda_voci('REPARTO')
       WHERE pratica_descrizione NOT IN (SELECT pratica_descrizione FROM pratiche.fn_agenda_voci()) ORDER BY 1$$,
    $$SELECT * FROM (VALUES ('mia_step_altrui'), ('rep_mio'), ('rep_doppio'), ('rep_nipote'), ('rep_ereditato'), ('rep_sola')) t(a) ORDER BY 1$$,
    '10. il reparto e i sotto-reparti, anche dalla pratica, e le loro persone; non il padre, quello accanto, ne'' una pratica riservata');
SELECT is_empty(
    $$SELECT coalesce(flusso_id, -pratica_id) FROM pratiche.fn_agenda_voci('REPARTO') GROUP BY 1 HAVING count(*) > 1$$,
    '11. ogni voce una volta sola, anche se del reparto e assegnata a una sua persona');
SELECT results_eq(
    $$SELECT pratica_descrizione, risorsa_umana_id, assegnatario IS NOT NULL, reparto FROM pratiche.fn_agenda_voci('REPARTO')
       WHERE pratica_descrizione IN ('rep_doppio', 'rep_ereditato') ORDER BY 1$$,
    $$SELECT 'rep_doppio'::text, (SELECT ru FROM _chi WHERE chi = 'collega'), true, 'MIO'::text
      UNION ALL SELECT 'rep_ereditato', NULL, false, 'FIGLIO'$$,
    '12. ogni voce dice a chi e'' assegnata, o che non lo e'', e di quale reparto e''');
SELECT is(
    (SELECT count(*)::int FROM pratiche.fn_agenda_conteggi('REPARTO') WHERE fascia = 'DA_PRENDERE'),
    0, '13. nella vista del reparto non c''e'' il conto di quelle da prendere');
SAVEPOINT ciclo;
UPDATE config.unita_organizzative SET parent_id = (SELECT id FROM _uo WHERE nome = 'NIPOTE')
 WHERE id = (SELECT id FROM _uo WHERE nome = 'MIO');
SELECT lives_ok($$SELECT * FROM pratiche.fn_agenda_voci('REPARTO')$$, '14. un ciclo nell''albero dei reparti non la blocca');
ROLLBACK TO SAVEPOINT ciclo;
SAVEPOINT senza;
UPDATE anagrafiche.risorse_umane SET unita_organizzativa_id = NULL WHERE id = (SELECT ru FROM _chi WHERE chi = 'io');
SELECT is_empty($$SELECT * FROM pratiche.fn_agenda_voci('REPARTO')$$, '15. chi non ha un reparto la vede vuota');
ROLLBACK TO SAVEPOINT senza;

-- ============================================================
-- Le richieste all'amministratore
-- ============================================================
-- La manda il collega, che non puo' leggere le pratiche; la prende in carico il
--   SUPER_ADMIN, che sta nel reparto di chi guarda.
SELECT pg_temp.entra((SELECT auth_user_id FROM _collega));
CREATE TEMP TABLE _r AS
SELECT pratica_id FROM pratiche.fn_invia_richiesta_amministratore('SOGGETTO', 'agenda-1', 'E_MODIFICA_RISERVATA_AMMINISTRATORE');
SELECT results_eq(
    $$SELECT tipo, fascia, pratica_id, richiesta ->> 'target_chiave' FROM pratiche.fn_agenda_voci() WHERE richiesta IS NOT NULL$$,
    $$SELECT 'RICHIESTA_INVIATA', 'IN_ATTESA', pratica_id, 'agenda-1' FROM _r$$,
    '16. chi ha chiesto la vede in attesa, fuori dalle scadenze');
SELECT pg_temp.entra((SELECT auth_user_id FROM _sa), (SELECT emittente_fiscale_id FROM _az));
SELECT pratiche.fn_prendi_in_carico_flusso(
    (SELECT flusso_id FROM pratiche.vw_richieste_amministratore WHERE pratica_id = (SELECT pratica_id FROM _r)),
    (SELECT ru FROM _chi WHERE chi = 'sa'));
SELECT results_eq(
    $$SELECT tipo, fascia, risorsa_umana_id FROM pratiche.fn_agenda_voci() WHERE pratica_id = (SELECT pratica_id FROM _r)$$,
    $$SELECT 'RICHIESTA_DA_CHIUDERE', 'OGGI', (SELECT ru FROM _chi WHERE chi = 'sa')$$,
    '17. chi l''ha in carico la vede una volta, da chiudere, alla sua data');
SELECT pg_temp.entra((SELECT auth_user_id FROM _sa), (SELECT emittente_fiscale_id FROM _altra));
SELECT is(
    (SELECT count(*)::int FROM pratiche.fn_agenda_voci() WHERE pratica_id = (SELECT pratica_id FROM _r)),
    1, '18. anche con un''altra azienda scelta');
SELECT pg_temp.entra((SELECT auth_user_id FROM _sa));
SELECT is(
    (SELECT count(*)::int FROM pratiche.fn_agenda_voci() WHERE pratica_id = (SELECT pratica_id FROM _r)),
    1, '19. e senza un''azienda scelta');
SELECT is_empty(
    $$SELECT pratica_id FROM pratiche.fn_agenda_voci('REPARTO')
       WHERE richiesta IS NOT NULL OR pratica_id = (SELECT pratica_id FROM _r)$$,
    '20. nella vista del reparto nessuna richiesta, nemmeno a un SUPER_ADMIN');

SELECT pg_temp.entra((SELECT auth_user_id FROM _sa), (SELECT emittente_fiscale_id FROM _az));
CREATE TEMP TABLE _r2 AS
SELECT pratica_id FROM pratiche.fn_invia_richiesta_amministratore('SOGGETTO', 'agenda-2', 'E_MODIFICA_RISERVATA_AMMINISTRATORE');
SELECT results_eq(
    $$SELECT tipo FROM pratiche.fn_agenda_voci() WHERE pratica_id = (SELECT pratica_id FROM _r2)$$,
    $$VALUES ('RICHIESTA_DA_CHIUDERE')$$, '21. la propria richiesta un SUPER_ADMIN la vede una volta, da chiudere');

UPDATE pratiche.pratiche SET stato_id = (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'SOSPESA')
 WHERE id = (SELECT pratica_id FROM _r);
SELECT is((SELECT fascia FROM pratiche.fn_agenda_voci() WHERE pratica_id = (SELECT pratica_id FROM _r)),
    'SOSPESA', '22. sospesa, per l''amministratore sta fra le sospese');
SELECT pg_temp.entra((SELECT auth_user_id FROM _collega));
SELECT is((SELECT fascia FROM pratiche.fn_agenda_voci() WHERE pratica_id = (SELECT pratica_id FROM _r)),
    'IN_ATTESA', '23. e chi ha chiesto la vede ancora in attesa');

SELECT pg_temp.entra((SELECT auth_user_id FROM _sa), (SELECT emittente_fiscale_id FROM _az));
UPDATE pratiche.pratiche SET stato_id = (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'APERTA')
 WHERE id = (SELECT pratica_id FROM _r);
SELECT pratiche.fn_chiudi_richiesta_amministratore((SELECT pratica_id FROM _r), 'ESEGUITA', 'Modifica eseguita');
SELECT pg_temp.entra((SELECT auth_user_id FROM _collega));
SELECT results_eq(
    $$SELECT tipo, fascia, giorni_mancanti FROM pratiche.fn_agenda_voci() WHERE pratica_id = (SELECT pratica_id FROM _r)$$,
    $$VALUES ('RISPOSTA_DA_LEGGERE', 'RISPOSTA', NULL::int)$$, '24. la risposta e'' da leggere, senza una scadenza');
SELECT pratiche.fn_segna_letta_risposta_amministratore((SELECT pratica_id FROM _r));
SELECT is_empty($$SELECT * FROM pratiche.fn_agenda_voci() WHERE pratica_id = (SELECT pratica_id FROM _r)$$,
    '25. letta, sparisce');

-- ============================================================
-- Chi non puo' leggere le pratiche, chi e' altrove, nessuno
-- ============================================================
DO $ancora$ BEGIN
    PERFORM pratiche.fn_invia_richiesta_amministratore('SOGGETTO', 'agenda-3', 'E_MODIFICA_RISERVATA_AMMINISTRATORE');
END $ancora$;
SELECT results_eq($$SELECT DISTINCT tipo FROM pratiche.fn_agenda_voci()$$, $$VALUES ('RICHIESTA_INVIATA')$$,
    '26. chi non puo'' leggere le pratiche vede le richieste, non gli step che ha in carico');
SELECT is((SELECT count(*)::int FROM pratiche.fn_agenda_conteggi() WHERE fascia = 'DA_PRENDERE'),
    0, '27. ne'' il conto di quelle da prendere');
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT auth_user_id FROM _altra), 'pratiche', 'LETTURA');
SELECT pg_temp.entra((SELECT auth_user_id FROM _altra));
SELECT is((SELECT count(*)::int || ' ' || (SELECT script.fn_get_risorsa_umana_id_for_user(auth_user_id) IS NULL FROM _altra)
             FROM pratiche.fn_agenda_voci()),
    '0 true', '28. un''altra azienda, e senza risorsa umana: agenda vuota, non un errore');
SELECT set_config('app.current_user_id', '', true);
SELECT throws_like($$SELECT * FROM pratiche.fn_agenda_conteggi()$$, '%Non hai i permessi%',
    '29. senza un utente in sessione e'' rifiutata');

-- ============================================================
-- La richiesta del SUPER_ADMIN (_r2) quando step e pratica non vanno insieme
-- ============================================================
SELECT pg_temp.entra((SELECT auth_user_id FROM _sa), (SELECT emittente_fiscale_id FROM _az));
CREATE FUNCTION pg_temp.voci_r2() RETURNS text LANGUAGE sql AS $$
    SELECT string_agg(tipo || ' ' || fascia, ', ' ORDER BY tipo) FROM pratiche.fn_agenda_voci()
     WHERE pratica_id = (SELECT pratica_id FROM _r2) $$;
SAVEPOINT r2;
SELECT pg_temp.stato((SELECT id FROM pratiche.flussi WHERE pratica_id = (SELECT pratica_id FROM _r2)), 'SOSPESO');
SELECT is(pg_temp.voci_r2(), 'RICHIESTA_DA_CHIUDERE SOSPESA',
    '30. con lo step sospeso e la pratica aperta sta fra le sospese');
ROLLBACK TO SAVEPOINT r2;
UPDATE pratiche.pratiche SET risorsa_umana_id = (SELECT ru FROM _chi WHERE chi = 'sa')
 WHERE id = (SELECT pratica_id FROM _r2);
SELECT pg_temp.stato((SELECT id FROM pratiche.flussi WHERE pratica_id = (SELECT pratica_id FROM _r2)), 'ANNULLATO');
SELECT is(pg_temp.voci_r2(), 'RICHIESTA_DA_CHIUDERE OGGI',
    '31. in carico e senza step aperti resta una richiesta, non anche una pratica');
ROLLBACK TO SAVEPOINT r2;
-- Lo step si completa mentre la pratica e' sospesa: la chiusura automatica non scatta.
SELECT pg_temp.stato((SELECT id FROM pratiche.flussi WHERE pratica_id = (SELECT pratica_id FROM _r2)), 'IN_CORSO');
UPDATE pratiche.pratiche SET stato_id = (SELECT id FROM config.stati_pratiche WHERE codice_interno = 'SOSPESA')
 WHERE id = (SELECT pratica_id FROM _r2);
UPDATE pratiche.flussi SET esito = 'ESEGUITA', note_esito = 'fatto',
       stato_id = (SELECT id FROM config.stati_flussi_pratiche WHERE codice_interno = 'COMPLETATO')
 WHERE pratica_id = (SELECT pratica_id FROM _r2);
SELECT is(pg_temp.voci_r2(), 'RICHIESTA_DA_CHIUDERE SOSPESA',
    '32. con la risposta su una pratica ancora viva e'' una voce sola');

-- ============================================================
-- Lo step aperto, da una sede sola (pratiche.vw_stati_flusso_aperti)
-- ============================================================
SELECT pg_temp.entra((SELECT auth_user_id FROM _az));
CREATE FUNCTION pg_temp.caso_errore() RETURNS text LANGUAGE sql AS $$
    SELECT (SELECT count(*) FROM pratiche.fn_agenda_voci() WHERE pratica_id = c.id) || ' '
        || (SELECT count(*) FROM pratiche.fn_pratica_flussi_aperti(c.id)) || ' '
        || (SELECT count(*) FROM pratiche.fn_pratica_flussi_aperti(c.id, c.flusso_id))
      FROM _caso c WHERE c.nome = 'errore' $$;
SELECT is(pg_temp.caso_errore(), '1 1 0', '33. uno step in errore e'' aperto per l''agenda e per la chiusura, salvo escluderlo');
UPDATE config.transizioni_stati_flussi_pratiche SET attivo = false
 WHERE stato_da_id = (SELECT id FROM config.stati_flussi_pratiche WHERE codice_interno = 'ERRORE');
SELECT is(pg_temp.caso_errore(), '0 0 0', '34. senza uscite attive non lo e'' piu'', per tutte e due');

SELECT * FROM finish();

ROLLBACK;
