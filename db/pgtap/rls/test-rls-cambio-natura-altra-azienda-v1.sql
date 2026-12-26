-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgtap-contesto: escluso — il file prova le sessioni di due operatori, di un
--   super admin e di nessuno: il contesto lo imposta a mano, una sessione alla volta.
-- pgTAP test FUNZIONALE RLS — il cambio di natura e l'azienda che non si vede
--   Regola: guide/architettura-permessi-e-autorizzazioni.md §6.5.
--   Brief: brief-be-fe-db-verifica-sicurezza-2026-12 §6.14 e §6.15 (D-VS-13, D-VS-14).
--   ChangeSet: 20261226-42 … -47.
--
-- ⭐ LA REGOLA. Il soggetto e' comune, il suo ruolo cliente e' di un'azienda. Se la
--   natura nuova CHIEDE un indirizzo che al cliente di un'altra azienda manca, il cambio
--   passa e non dice niente. Se la natura nuova VIETA un dato di quell'azienda, il cambio
--   si ferma, e chi agisce legge un motivo generico: ne' quanti dati, ne' di che tipo,
--   ne' che c'entra un'altra azienda. Il SUPER_ADMIN legge il motivo completo.
--
-- ⛔ GIRA COME APPLICAZIONE: da proprietario i titoli IVA si vedono tutti, e i casi 8,
--   9, 10 e 13 sono rossi per costruzione.
--
-- La fixture: due aziende, A e B, ognuna col suo operatore; cli_a e' cliente di A, cli_b
--   di B, due societa'. Le nature sono costruite, copie della societa' di capitali:
--     CHIEDE  ammette tutto cio' che ammette la societa';
--     VIETA   come sopra, meno l'indirizzo di fornitura e i titoli IVA.
--   L'indirizzo postale diventa obbligatorio per il cliente dopo la nascita dei due: a
--   tutti e due manca.
--
-- Elenco test (plan 16):
--   LA NATURA CHIEDE (D-VS-13)
--    1) A sul cliente di B: la lista del form non parla del ruolo
--    2) ... B, sullo stesso soggetto, legge l'indirizzo mancante
--    3) A cambia la natura: passa
--    4) ⛔ B la cambia: E_INDIRIZZO_OBBLIGATORIO_MANCANTE
--    5) ⛔ A sul proprio cliente: E_INDIRIZZO_OBBLIGATORIO_MANCANTE
--    6) ⛔ nessuno in sessione (un processo): si giudicano tutti i ruoli
--   LA NATURA VIETA (D-VS-14)
--    7) ⛔ A sul cliente di B, con un indirizzo vietato: un motivo generico, per intero
--    8) ... e con un titolo IVA in piu' il motivo resta uno, identico
--    9) il cambio e' rifiutato con quel codice
--   10) la tendina delle nature dice lo stesso, e niente di piu'
--   11) B legge i motivi completi
--   12) il SUPER_ADMIN anche
--   13) ... e anche quando ha scelto un'azienda di lavoro: i titoli che non vede in coda
--   14) A con un titolo suo: il suo per intero e per primo, poi il generico
--   LE DUE SEDI
--   15) script.fn_motivo_fuori_perimetro: nessuna veste, il motivo com'e'; NULL, NULL
--   16) script.fn_ruolo_visibile_a_chi_agisce: A no, B si', nessuno si'
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(16);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _mondi AS
SELECT 'A' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore()
UNION ALL
SELECT 'B' AS lato, * FROM dbops.fn_pgtap_crea_emittente_operatore();

CREATE FUNCTION pg_temp.entra(p_lato text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM script.fn_pgtap_set_contesto_operatore(
        (SELECT m.auth_user_id FROM _mondi m WHERE m.lato = p_lato));
END $$;

CREATE FUNCTION pg_temp.esci() RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('app.ruolo_applicativo', '', true),
            set_config('app.current_identita_id', '', true),
            set_config('app.current_user_id', '', true),
            set_config('app.current_emittente_id', '', true);
END $$;

CREATE TEMP TABLE _cli (chi text, soggetto_ruolo_id bigint, soggetto_id uuid);
DO $mondo$
DECLARE
    v_c record;
BEGIN
    PERFORM pg_temp.entra('A');
    SELECT * INTO v_c FROM dbops.fn_pgtap_crea_cliente_ba('Natura A', NULL,
        (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'A'));
    INSERT INTO _cli VALUES ('cli_a', v_c.soggetto_ruolo_id, v_c.soggetto_id);
    PERFORM pg_temp.entra('B');
    SELECT * INTO v_c FROM dbops.fn_pgtap_crea_cliente_ba('Natura B', NULL,
        (SELECT soggetto_ruolo_id FROM _mondi WHERE lato = 'B'));
    INSERT INTO _cli VALUES ('cli_b', v_c.soggetto_ruolo_id, v_c.soggetto_id);
END
$mondo$;

-- Le due nature, nella macro-tipologia della societa'.
CREATE TEMP TABLE _nat AS
SELECT n.nome, (SELECT max(id) FROM config.tipi_soggetto_dettaglio) + n.k AS id, sc.id AS sc_id
  FROM (VALUES ('CHIEDE', 100001), ('VIETA', 100002)) n(nome, k),
       config.tipi_soggetto_dettaglio sc
 WHERE sc.codice_interno = 'SC';

INSERT INTO config.tipi_soggetto_dettaglio
       (id, tipo_soggetto_id, stato_iso2, codice_interno, descrizione,
        formato_cf, formato_piva, stato_id, dati_societari_policy,
        piva_obbligatoria, cf_obbligatorio, sesso_policy,
        cliente_pa_ammesso, split_payment_ammesso)
SELECT n.id, sc.tipo_soggetto_id, sc.stato_iso2, 'PGT' || n.nome, 'Natura pgTAP ' || n.nome,
       sc.formato_cf, sc.formato_piva, sc.stato_id, sc.dati_societari_policy,
       sc.piva_obbligatoria, sc.cf_obbligatorio, sc.sesso_policy,
       sc.cliente_pa_ammesso, sc.split_payment_ammesso
  FROM _nat n JOIN config.tipi_soggetto_dettaglio sc ON sc.id = n.sc_id;

INSERT INTO config.tipi_soggetto_dettaglio_tipi_indirizzo
       (id, tipo_soggetto_dettaglio_id, tipo_indirizzo_id, obbligatorio, attivo)
SELECT (SELECT max(id) FROM config.tipi_soggetto_dettaglio_tipi_indirizzo)
           + row_number() OVER (ORDER BY n.id, m.id),
       n.id, m.tipo_indirizzo_id, false, true
  FROM _nat n
  JOIN config.tipi_soggetto_dettaglio_tipi_indirizzo m ON m.tipo_soggetto_dettaglio_id = n.sc_id
  JOIN config.tipi_indirizzi t ON t.id = m.tipo_indirizzo_id
 WHERE m.attivo AND NOT (n.nome = 'VIETA' AND t.codice_interno = 'FORNITURA');

-- La forma giuridica dei due clienti va bene anche per le nature nuove.
INSERT INTO config.forme_giuridiche_tipi_soggetto_dettaglio (forma_giuridica_id, tipo_soggetto_dettaglio_id)
SELECT f.forma_giuridica_id, n.id
  FROM _nat n
  JOIN config.forme_giuridiche_tipi_soggetto_dettaglio f ON f.tipo_soggetto_dettaglio_id = n.sc_id;

-- L'indirizzo postale, obbligatorio per il cliente da qui in poi.
DELETE FROM config.tipi_ruolo_tipi_indirizzo m
 USING config.tipi_ruoli r, config.tipi_indirizzi t
 WHERE r.id = m.tipo_ruolo_id AND r.codice_interno = 'CL'
   AND t.id = m.tipo_indirizzo_id AND t.codice_interno = 'POSTA';
INSERT INTO config.tipi_ruolo_tipi_indirizzo (id, tipo_ruolo_id, tipo_indirizzo_id, obbligatorio, attivo)
SELECT (SELECT max(id) + 1 FROM config.tipi_ruolo_tipi_indirizzo), r.id, t.id, true, true
  FROM config.tipi_ruoli r, config.tipi_indirizzi t
 WHERE r.codice_interno = 'CL' AND t.codice_interno = 'POSTA';

-- I codici dei motivi, nell'ordine, sul soggetto e sulla natura dati.
CREATE FUNCTION pg_temp.motivi(p_chi text, p_natura text) RETURNS jsonb
LANGUAGE sql AS $$
    SELECT anagrafiche.fn_check_cambio_natura_soggetto(
               s.id, (SELECT n.id FROM _nat n WHERE n.nome = p_natura),
               s.partita_iva, s.cliente_pa, s.split_payment)
      FROM anagrafiche.soggetti s JOIN _cli c ON c.soggetto_id = s.id
     WHERE c.chi = p_chi
$$;
CREATE FUNCTION pg_temp.codici(p_motivi jsonb) RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(m ->> 'codice', ' ' ORDER BY n), '')
      FROM jsonb_array_elements(p_motivi) WITH ORDINALITY AS e(m, n)
$$;

-- Il cambio di natura, provato e sempre annullato: il codice del rifiuto, o PASSA.
CREATE FUNCTION pg_temp.cambia(p_chi text, p_natura text) RETURNS text
LANGUAGE plpgsql AS $$
DECLARE
    v_righe int;
BEGIN
    UPDATE anagrafiche.soggetti s
       SET tipo_soggetto_dettaglio_id = (SELECT n.id FROM _nat n WHERE n.nome = p_natura)
      FROM _cli c WHERE c.chi = p_chi AND s.id = c.soggetto_id;
    GET DIAGNOSTICS v_righe = ROW_COUNT;
    RAISE EXCEPTION USING ERRCODE = 'ZZ001', MESSAGE = CASE v_righe WHEN 1 THEN 'PASSA' ELSE 'ZERO RIGHE' END;
EXCEPTION
    WHEN SQLSTATE 'ZZ001' THEN RETURN SQLERRM;
    WHEN OTHERS THEN
        DECLARE
            v_stato text; v_vincolo text;
        BEGIN
            GET STACKED DIAGNOSTICS v_stato = RETURNED_SQLSTATE, v_vincolo = CONSTRAINT_NAME;
            RETURN coalesce(script.fn_codice_dominio(v_stato, v_vincolo), v_stato || ' ' || SQLERRM);
        END;
END $$;

-- I ruoli di cui parla la lista del form, coi tipi che chiede.
CREATE FUNCTION pg_temp.mancanti(p_chi text) RETURNS text
LANGUAGE sql AS $$
    SELECT coalesce(string_agg(t.codice_interno, ' ' ORDER BY t.id), '')
      FROM _cli c,
           anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli(
               c.soggetto_id, (SELECT n.id FROM _nat n WHERE n.nome = 'CHIEDE')) m
      JOIN config.tipi_indirizzi t ON t.id = m.tipo_indirizzo_id
     WHERE c.chi = p_chi AND m.soggetto_ruolo_id = c.soggetto_ruolo_id
$$;

-- ============================================================
-- 1-6 La natura chiede (D-VS-13)
-- ============================================================
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(pg_temp.mancanti('cli_b'), '', '1. da A la lista non parla del cliente di B');
DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
SELECT is(pg_temp.mancanti('cli_b'), 'POSTA', '2. da B, sullo stesso soggetto, manca l''indirizzo postale');

DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(pg_temp.cambia('cli_b', 'CHIEDE'), 'PASSA',
          '3. A cambia la natura del cliente di B: passa, e non dice che gli manca un indirizzo');
DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
SELECT is(pg_temp.cambia('cli_b', 'CHIEDE'), 'E_INDIRIZZO_OBBLIGATORIO_MANCANTE',
          '4. B, sul proprio cliente, e'' fermato: il form gliel''aveva chiesto');
DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(pg_temp.cambia('cli_a', 'CHIEDE'), 'E_INDIRIZZO_OBBLIGATORIO_MANCANTE',
          '5. A, sul proprio cliente, anche');
DO $$ BEGIN PERFORM pg_temp.esci(); END $$;
SELECT is(pg_temp.cambia('cli_b', 'CHIEDE'), 'E_INDIRIZZO_OBBLIGATORIO_MANCANTE',
          '6. senza una veste in sessione si giudicano tutti i ruoli');

-- ============================================================
-- 7-14 La natura vieta (D-VS-14)
-- ============================================================
-- L'indirizzo di fornitura sul cliente di B: copia del suo.
DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
INSERT INTO anagrafiche.indirizzi (soggetto_ruolo_id, tipo_indirizzo_id, indirizzo_libero,
                                   stato_id, comune_id, codice_postale_id, locality)
SELECT i.soggetto_ruolo_id, (SELECT t.id FROM config.tipi_indirizzi t WHERE t.codice_interno = 'FORNITURA'),
       i.indirizzo_libero, i.stato_id, i.comune_id, i.codice_postale_id, i.locality
  FROM anagrafiche.indirizzi i JOIN _cli c USING (soggetto_ruolo_id)
 WHERE c.chi = 'cli_b'
 ORDER BY i.id LIMIT 1;

DO $$ BEGIN PERFORM pg_temp.entra('A'); END $$;
SELECT is(
    pg_temp.motivi('cli_b', 'VIETA'),
    '[{"codice": "E_MODIFICA_RISERVATA_AMMINISTRATORE", "reason": "RISERVATA_AMMINISTRATORE",
       "reason_key": "common.azione_reason.riservata_amministratore",
       "dettaglio": {"campo": "tipo_soggetto_dettaglio_id"}, "valori": []}]'::jsonb,
    '7. da A il motivo e'' generico: ne'' quanti indirizzi, ne'' il tipo, ne'' il ruolo');

-- La dichiarazione d'intento ricevuta da B.
CREATE FUNCTION pg_temp.titolo(p_chi text) RETURNS void
LANGUAGE sql AS $$
    INSERT INTO anagrafiche.soggetti_titoli_iva
           (soggetto_id, tipo_titolo_iva_id, iva_id, valido_dal, valido_al, plafond, protocollo)
    SELECT c.soggetto_id,
           (SELECT id FROM config.tipi_titolo_iva WHERE codice_interno = 'INTENTO'),
           (SELECT id FROM config.iva WHERE codice_interno = 'NI35'),
           script.fn_giorno_operativo(now()), NULL, 1000.00, 'PGTAP-NAT-ALTRA'
      FROM _cli c WHERE c.chi = p_chi
$$;
DO $$ BEGIN PERFORM pg_temp.entra('B'); PERFORM pg_temp.titolo('cli_b'); PERFORM pg_temp.entra('A'); END $$;

SELECT is(
    pg_temp.codici(pg_temp.motivi('cli_b', 'VIETA')),
    'E_MODIFICA_RISERVATA_AMMINISTRATORE',
    '8. con un titolo IVA in piu'' il motivo generico resta uno');

SELECT is(pg_temp.cambia('cli_b', 'VIETA'), 'E_MODIFICA_RISERVATA_AMMINISTRATORE',
          '9. il cambio e'' rifiutato con quel codice');

SELECT is(
    (SELECT p.motivo_codice || ' ' || jsonb_array_length(p.motivi)
            || ' ' || (p.motivi::text ~* 'titol[oi]_|indirizz|aziend|emittent')::text
       FROM _cli c, anagrafiche.fn_nature_proponibili_soggetto(c.soggetto_id) p
      WHERE c.chi = 'cli_b' AND p.tipo_soggetto_dettaglio_id = (SELECT id FROM _nat WHERE nome = 'VIETA')),
    'E_MODIFICA_RISERVATA_AMMINISTRATORE 1 false',
    '10. la tendina delle nature dice lo stesso, e niente di piu''');

DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
SELECT is(
    pg_temp.codici(pg_temp.motivi('cli_b', 'VIETA')),
    'E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI',
    '11. B legge i motivi completi');

DO $$ BEGIN
    PERFORM set_config('app.current_emittente_id', '', true);
    PERFORM dbops.fn_pgtap_entra_come_super_admin('natura altra azienda');
END $$;
SELECT is(
    pg_temp.codici(pg_temp.motivi('cli_b', 'VIETA')),
    'E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI',
    '12. il SUPER_ADMIN anche');

DO $$ BEGIN
    PERFORM set_config('app.current_emittente_id',
                       (SELECT emittente_fiscale_id FROM _mondi WHERE lato = 'A')::text, true);
END $$;
SELECT is(
    pg_temp.codici(pg_temp.motivi('cli_b', 'VIETA')),
    'E_CAMBIO_NATURA_TITOLI_ALTRI_EMITTENTI E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI',
    '13. ... e anche con un''azienda di lavoro che non e'' quella del cliente');

DO $$ BEGIN
    PERFORM set_config('app.current_emittente_id', '', true);
    PERFORM pg_temp.entra('A');
    PERFORM pg_temp.titolo('cli_b');
END $$;
SELECT is(
    pg_temp.codici(pg_temp.motivi('cli_b', 'VIETA')),
    'E_TIPO_SOGGETTO_CON_TITOLI_IVA_NON_AMMESSI E_MODIFICA_RISERVATA_AMMINISTRATORE',
    '14. A con un titolo suo: il suo per intero e per primo, poi il generico');

-- ============================================================
-- 15-16 Le due sedi
-- ============================================================
CREATE TEMP TABLE _visto (sessione text, vede boolean);
INSERT INTO _visto SELECT 'A', script.fn_ruolo_visibile_a_chi_agisce(soggetto_ruolo_id) FROM _cli WHERE chi = 'cli_b';
DO $$ BEGIN PERFORM pg_temp.entra('B'); END $$;
INSERT INTO _visto SELECT 'B', script.fn_ruolo_visibile_a_chi_agisce(soggetto_ruolo_id) FROM _cli WHERE chi = 'cli_b';
DO $$ BEGIN PERFORM pg_temp.esci(); END $$;
INSERT INTO _visto SELECT 'nessuno', script.fn_ruolo_visibile_a_chi_agisce(soggetto_ruolo_id) FROM _cli WHERE chi = 'cli_b';

SELECT ok(
    script.fn_motivo_fuori_perimetro('{"codice": "E_X", "valori": ["7"]}'::jsonb) = '{"codice": "E_X", "valori": ["7"]}'::jsonb
    AND script.fn_motivo_fuori_perimetro(NULL) IS NULL,
    '15. senza una veste il motivo resta com''e''; NULL resta NULL');

SELECT is(
    (SELECT string_agg(sessione || '=' || vede, ' ' ORDER BY sessione) FROM _visto),
    'A=false B=true nessuno=true',
    '16. il ruolo cliente di B: A non lo vede, B si'', un processo si''');

SELECT * FROM finish();
ROLLBACK;
