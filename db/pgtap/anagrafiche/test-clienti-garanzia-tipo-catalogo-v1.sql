-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Il tipo di garanzia del cliente e' un codice di catalogo (R-DB-T3-2, scelta 2
-- di Tid; D-1 … D-5 del 2026-12-01), e i cataloghi del cliente rifiutano il
-- valore che non esiste con un codice, prima della FK (§3.8, portato nel giro).
-- Brief: brief-db-tipi-di-garanzia-del-cliente §3.
-- ChangeSet: 20261201-01 … -08 (§3.9); -09, -10 lo stato nel guard, -14 il tipo
-- proposto dal BB (§3.10).
--
-- Elenco test (plan 29):
--  -- la forma --
--  1)  config.tipi_garanzia esiste
--  2)  clienti.garanzia_tipo e' varchar(40)
--  3)  il CHECK IN ('D','F') non c'e' piu'
--  4)  la FK verso config.tipi_garanzia(codice_interno), RESTRICT
--  5)  il DEFAULT chiama anagrafiche.fn_garanzia_tipo_proposto
--  6)  il seed: D e F; il parametro propone D e ammette override
--  7)  la tabella e' nel lookup e nel pannello (config.tabelle_gestibili)
--  8)  il lookup generico la legge: D, F
--  -- il tipo proposto alla nascita --
--  9)  ⭐ il controesempio: col parametro a F il cliente nasce F (non una costante)
--  10) override per funzione (la colonna): il cliente nasce col tipo dell'override
--  -- il valore che non esiste: il codice, col campo, prima della FK --
--  11) fn_update_cliente con un tipo che non esiste: E_PADRE_INESISTENTE (dal 2026-12-03:
--      il codice proprio e' ritirato, brief-db-padre-inesistente-prima-della-fk D-PI-3)
--  12) ... col campo garanzia_tipo
--  13) fn_crea_cliente con un tipo che non esiste (la strada dell'INSERT): idem
--  14) un termine di pagamento che non esiste: E_PADRE_INESISTENTE
--  15) ... col campo termine_pagamento_id
--  16) una modalita' di pagamento che non esiste: E_PADRE_INESISTENTE
--  17) ... col campo modalita_pagamento_id
--  18) azzerare il tipo passa: NULL e' «nessun tipo»
--  19) un cliente che NASCE con uno stato che non esiste: E_PADRE_INESISTENTE, non 23503
--  20) ... col campo stato_cliente_id
--  21) un cliente che PASSA a uno stato che non esiste: E_PADRE_INESISTENTE, non la matrice
--  -- ritirato e spento --
--  22) il cliente che ha un tipo ritirato si modifica nel resto, e riscrive il suo tipo
--  23) un cliente che passa a un tipo ritirato: E_CATALOGO_OBSOLETO_NUOVA_ISTANZA
--  24) un cliente che NASCE col tipo ritirato (dall'override): idem
--  25) spegnere un tipo che un cliente usa: E_ATTIVO_BLOCK_SI_RITIRA
--  26) un cliente che passa a un tipo spento: E_ATTIVO_PADRE_NON_ATTIVO
--  -- per ultimi: la configurazione rotta non ripiega --
--  27) un codice che non e' un tipo: lo rifiuta il registro (E_PARAMETER_DEFAULT_VALUE_INVALID)
--  28) il tipo proposto tolto dopo: E_DEFAULT_ERRATO, e il cliente non nasce
--  29) il parametro vuoto: E_CONFIG_MANCANTE
--
-- Scopo:
--  - i clienti e i tipi li costruisce il test (regola zero): nessuna riga di oggi;
--  - 9 e' il controesempio della correzione: fino al 2026-12-01 il DEFAULT era la
--    costante 'D', e un parametro a F lo distingue;
--  - 11-17 e 19-21: senza un controllo BEFORE la FK risponderebbe 23503 (E_DATABASE, senza
--    campo): il codice e il campo lo distinguono. Dal 2026-12-03 lo dice il trigger
--    dell'automazione PADRI_ESISTENTI (script.trgfn_padri_esistenti), che ha preso il
--    posto del guard dei cataloghi del cliente; la garanzia, chiave per codice_interno,
--    la copre perche' il trigger legge la colonna referenziata dalla FK;
--  - 25-26 provano i trigger ATTIVO che il framework genera dalla FK (ci_apply, o
--    il giro delle automazioni del migrate).
--  - Gira come app: l'app scrive config.parameters, parameter_overrides e i
--    cataloghi di config.
-- ------------------------------------------------------------

BEGIN;

DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
-- I builder aprono e richiudono da se' la finestra dei differiti; i require
-- ATTIVO (constraint trigger differiti) scattano a fine istruzione.
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(29);

-- Il campo dell'errore: il canale COLUMN che script.fn_log_and_raise_error
-- valorizza dal contesto. NULL se l'istruzione passa.
CREATE FUNCTION pg_temp.campo_errore(p_sql text)
RETURNS text LANGUAGE plpgsql VOLATILE AS $$
DECLARE
    v_campo text;
BEGIN
    BEGIN
        EXECUTE p_sql;
        RETURN NULL;
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_campo = COLUMN_NAME;
        RETURN v_campo;
    END;
END
$$;

-- ============================================================
-- 1-8) La forma
-- ============================================================
SELECT has_table('config', 'tipi_garanzia', '1) config.tipi_garanzia esiste');

SELECT col_type_is('anagrafiche', 'clienti', 'garanzia_tipo', 'character varying(40)',
    '2) clienti.garanzia_tipo e'' varchar(40), il tipo di config.tipi_garanzia.codice_interno');

SELECT is(
    (SELECT count(*)::int FROM pg_catalog.pg_constraint c
      WHERE c.conrelid = 'anagrafiche.clienti'::regclass
        AND c.conname = 'chk_clienti_garanzia_tipo'),
    0,
    '3) il CHECK IN (''D'',''F'') non c''e'' piu'': l''elenco ha una sede sola');

-- ⚠️ 4 e 5 si leggono dal catalogo per OID, non dal testo ricostruito:
--   pg_get_constraintdef e pg_get_expr qualificano i nomi solo se non sono
--   visibili col search_path, che per l'owner della prova e per il runner e'
--   diverso (rosso solo sul runner, 2026-12-01).
SELECT is(
    (SELECT format('%s|%s|%s|%s%s',
                   c.confrelid = 'config.tipi_garanzia'::regclass,
                   (SELECT a.attname FROM pg_catalog.pg_attribute a
                     WHERE a.attrelid = c.conrelid AND a.attnum = c.conkey[1]),
                   (SELECT a.attname FROM pg_catalog.pg_attribute a
                     WHERE a.attrelid = c.confrelid AND a.attnum = c.confkey[1]),
                   c.confupdtype, c.confdeltype)
       FROM pg_catalog.pg_constraint c
      WHERE c.conrelid = 'anagrafiche.clienti'::regclass
        AND c.conname = 'fk_clienti_tipi_garanzia'
        AND c.contype = 'f'
        AND cardinality(c.conkey) = 1),
    't|garanzia_tipo|codice_interno|rr',
    '4) la FK da garanzia_tipo verso config.tipi_garanzia(codice_interno), RESTRICT');

SELECT is(
    (SELECT EXISTS (SELECT 1 FROM pg_catalog.pg_depend dp
                     WHERE dp.classid = 'pg_catalog.pg_attrdef'::regclass
                       AND dp.objid = d.oid
                       AND dp.refclassid = 'pg_catalog.pg_proc'::regclass
                       AND dp.refobjid = 'anagrafiche.fn_garanzia_tipo_proposto(text)'::regprocedure)
       FROM pg_catalog.pg_attrdef d
       JOIN pg_catalog.pg_attribute a ON a.attrelid = d.adrelid AND a.attnum = d.adnum
      WHERE d.adrelid = 'anagrafiche.clienti'::regclass
        AND a.attname = 'garanzia_tipo'),
    true,
    '5) il DEFAULT chiama anagrafiche.fn_garanzia_tipo_proposto (pg_depend; il p_chi lo prova il caso 10)');

SELECT is(
    (SELECT string_agg(t.codice_interno, ',' ORDER BY t.codice_interno)
       FROM config.tipi_garanzia t WHERE t.codice_interno IN ('D', 'F'))
    || '|' ||
    (SELECT p.default_value || '|' || p.ammette_override::text
       FROM config.parameters p WHERE p.code = 'GARANZIA_TIPO_PROPOSTO'),
    'D,F|D|true',
    '6) il seed: D e F; GARANZIA_TIPO_PROPOSTO propone D e ammette override');

SELECT is(
    (SELECT g.lookup::text || '|' || g.pannello::text
       FROM config.tabelle_gestibili g WHERE g.codice_interno = 'config.tipi_garanzia'),
    'true|true',
    '7) config.tipi_garanzia e'' nel lookup e nel pannello');

SELECT ok(
    (SELECT array_agg(l.codice_interno ORDER BY l.codice_interno)
       FROM dbops.fn_get_lookup_codici('config.tipi_garanzia'::regclass) l)
    @> ARRAY['D', 'F'],
    '8) il lookup generico legge il catalogo: D e F fra le opzioni');

-- ============================================================
-- Fixture
-- ============================================================
-- Gli override di oggi non decidono il test: si tolgono.
DELETE FROM config.parameter_overrides o
 USING config.parameters p
 WHERE p.id = o.parameter_id
   AND p.code = 'GARANZIA_TIPO_PROPOSTO';

-- Tre tipi del test: uno per l'override (poi ritirato), uno spento, uno da togliere.
INSERT INTO config.tipi_garanzia (codice_interno, codice, descrizione, ordine)
VALUES ('PGTAPG', 'PGTAPG', 'pgTAP garanzia di prova', 90),
       ('PGTAPS', 'PGTAPS', 'pgTAP garanzia spenta', 91);
UPDATE config.tipi_garanzia SET attivo = false WHERE codice_interno = 'PGTAPS';

CREATE TEMP TABLE _f ON COMMIT DROP AS
SELECT (SELECT p.id FROM config.parameters p WHERE p.code = 'GARANZIA_TIPO_PROPOSTO') AS parametro_id,
       (SELECT u.id FROM config.utilities u WHERE u.codice_interno = 'BASE') AS utility_id;

-- ============================================================
-- 9-10) Il tipo proposto alla nascita
-- ============================================================
UPDATE config.parameters SET default_value = 'F' WHERE code = 'GARANZIA_TIPO_PROPOSTO';

CREATE TEMP TABLE _a ON COMMIT DROP AS
SELECT * FROM dbops.fn_pgtap_crea_cliente('garanzia proposta A', (SELECT utility_id FROM _f));

SELECT is(
    (SELECT c.garanzia_tipo FROM anagrafiche.clienti c, _a WHERE c.id = _a.cliente_id),
    'F',
    '9) col parametro a F il cliente nasce F: il DEFAULT legge il parametro, non e'' la costante D');

UPDATE config.parameters SET default_value = 'D' WHERE code = 'GARANZIA_TIPO_PROPOSTO';

INSERT INTO config.parameter_overrides (parameter_id, overridden_value, function_name)
SELECT parametro_id, 'PGTAPG', 'anagrafiche.clienti.garanzia_tipo' FROM _f;

CREATE TEMP TABLE _b ON COMMIT DROP AS
SELECT * FROM dbops.fn_pgtap_crea_cliente('garanzia proposta B', (SELECT utility_id FROM _f));

SELECT is(
    (SELECT c.garanzia_tipo FROM anagrafiche.clienti c, _b WHERE c.id = _b.cliente_id),
    'PGTAPG',
    '10) override per funzione sulla colonna: il cliente nasce col tipo dell''override');

DELETE FROM config.parameter_overrides o USING _f WHERE o.parameter_id = _f.parametro_id;

-- ============================================================
-- 11-21) Il valore che non esiste: il codice e il campo, prima della FK
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"garanzia_tipo": "PGTAPNONE"}'::jsonb)$q$,
        (SELECT cliente_id FROM _a))),
    'E_PADRE_INESISTENTE',
    '11) fn_update_cliente con un tipo che non esiste: E_PADRE_INESISTENTE, non 23503');

SELECT is(
    pg_temp.campo_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"garanzia_tipo": "PGTAPNONE"}'::jsonb)$q$,
        (SELECT cliente_id FROM _a))),
    'garanzia_tipo',
    '12) ... col campo garanzia_tipo');

-- La strada dell'INSERT: un billing account senza cliente, e la madre con il tipo.
CREATE TEMP TABLE _ba ON COMMIT DROP AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('garanzia insert', (SELECT utility_id FROM _f));

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT * FROM anagrafiche.fn_crea_cliente(
               p_soggetto_id        := %L::uuid,
               p_campi              := '{"garanzia_tipo": "PGTAPNONE"}'::jsonb,
               p_billing_account_id := %s)$q$,
        (SELECT soggetto_id FROM _ba), (SELECT billing_account_id FROM _ba))),
    'E_PADRE_INESISTENTE',
    '13) fn_crea_cliente con un tipo che non esiste: lo stesso codice sulla strada dell''INSERT');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"termine_pagamento_id": %s}'::jsonb)$q$,
        (SELECT cliente_id FROM _a),
        (SELECT COALESCE(max(t.id), 0) + 1000 FROM config.termini_pagamento t))),
    'E_PADRE_INESISTENTE',
    '14) un termine di pagamento che non esiste: E_PADRE_INESISTENTE, non 23503');

SELECT is(
    pg_temp.campo_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"termine_pagamento_id": %s}'::jsonb)$q$,
        (SELECT cliente_id FROM _a),
        (SELECT COALESCE(max(t.id), 0) + 1000 FROM config.termini_pagamento t))),
    'termine_pagamento_id',
    '15) ... col campo termine_pagamento_id');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"modalita_pagamento_id": %s}'::jsonb)$q$,
        (SELECT cliente_id FROM _a),
        (SELECT COALESCE(max(m.id), 0) + 1000 FROM config.modalita_pagamento m))),
    'E_PADRE_INESISTENTE',
    '16) una modalita'' di pagamento che non esiste: E_PADRE_INESISTENTE, non 23503');

SELECT is(
    pg_temp.campo_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"modalita_pagamento_id": %s}'::jsonb)$q$,
        (SELECT cliente_id FROM _a),
        (SELECT COALESCE(max(m.id), 0) + 1000 FROM config.modalita_pagamento m))),
    'modalita_pagamento_id',
    '17) ... col campo modalita_pagamento_id');

-- ⚠️ L'esecuzione in un'istruzione e la rilettura nella successiva: dentro la
--   stessa istruzione la sottoquery vedrebbe la fotografia di prima dell'UPDATE.
CREATE TEMP TABLE _azzera ON COMMIT DROP AS
SELECT dbops.fn_pgtap_codice_errore(format(
           $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"garanzia_tipo": null}'::jsonb)$q$,
           (SELECT cliente_id FROM _a))) AS esito;

SELECT is(
    COALESCE((SELECT esito FROM _azzera), 'passa')
    || '|' || COALESCE((SELECT c.garanzia_tipo FROM anagrafiche.clienti c, _a WHERE c.id = _a.cliente_id), 'NULL'),
    'passa|NULL',
    '18) azzerare il tipo passa, e il cliente resta senza tipo');

-- Lo stato che non esiste (§3.10): alla nascita lo stato lo passa chi chiama.
CREATE TEMP TABLE _ba_stato ON COMMIT DROP AS
SELECT * FROM dbops.fn_pgtap_crea_cliente_ba('stato insert', (SELECT utility_id FROM _f));

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT * FROM anagrafiche.fn_crea_cliente(
               p_soggetto_id        := %L::uuid,
               p_campi              := jsonb_build_object('stato_cliente_id', %s,
                                                          'data_attivazione', script.fn_data_operativa()),
               p_billing_account_id := %s)$q$,
        (SELECT soggetto_id FROM _ba_stato),
        (SELECT COALESCE(max(s.id), 0) + 1000 FROM config.stati_cliente s),
        (SELECT billing_account_id FROM _ba_stato))),
    'E_PADRE_INESISTENTE',
    '19) un cliente che nasce con uno stato che non esiste: E_PADRE_INESISTENTE, non 23503');

SELECT is(
    pg_temp.campo_errore(format(
        $q$SELECT * FROM anagrafiche.fn_crea_cliente(
               p_soggetto_id        := %L::uuid,
               p_campi              := jsonb_build_object('stato_cliente_id', %s,
                                                          'data_attivazione', script.fn_data_operativa()),
               p_billing_account_id := %s)$q$,
        (SELECT soggetto_id FROM _ba_stato),
        (SELECT COALESCE(max(s.id), 0) + 1000 FROM config.stati_cliente s),
        (SELECT billing_account_id FROM _ba_stato))),
    'stato_cliente_id',
    '20) ... col campo stato_cliente_id');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        'UPDATE anagrafiche.clienti SET stato_cliente_id = %s WHERE id = %s',
        (SELECT COALESCE(max(s.id), 0) + 1000 FROM config.stati_cliente s),
        (SELECT cliente_id FROM _a))),
    'E_PADRE_INESISTENTE',
    '21) un cliente che passa a uno stato che non esiste: E_PADRE_INESISTENTE, non la matrice delle transizioni');

-- ============================================================
-- 22-26) Ritirato e spento
-- ============================================================
-- PGTAPG si ritira da ieri: il cliente B lo ha.
UPDATE config.tipi_garanzia
   SET obsoleto_dal = script.fn_data_operativa() - 1
 WHERE codice_interno = 'PGTAPG';

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL,
               '{"garanzia_importo": 10, "garanzia_tipo": "PGTAPG"}'::jsonb)$q$,
        (SELECT cliente_id FROM _b))),
    NULL,
    '22) il cliente col tipo ritirato si modifica nel resto e riscrive il suo tipo: il ritiro guarda il nuovo');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"garanzia_tipo": "PGTAPG"}'::jsonb)$q$,
        (SELECT cliente_id FROM _a))),
    'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
    '23) un cliente che passa a un tipo ritirato: E_CATALOGO_OBSOLETO_NUOVA_ISTANZA');

INSERT INTO config.parameter_overrides (parameter_id, overridden_value, function_name)
SELECT parametro_id, 'PGTAPG', 'anagrafiche.clienti.garanzia_tipo' FROM _f;

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT dbops.fn_pgtap_crea_cliente('garanzia ritirata', %s)$q$,
        (SELECT utility_id FROM _f))),
    'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA',
    '24) un cliente che nasce col tipo ritirato proposto dall''override: E_CATALOGO_OBSOLETO_NUOVA_ISTANZA');

DELETE FROM config.parameter_overrides o USING _f WHERE o.parameter_id = _f.parametro_id;

SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE config.tipi_garanzia SET attivo = false WHERE codice_interno = 'PGTAPG'$$),
    'E_ATTIVO_BLOCK_SI_RITIRA',
    '25) spegnere un tipo che un cliente usa: E_ATTIVO_BLOCK_SI_RITIRA (si ritira con una data)');

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT * FROM anagrafiche.fn_update_cliente(%s, NULL, '{"garanzia_tipo": "PGTAPS"}'::jsonb)$q$,
        (SELECT cliente_id FROM _a))),
    'E_ATTIVO_PADRE_NON_ATTIVO',
    '26) un cliente che passa a un tipo spento: E_ATTIVO_PADRE_NON_ATTIVO');

-- ============================================================
-- 27-29) Per ultimi: la configurazione rotta non ripiega
-- ============================================================
SELECT is(
    dbops.fn_pgtap_codice_errore(
        $$UPDATE config.parameters SET default_value = 'PGTAPNONE' WHERE code = 'GARANZIA_TIPO_PROPOSTO'$$),
    'E_PARAMETER_DEFAULT_VALUE_INVALID',
    '27) un codice che non e'' un tipo di garanzia: lo rifiuta il registro');

-- Il tipo esiste quando lo si scrive, e si toglie dopo (nessun cliente lo usa).
INSERT INTO config.tipi_garanzia (codice_interno, codice, descrizione)
VALUES ('PGTAPX', 'PGTAPX', 'pgTAP tipo che sparira''');
UPDATE config.parameters SET default_value = 'PGTAPX' WHERE code = 'GARANZIA_TIPO_PROPOSTO';
DELETE FROM config.tipi_garanzia WHERE codice_interno = 'PGTAPX';

SELECT is(
    dbops.fn_pgtap_codice_errore(format(
        $q$SELECT dbops.fn_pgtap_crea_cliente('garanzia tolta', %s)$q$,
        (SELECT utility_id FROM _f))),
    'E_DEFAULT_ERRATO',
    '28) il tipo proposto tolto dopo: E_DEFAULT_ERRATO, e il cliente non nasce con un ripiego');

UPDATE config.parameters SET default_value = '' WHERE code = 'GARANZIA_TIPO_PROPOSTO';

SELECT is(
    dbops.fn_pgtap_codice_errore($$SELECT anagrafiche.fn_garanzia_tipo_proposto('pgTAP')$$),
    'E_CONFIG_MANCANTE',
    '29) il parametro vuoto: E_CONFIG_MANCANTE, nessun ripiego');

SELECT * FROM finish();
ROLLBACK;
