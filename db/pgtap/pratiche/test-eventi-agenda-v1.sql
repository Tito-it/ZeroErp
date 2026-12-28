-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-runner: owner
-- pgtap-runner-motivo: ALTER TABLE … FORCE ROW LEVEL SECURITY, locale alla
--   transazione: e' il FORCE a rendere il proprietario soggetto alle policy. E
--   la fixture costruisce due aziende e sei persone, che un operatore dentro
--   un perimetro non potrebbe creare.
-- pgtap-contesto: escluso — il soggetto del test e' chi guarda: ogni caso apre
--   il contesto della sua persona.
-- pgTAP per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Gli eventi dell'agenda: ricorrenza, verbi, chi li legge, il collegamento
--   20261228-01 … -11. Brief: brief-db-agenda-operatore-e-avvisi §10.
--
--   Un albero di reparti: PADRE > MIO > FIGLIO, e ACCANTO sotto PADRE. Chi crea
--   sta in MIO; una persona per ogni altro reparto, un SUPER_ADMIN in MIO e un
--   operatore di un'altra azienda in MIO.
--
--   1-8   la ricorrenza: singolo, giorni, settimane alterne, il 31, il 29
--         febbraio, l'ultima data compresa, un periodo lontano, prima dell'inizio
--   9-12  la lettura: l'ora resta la stessa dopo il cambio dell'ora, un evento
--         di piu' giorni tocca anche l'ultimo, uno che finisce a mezzanotte no
--   13-18 saltare una data, e l'ultima che elimina la serie
--   19-23 la modifica: riscrive tutto, conserva le date saltate che valgono
--         ancora; ed elimina
--   24-31 i rifiuti sulla forma, ognuno col suo campo
--   32-38 chi legge: il proprietario, il reparto e quello sotto; non quello
--         sopra, non quello accanto, non un'altra azienda; un evento PERSONALE
--         nemmeno il SUPER_ADMIN
--   39-40 chi lo legge non lo cambia e non lo elimina
--   41-42 la vista del reparto: con l'azione, i soli condivisi
--   43-47 l'azienda e il reparto: che cosa si puo' fare senza
--   48-55 il collegamento a un conto e a una pratica
--   56-59 i vincoli, le colonne ferme, la postura
--   60    un evento di un'azienda non si collega a una pratica di un'altra
--   61    il collegamento a un cliente chiede di poterlo leggere
--   62    una fine prima dell'inizio la ferma anche il vincolo
--   63    un evento lo crea solo una sessione di operatore
--   64-66 chi si ripete dura meno del suo passo: il verbo, col campo; i casi
--         al limite, ammessi; il vincolo
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(66);

CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true);
CREATE TEMP TABLE _altra AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore(p_persona := true);
CREATE TEMP TABLE _p (chi text PRIMARY KEY, utente integer, uo text);
INSERT INTO _p SELECT 'io', auth_user_id, 'MIO' FROM _az;
INSERT INTO _p SELECT 'altrove', auth_user_id, 'MIO' FROM _altra;
INSERT INTO _p SELECT 'sopra', auth_user_id, 'PADRE' FROM dbops.fn_pgtap_crea_operatore_umano('ev sopra', false);
INSERT INTO _p SELECT 'sotto', auth_user_id, 'FIGLIO' FROM dbops.fn_pgtap_crea_operatore_umano('ev sotto', false);
INSERT INTO _p SELECT 'accanto', auth_user_id, 'ACCANTO' FROM dbops.fn_pgtap_crea_operatore_umano('ev accanto', false);
INSERT INTO _p SELECT 'sa', auth_user_id, 'MIO' FROM dbops.fn_pgtap_crea_operatore_umano('ev sa', true);

CREATE TEMP TABLE _uo (nome text, id integer);
DO $mondo$
DECLARE r record; v_id integer;
BEGIN
    FOR r IN SELECT * FROM (VALUES (1, 'PADRE', NULL), (2, 'MIO', 'PADRE'), (3, 'FIGLIO', 'MIO'), (4, 'ACCANTO', 'PADRE')) t(n, nome, padre) ORDER BY n LOOP
        INSERT INTO config.unita_organizzative (codice, codice_interno, descrizione, attivo, parent_id)
        VALUES ('TEST_EV_' || r.nome, 'TEST_EV_' || r.nome, r.nome, true, (SELECT u.id FROM _uo u WHERE u.nome = r.padre))
        RETURNING id INTO v_id;
        INSERT INTO _uo VALUES (r.nome, v_id);
    END LOOP;
    FOR r IN SELECT * FROM _p LOOP
        UPDATE anagrafiche.risorse_umane ru
           SET unita_organizzativa_id = (SELECT u.id FROM _uo u WHERE u.nome = r.uo)
         WHERE ru.id = script.fn_get_risorsa_umana_id_for_user(r.utente);
        IF r.chi IN ('sopra', 'sotto', 'accanto') THEN
            PERFORM dbops.fn_pgtap_sposta_scope_operatore(r.utente, (SELECT emittente_fiscale_id FROM _az));
        END IF;
    END LOOP;
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT utente FROM _p WHERE chi = 'io'), 'pratiche', 'LETTURA');
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT utente FROM _p WHERE chi = 'io'), 'anagrafiche', 'LETTURA');
    PERFORM dbops.fn_pgtap_concedi_livello_area((SELECT utente FROM _p WHERE chi = 'sotto'), 'pratiche', 'LETTURA');
END $mondo$;

-- Entra come una persona, con un'azienda scelta (solo per il SUPER_ADMIN).
CREATE FUNCTION pg_temp.entra(p_chi text, p_ef bigint DEFAULT NULL) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.current_emittente_id', coalesce(p_ef::text, ''), true);
    PERFORM script.fn_pgtap_set_contesto_operatore((SELECT utente FROM _p WHERE chi = p_chi));
END $$;
-- Le policy accese per il proprietario solo mentre si legge: i verbi sono SECURITY
--   DEFINER, e con la tabella in FORCE non scriverebbero.
CREATE FUNCTION pg_temp.titoli(p_dal date, p_al date, p_vista text DEFAULT 'PERSONALE') RETURNS text LANGUAGE plpgsql AS $$
DECLARE v text;
BEGIN
    ALTER TABLE pratiche.eventi_agenda FORCE ROW LEVEL SECURITY;
    SELECT coalesce(string_agg(DISTINCT e.titolo, ',' ORDER BY e.titolo), '') INTO v
      FROM pratiche.fn_agenda_eventi(p_dal, p_al, p_vista) e;
    ALTER TABLE pratiche.eventi_agenda NO FORCE ROW LEVEL SECURITY;
    RETURN v;
END $$;
CREATE FUNCTION pg_temp.uid(p_titolo text) RETURNS uuid LANGUAGE sql AS
    $$ SELECT uid FROM pratiche.eventi_agenda WHERE titolo = p_titolo $$;
CREATE FUNCTION pg_temp.giorni(p_primo date, p_unita text, p_ogni integer, p_giorni integer[], p_fino date, p_dal date, p_al date)
RETURNS text LANGUAGE sql AS $$
    SELECT coalesce(string_agg(to_char(o.giorno, 'YYYY-MM-DD'), ' ' ORDER BY o.ordinality), '')
      FROM pratiche.fn_evento_occorrenze(p_primo, p_unita, p_ogni, p_giorni, p_fino, p_dal, p_al) WITH ORDINALITY o $$;

-- ============================================================
-- La ricorrenza
-- ============================================================
SELECT is(pg_temp.giorni('2027-01-05', NULL, NULL, NULL, NULL, '2027-01-05', '2027-01-31') || '|'
          || pg_temp.giorni('2027-01-05', NULL, NULL, NULL, NULL, '2027-01-06', '2027-01-31'),
    '2027-01-05|', '1. senza ripetizione, il suo giorno e basta');
SELECT is(pg_temp.giorni('2027-01-01', 'GIORNO', 3, NULL, NULL, '2027-01-05', '2027-01-13'),
    '2027-01-07 2027-01-10 2027-01-13', '2. ogni tre giorni, contati dal primo e non dal periodo');
SELECT is(pg_temp.giorni('2027-01-06', 'SETTIMANA', 2, ARRAY[1, 3], NULL, '2027-01-01', '2027-02-03'),
    '2027-01-06 2027-01-18 2027-01-20 2027-02-01 2027-02-03',
    '3. a settimane alterne, lunedi'' e mercoledi'': il lunedi'' prima dell''inizio non c''e''');
SELECT is(pg_temp.giorni('2027-01-31', 'MESE', 1, NULL, NULL, '2027-01-01', '2027-06-30'),
    '2027-01-31 2027-03-31 2027-05-31', '4. il 31 salta i mesi che non ce l''hanno');
SELECT is(pg_temp.giorni('2028-02-29', 'ANNO', 1, NULL, NULL, '2028-01-01', '2036-12-31'),
    '2028-02-29 2032-02-29 2036-02-29', '5. il 29 febbraio cade solo negli anni bisestili');
SELECT is(pg_temp.giorni('2027-01-01', 'SETTIMANA', 1, ARRAY[5], '2027-01-15', '2027-01-01', '2027-02-28'),
    '2027-01-01 2027-01-08 2027-01-15', '6. l''ultima data e'' compresa');
SELECT is(pg_temp.giorni('2027-01-15', 'MESE', 5, NULL, NULL, '2140-01-01', '2140-12-31'),
    (SELECT string_agg(to_char(g, 'YYYY-MM-DD'), ' ' ORDER BY g)
       FROM generate_series('2027-01-15'::timestamp, '2140-12-31', interval '5 months') g
      WHERE g >= '2140-01-01'),
    '7. un periodo lontano da'' le stesse date della serie percorsa dall''inizio');
SELECT is(pg_temp.giorni('2027-05-01', 'GIORNO', 1, NULL, NULL, '2027-01-01', '2027-04-30'),
    '', '8. prima dell''inizio non cade mai');

-- ============================================================
-- La lettura
-- ============================================================
SELECT pg_temp.entra('io');
DO $crea$ BEGIN
    -- Ogni domenica alle 9, a cavallo del cambio dell'ora del 28 marzo 2027.
    PERFORM pratiche.fn_salva_evento_agenda('ora', 'PERSONALE',
        '2027-03-21 09:00'::timestamp AT TIME ZONE script.fn_fuso_operativo(),
        '2027-03-21 10:30'::timestamp AT TIME ZONE script.fn_fuso_operativo(),
        p_ripeti_unita := 'SETTIMANA');
    PERFORM pratiche.fn_salva_evento_agenda('tregiorni', 'PERSONALE',
        p_giorno_dal := '2027-04-10', p_giorno_al := '2027-04-12');
    PERFORM pratiche.fn_salva_evento_agenda('mezzanotte', 'PERSONALE',
        '2027-04-19 22:00'::timestamp AT TIME ZONE script.fn_fuso_operativo(),
        '2027-04-20 00:00'::timestamp AT TIME ZONE script.fn_fuso_operativo());
END $crea$;
SELECT results_eq(
    $$SELECT giorno, (inizio AT TIME ZONE script.fn_fuso_operativo())::time, fine - inizio, serie_inizio = min(inizio) OVER ()
        FROM pratiche.fn_agenda_eventi('2027-03-21', '2027-04-04')$$,
    $$VALUES (DATE '2027-03-21', TIME '09:00', INTERVAL '90 minutes', true),
             (DATE '2027-03-28', TIME '09:00', INTERVAL '90 minutes', true),
             (DATE '2027-04-04', TIME '09:00', INTERVAL '90 minutes', true)$$,
    '9. alle 9 prima e dopo il cambio dell''ora, con la stessa durata');
SELECT results_eq(
    $$SELECT giorno, giorno_dal, giorno_al, giornata_intera, inizio IS NULL
        FROM pratiche.fn_agenda_eventi('2027-04-12', '2027-04-12')$$,
    $$VALUES (DATE '2027-04-10', DATE '2027-04-10', DATE '2027-04-12', true, true)$$,
    '10. un evento di tre giorni si legge anche chiedendo solo l''ultimo');
SELECT is(pg_temp.titoli('2027-04-20', '2027-04-20') || '|' || pg_temp.titoli('2027-04-19', '2027-04-19'),
    '|mezzanotte', '11. chi finisce a mezzanotte non tocca il giorno dopo');
SELECT throws_like(
    $$SELECT * FROM pratiche.fn_agenda_eventi('2027-01-01', '2028-01-02')$$, '%al massimo un anno%',
    '12. un periodo oltre l''anno e'' rifiutato');

-- ============================================================
-- Saltare una data
-- ============================================================
SELECT is(pratiche.fn_salta_data_evento_agenda(pg_temp.uid('ora'), '2027-03-28'), true, '13. saltata una data, la serie continua');
SELECT is(pratiche.fn_salta_data_evento_agenda(pg_temp.uid('ora'), '2027-03-28'), true, '14. ripeterlo non cambia niente');
SELECT results_eq(
    $$SELECT giorno FROM pratiche.fn_agenda_eventi('2027-03-21', '2027-04-04')$$,
    $$VALUES (DATE '2027-03-21'), (DATE '2027-04-04')$$, '15. quella data non c''e'' piu'', le altre si''');
SELECT throws_like(
    $$SELECT pratiche.fn_salta_data_evento_agenda(pg_temp.uid('ora'), '2027-03-29')$$, '%non si ripete in quella data%',
    '16. una data che non e'' della serie e'' rifiutata');
SELECT throws_like(
    $$SELECT pratiche.fn_salta_data_evento_agenda(pg_temp.uid('tregiorni'), '2027-04-10')$$, '%non si ripete in quella data%',
    '17. e cosi'' un evento che non si ripete');
DO $due$ BEGIN
    PERFORM pratiche.fn_salva_evento_agenda('due', 'PERSONALE', p_giorno_dal := '2027-05-03', p_giorno_al := '2027-05-03',
        p_ripeti_unita := 'GIORNO', p_ripeti_fino_al := '2027-05-04');
    PERFORM pratiche.fn_salta_data_evento_agenda(pg_temp.uid('due'), '2027-05-03');
END $due$;
CREATE TEMP TABLE _due AS SELECT pratiche.fn_salta_data_evento_agenda(pg_temp.uid('due'), '2027-05-04') AS continua;
SELECT is((SELECT continua FROM _due)::text || ' ' || (SELECT count(*) FROM pratiche.eventi_agenda WHERE titolo = 'due'),
    'false 0', '18. saltata l''ultima, la serie e'' eliminata');

-- ============================================================
-- La modifica
-- ============================================================
CREATE TEMP TABLE _u AS SELECT pg_temp.uid('ora') AS uid;
SELECT is(
    pratiche.fn_salva_evento_agenda('ora', 'PERSONALE',
        '2027-03-21 15:00'::timestamp AT TIME ZONE script.fn_fuso_operativo(),
        '2027-03-21 16:00'::timestamp AT TIME ZONE script.fn_fuso_operativo(),
        p_note := 'spostata', p_ripeti_unita := 'SETTIMANA', p_evento_uid := (SELECT uid FROM _u)),
    (SELECT uid FROM _u), '19. la modifica rende lo stesso uid');
SELECT results_eq(
    $$SELECT giorno, (inizio AT TIME ZONE script.fn_fuso_operativo())::time, note
        FROM pratiche.fn_agenda_eventi('2027-03-21', '2027-04-04')$$,
    $$VALUES (DATE '2027-03-21', TIME '15:00', 'spostata'), (DATE '2027-04-04', TIME '15:00', 'spostata')$$,
    '20. cambia tutta la serie, e la data saltata resta saltata');
DO $lun$ BEGIN
    PERFORM pratiche.fn_salva_evento_agenda('ora', 'PERSONALE', p_giorno_dal := '2027-03-22', p_giorno_al := '2027-03-22',
        p_ripeti_unita := 'SETTIMANA', p_evento_uid := (SELECT uid FROM _u));
END $lun$;
SELECT results_eq(
    $$SELECT date_saltate, note, inizio, fuso FROM pratiche.eventi_agenda WHERE titolo = 'ora'$$,
    $$VALUES ('{}'::date[], NULL::text, NULL::timestamptz, NULL::text)$$,
    '21. passata al lunedi'' la data saltata cade, e cio'' che non si passa si svuota');
DO $sal$ BEGIN PERFORM pratiche.fn_salta_data_evento_agenda((SELECT uid FROM _u), '2027-03-22'); END $sal$;
SELECT throws_like(
    $$SELECT pratiche.fn_salva_evento_agenda('ora', 'PERSONALE', p_giorno_dal := '2027-03-22', p_giorno_al := '2027-03-22',
        p_ripeti_unita := 'SETTIMANA', p_ripeti_fino_al := '2027-03-25', p_evento_uid := (SELECT uid FROM _u))$$,
    '%già state saltate%', '22. una modifica che non lascia nessuna data e'' rifiutata');
DO $via$ BEGIN PERFORM pratiche.fn_elimina_evento_agenda((SELECT uid FROM _u)); END $via$;
SELECT is_empty($$SELECT 1 FROM pratiche.eventi_agenda WHERE titolo = 'ora'$$, '23. eliminato, se ne va con tutta la serie');

-- ============================================================
-- I rifiuti sulla forma
-- ============================================================
SELECT throws_like($$SELECT pratiche.fn_salva_evento_agenda('  ', 'PERSONALE', p_giorno_dal := '2027-01-01', p_giorno_al := '2027-01-01')$$,
    '%il titolo%manca%', '24. senza titolo');
SELECT throws_like($$SELECT pratiche.fn_salva_evento_agenda('x', 'TUTTI', p_giorno_dal := '2027-01-01', p_giorno_al := '2027-01-01')$$,
    '%chi vede l''evento%', '25. una visibilita'' che non esiste');
SELECT throws_like($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', now(), now() + interval '1 hour', '2027-01-01', '2027-01-01')$$,
    '%non tutte e due le cose%', '26. con un orario e a giornata intera');
SELECT throws_like($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', now())$$,
    '%un inizio e una fine%', '27. senza una fine');
SELECT throws_like($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', now(), now())$$,
    '%finisce prima di cominciare%', '28. che finisce quando comincia');
SELECT throws_like($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := '2027-01-04', p_giorno_al := '2027-01-04',
        p_ripeti_unita := 'SETTIMANA', p_ripeti_giorni := ARRAY[2, 4])$$,
    '%non è fra quelli scelti%', '29. che comincia in un giorno non scelto');
SELECT throws_like($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := '2027-01-04', p_giorno_al := '2027-01-04',
        p_ripeti_unita := 'MESE', p_ripeti_ogni := 0)$$,
    '%da 1 a 999%', '30. con un intervallo di zero');
SELECT throws_like($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := 'infinity', p_giorno_al := 'infinity')$$,
    '%la data dell''evento%', '31. con una data infinita');

-- ============================================================
-- Chi legge
-- ============================================================
DO $vis$ BEGIN
    PERFORM pratiche.fn_salva_evento_agenda('mio', 'PERSONALE', p_giorno_dal := '2027-06-01', p_giorno_al := '2027-06-01');
    PERFORM pratiche.fn_salva_evento_agenda('nostro', 'REPARTO', p_giorno_dal := '2027-06-01', p_giorno_al := '2027-06-01');
END $vis$;
SELECT is(pg_temp.titoli('2027-06-01', '2027-06-01'), 'mio,nostro', '32. chi li ha creati li legge tutti e due');
SELECT pg_temp.entra('sotto');
SELECT is(pg_temp.titoli('2027-06-01', '2027-06-01'), 'nostro', '33. il reparto sotto legge quello condiviso');
SELECT pg_temp.entra('sopra');
SELECT is(pg_temp.titoli('2027-06-01', '2027-06-01'), '', '34. il reparto sopra no');
SELECT pg_temp.entra('accanto');
SELECT is(pg_temp.titoli('2027-06-01', '2027-06-01'), '', '35. e nemmeno quello accanto');
SELECT pg_temp.entra('altrove');
SELECT is(pg_temp.titoli('2027-06-01', '2027-06-01'), '', '36. ne'' lo stesso reparto in un''altra azienda');
SELECT pg_temp.entra('sa', (SELECT emittente_fiscale_id FROM _az));
SELECT is(pg_temp.titoli('2027-06-01', '2027-06-01'), 'nostro',
    '37. il SUPER_ADMIN del reparto legge quello condiviso, non il PERSONALE di un altro');
SELECT pg_temp.entra('sa', (SELECT emittente_fiscale_id FROM _altra));
SELECT is(pg_temp.titoli('2027-06-01', '2027-06-01'), '', '38. e con un''altra azienda scelta nemmeno quello');

SELECT pg_temp.entra('sotto');
SELECT throws_like(
    $$SELECT pratiche.fn_salva_evento_agenda('preso', 'REPARTO', p_giorno_dal := '2027-06-01', p_giorno_al := '2027-06-01',
        p_evento_uid := pg_temp.uid('nostro'))$$, '%solo chi l''ha creato%', '39. chi lo legge non lo modifica');
SELECT throws_like(
    $$SELECT pratiche.fn_elimina_evento_agenda(pg_temp.uid('nostro'))$$, '%solo chi l''ha creato%', '40. e non lo elimina');

SELECT pg_temp.entra('io');
SELECT throws_like($$SELECT * FROM pratiche.fn_agenda_eventi('2027-06-01', '2027-06-01', 'REPARTO')$$,
    '%Non hai i permessi%', '41. la vista del reparto chiede la sua azione');
SELECT dbops.fn_pgtap_concedi_azione((SELECT utente FROM _p WHERE chi = 'io'), 'vedi_agenda_reparto');
SELECT is(pg_temp.titoli('2027-06-01', '2027-06-01', 'REPARTO'), 'nostro', '42. e ha i soli condivisi');

-- ============================================================
-- L'azienda e il reparto
-- ============================================================
SELECT pg_temp.entra('sa');
DO $sa$ BEGIN
    PERFORM pratiche.fn_salva_evento_agenda('sa mio', 'PERSONALE', p_giorno_dal := '2027-07-01', p_giorno_al := '2027-07-01');
END $sa$;
SELECT is((SELECT emittente_soggetto_ruolo_id IS NULL FROM pratiche.eventi_agenda WHERE titolo = 'sa mio'), true,
    '43. senza un''azienda scelta un evento PERSONALE nasce, senza azienda');
SELECT throws_like(
    $$SELECT pratiche.fn_salva_evento_agenda('sa', 'REPARTO', p_giorno_dal := '2027-07-01', p_giorno_al := '2027-07-01')$$,
    '%Nessun emittente fiscale attivo%', '44. uno di reparto no');
SELECT pg_temp.entra('sa', (SELECT emittente_fiscale_id FROM _altra));
SELECT is(pg_temp.titoli('2027-07-01', '2027-07-01'), 'sa mio', '45. i propri si leggono con ogni azienda scelta');
SELECT pg_temp.entra('io');
SAVEPOINT reparto;
UPDATE anagrafiche.risorse_umane SET unita_organizzativa_id = NULL
 WHERE id = script.fn_get_risorsa_umana_id_for_user((SELECT utente FROM _p WHERE chi = 'io'));
SELECT throws_like(
    $$SELECT pratiche.fn_salva_evento_agenda('x', 'REPARTO', p_giorno_dal := '2027-07-01', p_giorno_al := '2027-07-01')$$,
    '%non hai un reparto%', '46. chi non ha un reparto non condivide');
SELECT lives_ok(
    $$SELECT pratiche.fn_salva_evento_agenda('nostro', 'REPARTO', p_giorno_dal := '2027-06-01', p_giorno_al := '2027-06-02',
        p_evento_uid := pg_temp.uid('nostro'))$$, '47. ma corregge quello che aveva condiviso');
ROLLBACK TO SAVEPOINT reparto;

-- ============================================================
-- Il collegamento
-- ============================================================
CREATE TEMP TABLE _ba AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('evento', p_emittente_soggetto_ruolo_id :=
    (SELECT ef.soggetto_ruolo_id FROM anagrafiche.emittenti_fiscali ef WHERE ef.id = (SELECT emittente_fiscale_id FROM _az)));
SELECT pg_temp.entra('io');
CREATE TEMP TABLE _pr AS
SELECT pratiche.fn_crea_pratica((SELECT emittente_fiscale_id FROM _az),
           (SELECT id FROM pratiche.tipi_prestazione WHERE codice_interno = 'PREVENTIVI'), p_descrizione := 'normale') AS normale,
       (SELECT i.pratica_id FROM pratiche.fn_invia_richiesta_amministratore('SOGGETTO', 'evento', 'E_MODIFICA_RISERVATA_AMMINISTRATORE') i) AS riservata;
DO $coll$ BEGIN
    PERFORM pratiche.fn_salva_evento_agenda('con cliente', 'REPARTO', p_giorno_dal := '2027-08-01', p_giorno_al := '2027-08-01',
        p_billing_account_id := (SELECT billing_account_id FROM _ba));
    PERFORM pratiche.fn_salva_evento_agenda('con normale', 'REPARTO', p_giorno_dal := '2027-08-02', p_giorno_al := '2027-08-02',
        p_pratica_id := (SELECT normale FROM _pr));
    PERFORM pratiche.fn_salva_evento_agenda('con riservata', 'REPARTO', p_giorno_dal := '2027-08-03', p_giorno_al := '2027-08-03',
        p_pratica_id := (SELECT riservata FROM _pr));
END $coll$;
SELECT results_eq(
    $$SELECT titolo, collegato_tipo, collegato_leggibile, collegato_id, collegato_codice IS NOT NULL, collegato_descrizione IS NOT NULL
        FROM pratiche.fn_agenda_eventi('2027-08-01', '2027-08-03') ORDER BY giorno$$,
    $$SELECT 'con cliente', 'CLIENTE', true, (SELECT billing_account_id FROM _ba), true, true
      UNION ALL SELECT 'con normale', 'PRATICA', true, (SELECT normale FROM _pr), true, true
      UNION ALL SELECT 'con riservata', 'PRATICA', true, (SELECT riservata FROM _pr), true, true$$,
    '48. chi li ha creati legge il cliente e le pratiche collegate');
SELECT pg_temp.entra('sotto');
ALTER TABLE pratiche.pratiche FORCE ROW LEVEL SECURITY;
ALTER TABLE pratiche.eventi_agenda FORCE ROW LEVEL SECURITY;
SELECT results_eq(
    $$SELECT titolo, collegato_tipo, collegato_leggibile, collegato_id, collegato_codice, collegato_descrizione
        FROM pratiche.fn_agenda_eventi('2027-08-02', '2027-08-03') ORDER BY giorno$$,
    $$SELECT 'con normale', 'PRATICA', true, p.id, p.codice, p.descrizione FROM pratiche.pratiche p WHERE p.id = (SELECT normale FROM _pr)
      UNION ALL SELECT 'con riservata', 'PRATICA', false, NULL::bigint, NULL::text, NULL::text$$,
    '49. della riservata un collega sa che c''e'', e nient''altro');
ALTER TABLE pratiche.pratiche NO FORCE ROW LEVEL SECURITY;
ALTER TABLE pratiche.eventi_agenda NO FORCE ROW LEVEL SECURITY;
SELECT pg_temp.entra('accanto');
SELECT is(dbops.fn_pgtap_codice_errore(
    format($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := '2027-08-01', p_giorno_al := '2027-08-01', p_pratica_id := %s)$$,
           (SELECT normale FROM _pr))), 'E_PERMESSO_NEGATO', '50. senza la lettura delle pratiche non se ne collega una');
SELECT pg_temp.entra('sotto');
SELECT throws_like(
    format($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := '2027-08-01', p_giorno_al := '2027-08-01', p_pratica_id := %s)$$,
           (SELECT riservata FROM _pr)), '%Pratica non trovata%', '51. la pratica riservata di un altro non si collega');
SELECT pg_temp.entra('sa', (SELECT emittente_fiscale_id FROM _altra));
SELECT throws_like(
    format($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := '2027-08-01', p_giorno_al := '2027-08-01', p_billing_account_id := %s)$$,
           (SELECT billing_account_id FROM _ba)), '%billing account%non esiste%', '52. ne'' il cliente di un''altra azienda');
SELECT pg_temp.entra('io');
SELECT throws_like(
    format($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := '2027-08-01', p_giorno_al := '2027-08-01',
             p_billing_account_id := %s, p_pratica_id := %s)$$, (SELECT billing_account_id FROM _ba), (SELECT normale FROM _pr)),
    '%non a tutti e due%', '53. un cliente oppure una pratica');
-- Chi ha perso la lettura delle pratiche corregge ancora il suo evento.
SAVEPOINT area;
SELECT dbops.fn_pgtap_concedi_livello_area((SELECT utente FROM _p WHERE chi = 'io'), 'pratiche', 'BLOCCATO');
SELECT pratiche.fn_salva_evento_agenda('con normale', 'REPARTO', p_giorno_dal := '2027-08-02', p_giorno_al := '2027-08-02',
    p_note := 'corretta', p_pratica_id := (SELECT normale FROM _pr), p_evento_uid := pg_temp.uid('con normale'));
SELECT results_eq(
    $$SELECT note, collegato_leggibile, collegato_id, collegato_codice FROM pratiche.fn_agenda_eventi('2027-08-02', '2027-08-02')$$,
    $$SELECT 'corretta', false, (SELECT normale FROM _pr), NULL::text$$,
    '54. persa la lettura, il proprietario corregge l''evento e tiene il collegamento, senza vederne i dati');
ROLLBACK TO SAVEPOINT area;
DELETE FROM pratiche.giornale WHERE pratica_id = (SELECT normale FROM _pr);
DELETE FROM pratiche.pratiche WHERE id = (SELECT normale FROM _pr);
SELECT results_eq(
    $$SELECT titolo, collegato_tipo FROM pratiche.fn_agenda_eventi('2027-08-02', '2027-08-02')$$,
    $$VALUES ('con normale', NULL::text)$$, '55. cancellata la pratica, l''evento resta senza collegamento');

-- ============================================================
-- I vincoli, le colonne ferme, la postura
-- ============================================================
SELECT throws_ok(
    format($$INSERT INTO pratiche.eventi_agenda (proprietario_auth_user_id, titolo, visibilita, giorno_dal, giorno_al, ripeti_unita)
             VALUES (%s, 'x', 'PERSONALE', '2027-01-01', '2027-01-01', 'GIORNO')$$, (SELECT utente FROM _p WHERE chi = 'io')),
    '23514', NULL, '56. una ripetizione senza intervallo la ferma il vincolo');
SELECT throws_like(
    format($$UPDATE pratiche.eventi_agenda SET proprietario_auth_user_id = %s WHERE titolo = 'nostro'$$, (SELECT utente FROM _p WHERE chi = 'sa')),
    '%non modificabile%', '57. il proprietario non cambia');
SELECT is(
    ARRAY[has_table_privilege('zeroerp_app', 'pratiche.eventi_agenda', 'SELECT'),
          has_table_privilege('zeroerp_app', 'pratiche.eventi_agenda', 'INSERT, UPDATE, DELETE')],
    ARRAY[true, false], '58. l''applicazione legge la tabella e non la scrive');
SELECT is_empty(
    $$SELECT p.proname FROM pg_proc p
       WHERE p.pronamespace = 'pratiche'::regnamespace
         AND p.proname IN ('fn_salva_evento_agenda', 'fn_salta_data_evento_agenda', 'fn_elimina_evento_agenda')
         AND (NOT has_function_privilege('zeroerp_app', p.oid, 'EXECUTE')
              OR EXISTS (SELECT 1 FROM aclexplode(p.proacl) a WHERE a.grantee = 0))$$,
    '59. i verbi li esegue l''applicazione, e non sono di PUBLIC');

-- L'evento del SUPER_ADMIN nasce in un'azienda; con l'altra scelta ne vede le pratiche.
SELECT pg_temp.entra('sa', (SELECT emittente_fiscale_id FROM _az));
DO $az$ BEGIN
    PERFORM pratiche.fn_salva_evento_agenda('sa in az', 'PERSONALE', p_giorno_dal := '2027-09-01', p_giorno_al := '2027-09-01');
END $az$;
SELECT pg_temp.entra('sa', (SELECT emittente_fiscale_id FROM _altra));
CREATE TEMP TABLE _pr2 AS
SELECT pratiche.fn_crea_pratica((SELECT emittente_fiscale_id FROM _altra),
           (SELECT id FROM pratiche.tipi_prestazione WHERE codice_interno = 'PREVENTIVI')) AS id;
SELECT throws_like(
    format($$SELECT pratiche.fn_salva_evento_agenda('sa in az', 'PERSONALE', p_giorno_dal := '2027-09-01', p_giorno_al := '2027-09-01',
             p_pratica_id := %s, p_evento_uid := pg_temp.uid('sa in az'))$$, (SELECT id FROM _pr2)),
    '%azienda diversa%', '60. un evento di un''azienda non si collega a una pratica di un''altra');

-- La fixture sta gia' nei casi sopra: 'accanto' non ha nessun livello.
SELECT pg_temp.entra('accanto');
SELECT is(dbops.fn_pgtap_codice_errore(
    format($$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := '2027-08-01', p_giorno_al := '2027-08-01', p_billing_account_id := %s)$$,
           (SELECT billing_account_id FROM _ba))), 'E_PERMESSO_NEGATO', '61. senza la lettura dei clienti non se ne collega uno');
SELECT is(
    (SELECT string_agg(dbops.fn_pgtap_codice_errore(format(
                $$INSERT INTO pratiche.eventi_agenda (proprietario_auth_user_id, titolo, visibilita, %s) VALUES (%s, 'x', 'PERSONALE', %s)$$,
                c.colonne, (SELECT utente FROM _p WHERE chi = 'io'), c.valori)), ' ' ORDER BY c.n)
       FROM (VALUES (1, 'giorno_dal, giorno_al', $$'2027-01-05', '2027-01-01'$$),
                    (2, 'inizio, fine, fuso', $$'2027-01-05 10:00+00', '2027-01-05 09:00+00', 'Europe/Rome'$$)) c(n, colonne, valori)),
    'chk_eventi_agenda_ordine chk_eventi_agenda_ordine',
    '62. una fine prima dell''inizio la ferma anche il vincolo, nelle due forme di durata');
SELECT pg_temp.entra('io');
SELECT set_config('app.ruolo_applicativo', 'CLIENTE', true);
SELECT is(dbops.fn_pgtap_codice_errore(
    $$SELECT pratiche.fn_salva_evento_agenda('x', 'PERSONALE', p_giorno_dal := '2027-01-01', p_giorno_al := '2027-01-01')$$),
    'E_PERMESSO_NEGATO', '63. da una sessione di un''altra veste non si crea un evento');

-- Chi si ripete dura meno del suo passo. Ogni caso limite sta accanto al suo rifiuto.
SELECT set_config('app.ruolo_applicativo', 'OPERATORE', true);
SELECT pg_temp.entra('io');
CREATE TEMP TABLE _passo (n int, unita text, ogni int, dal timestamp, al timestamp, intera boolean, passa boolean);
INSERT INTO _passo VALUES
    (1, 'GIORNO',    1, '2027-01-04 09:00', '2027-01-05 09:00', false, false),
    (2, 'GIORNO',    1, '2027-01-04 09:00', '2027-01-05 08:59', false, true),
    (3, 'GIORNO',    1, '2027-01-04',       '2027-01-05',       true,  false),
    (4, 'GIORNO',    1, '2027-01-04',       '2027-01-04',       true,  true),
    (5, 'SETTIMANA', 2, '2027-01-04',       '2027-01-18',       true,  false),
    (6, 'SETTIMANA', 2, '2027-01-04',       '2027-01-17',       true,  true),
    (7, 'MESE',      3, '2027-01-01',       '2027-04-01',       true,  false),
    (8, 'MESE',      3, '2027-01-01',       '2027-03-31',       true,  true),
    (9, 'ANNO',      1, '2027-01-01',       '2028-01-01',       true,  false),
    (10, 'ANNO',     1, '2027-01-01',       '2027-12-31',       true,  true),
    -- La notte del cambio dell'ora dura 23 ore: sull'orologio e' un giorno intero.
    (11, 'GIORNO',   1, '2027-03-27 12:00', '2027-03-28 12:00', false, false),
    -- Con un orario, i mesi e gli anni: lo stesso giorno, alla stessa ora o un minuto prima.
    (12, 'MESE',     1, '2027-01-31 09:00', '2027-02-28 09:00', false, false),
    (13, 'MESE',     1, '2027-01-31 09:00', '2027-02-28 08:59', false, true),
    (14, 'ANNO',     2, '2027-01-04 09:00', '2029-01-04 09:00', false, false);
CREATE TEMP TABLE _esiti (n int, esito text);
DO $passo$
DECLARE r record; v_fuso text := script.fn_fuso_operativo(); v_dettaglio text; v_messaggio text;
BEGIN
    FOR r IN SELECT * FROM _passo ORDER BY n LOOP
        BEGIN
            IF r.intera THEN
                PERFORM pratiche.fn_salva_evento_agenda('passo', 'PERSONALE', p_giorno_dal := r.dal::date, p_giorno_al := r.al::date,
                    p_ripeti_unita := r.unita, p_ripeti_ogni := r.ogni);
            ELSE
                PERFORM pratiche.fn_salva_evento_agenda('passo', 'PERSONALE', r.dal AT TIME ZONE v_fuso, r.al AT TIME ZONE v_fuso,
                    p_ripeti_unita := r.unita, p_ripeti_ogni := r.ogni);
            END IF;
            INSERT INTO _esiti VALUES (r.n, 'passa');
        EXCEPTION WHEN raise_exception THEN
            GET STACKED DIAGNOSTICS v_messaggio = MESSAGE_TEXT, v_dettaglio = COLUMN_NAME;
            INSERT INTO _esiti VALUES (r.n, CASE WHEN v_messaggio LIKE '%dura meno dell''intervallo%' THEN v_dettaglio ELSE v_messaggio END);
        END;
    END LOOP;
END $passo$;
SELECT results_eq(
    $$SELECT e.n, e.esito FROM _esiti e JOIN _passo p USING (n) WHERE NOT p.passa ORDER BY e.n$$,
    $$VALUES (1, 'fine'), (3, 'giorno_al'), (5, 'giorno_al'), (7, 'giorno_al'), (9, 'giorno_al'), (11, 'fine'), (12, 'fine'), (14, 'fine')$$,
    '64. chi dura quanto il suo passo e'' rifiutato, col campo da accendere');
SELECT results_eq(
    $$SELECT e.n, e.esito FROM _esiti e JOIN _passo p USING (n) WHERE p.passa ORDER BY e.n$$,
    $$VALUES (2, 'passa'), (4, 'passa'), (6, 'passa'), (8, 'passa'), (10, 'passa'), (13, 'passa')$$,
    '65. appena meno passa: la giornata intera ogni giorno, tutto il trimestre ogni tre mesi');
SELECT is(
    (SELECT string_agg(p.n || CASE WHEN dbops.fn_pgtap_codice_errore(format(
                'INSERT INTO pratiche.eventi_agenda (proprietario_auth_user_id, titolo, visibilita, %s, ripeti_unita, ripeti_ogni, ripeti_giorni)
                 VALUES (%s, ''x'', ''PERSONALE'', %s, %L, %s, %L)',
                CASE WHEN p.intera THEN 'giorno_dal, giorno_al' ELSE 'inizio, fine, fuso' END,
                (SELECT utente FROM _p WHERE chi = 'io'),
                CASE WHEN p.intera THEN format('%L, %L', p.dal::date, p.al::date)
                     ELSE format('%L, %L, %L', p.dal AT TIME ZONE 'Europe/Rome', p.al AT TIME ZONE 'Europe/Rome', 'Europe/Rome') END,
                p.unita, p.ogni, CASE WHEN p.unita = 'SETTIMANA' THEN '{1}' END)) = 'chk_eventi_agenda_ricorrenza_durata' THEN '=no' ELSE '=si' END,
            ' ' ORDER BY p.n) FROM _passo p),
    (SELECT string_agg(n || CASE WHEN passa THEN '=si' ELSE '=no' END, ' ' ORDER BY n) FROM _passo),
    '66. il vincolo ferma gli stessi casi del verbo, e solo quelli');

SELECT * FROM finish();

ROLLBACK;
