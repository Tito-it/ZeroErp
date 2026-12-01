-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
-- pgtap-runner: owner
-- pgtap-runner-motivo: la cancellazione di un cliente passa solo dalla porta di manutenzione (zeroerp.maintenance_ruoli_delete), che script.fn_porta_manutenzione_aperta apre alla sola sessione del migratore; da app e' E_DELETE_NOT_ALLOWED anche con la GUC accesa
--
-- Il cliente cancellato esce dalla catena delle istanze: la sua istanza resta
-- senza precedente, e il successore si riallaccia al precedente (D-5). Sul PDP
-- e sulle fittizie, dove la chiave si legge dal cliente tolto (l'istanza da
-- sola non la dice piu').
-- Brief: brief-db-catena-istanze-pdp D-5, D-6 (Tid, 2026-12-01).
-- ChangeSet: 20_code/anagrafiche/20261129-33, 20261129-34.
-- Il resto della catena, come l'applicazione: test-catena-istanze-v1.
--
-- Elenco test (plan 4):
--   PDP P: X, Y, Z attivi in fila; Y cancellato
--   1) l'istanza di Y resta senza padre
--   2) Z punta a X
--   Fittizie, stessa chiave: K1, K2, K3 in fila; K2 cancellato
--   3) l'istanza di K2 resta senza padre
--   4) K3 punta a K1
--
-- Fixture: soggetti, PDP, istanze, BA e clienti si COSTRUISCONO. Nessuna
-- tabella del seed di primo impianto: da owner le righe restano dell'istanza.
-- ------------------------------------------------------------

BEGIN;

-- pgtap-contesto: escluso — il contesto lo apre dbops.fn_pgtap_crea_mondo_cliente
--   (azienda e operatore propri).

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(4);

-- ============================================================
-- Fixture
-- ⛔ Cio' che un builder scrive si legge in un'istruzione SEPARATA.
-- ============================================================
CREATE TEMP TABLE _t_mondo AS
SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('catena istanze cancellazione');

CREATE TEMP TABLE _cfg AS
SELECT (SELECT cc.id FROM anagrafiche.categorie_clienti cc
         WHERE cc.attivo IS TRUE ORDER BY cc.id LIMIT 1)                    AS categoria,
       (SELECT u.id FROM config.utilities u WHERE u.codice_interno = 'FONIA') AS ut_fonia;

CREATE TEMP TABLE _pdp AS
SELECT p.* FROM dbops.fn_pgtap_crea_pdp('GAS') p;

-- Un soggetto con ruolo CL per fornitura sul PDP; uno per le fittizie (la chiave).
-- ⚠️ I builder dei soggetti fanno SET CONSTRAINTS ALL IMMEDIATE in coda: si
--   chiamano PRIMA della fase differita.
CREATE TEMP TABLE _sogg AS
SELECT k, s.soggetto_id, dbops.fn_pgtap_crea_soggetto_ruolo(s.soggetto_id, 'CL') AS soggetto_ruolo_id
  FROM (SELECT k, dbops.fn_pgtap_crea_soggetto_pg('Catena cancellazione ' || k) AS soggetto_id
          FROM (VALUES ('X'), ('Y'), ('Z'), ('K')) v(k)) s;

CREATE TEMP TABLE _f (k text PRIMARY KEY, istanza_id bigint, ba_id bigint, soggetto_ruolo_id bigint);

-- Istanza e BA: sul PDP, o fittizia (p_sul_pdp false).
CREATE FUNCTION pg_temp.fornitura(p_k text, p_sogg text, p_sul_pdp boolean)
RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE
    v_sogg uuid;
    v_sr   bigint;
    v_ut   integer;
    v_ist  bigint;
    v_ba   bigint;
BEGIN
    SELECT so.soggetto_id, so.soggetto_ruolo_id INTO v_sogg, v_sr FROM _sogg so WHERE so.k = p_sogg;
    IF p_sul_pdp THEN
        SELECT x.utility_id::integer INTO v_ut FROM _pdp x;
        INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia, indirizzo_dettaglio_id, pdp_id)
        SELECT v_sogg, false, x.indirizzo_dettaglio_id, x.pdp_id FROM _pdp x
        RETURNING id INTO v_ist;
    ELSE
        v_ut := (SELECT ut_fonia FROM _cfg);
        INSERT INTO anagrafiche.istanze_utilities (soggetto_id, fittizia)
        VALUES (v_sogg, true)
        RETURNING id INTO v_ist;
    END IF;

    INSERT INTO anagrafiche.billing_account
        (istanza_utility_id, soggetto_ruolo_id, utility_id, valido_dal, categoria_cliente_id)
    VALUES (v_ist, v_sr, v_ut, script.fn_data_operativa() - 500, (SELECT categoria FROM _cfg))
    RETURNING id INTO v_ba;

    INSERT INTO _f VALUES (p_k, v_ist, v_ba, v_sr);
END
$f$;

-- Un cliente attivo sulla fornitura p_k. Le date in giorni dalla data operativa.
CREATE FUNCTION pg_temp.cliente(p_k text, p_att integer, p_chiu integer DEFAULT NULL)
RETURNS void
LANGUAGE sql AS $$
    INSERT INTO anagrafiche.clienti (billing_account_id, istanza_utility_id, soggetto_ruolo_id,
                                     stato_cliente_id, data_attivazione, data_chiusura)
    SELECT f.ba_id, f.istanza_id, f.soggetto_ruolo_id,
           (SELECT sc.id FROM config.stati_cliente sc WHERE sc.codice_interno = 'AT'),
           script.fn_data_operativa() + p_att,
           script.fn_data_operativa() + p_chiu
      FROM _f f WHERE f.k = p_k
$$;

CREATE FUNCTION pg_temp.ist(p_k text) RETURNS bigint
LANGUAGE sql AS $$ SELECT f.istanza_id FROM _f f WHERE f.k = p_k $$;

-- Il padre dell'istanza della fornitura p_k, letto come chiave di fornitura.
CREATE FUNCTION pg_temp.padre(p_k text) RETURNS text
LANGUAGE sql AS $$
    SELECT COALESCE((SELECT f2.k FROM _f f2 WHERE f2.istanza_id = iu.parent_istanza_id), '-')
      FROM anagrafiche.istanze_utilities iu
     WHERE iu.id = pg_temp.ist(p_k)
$$;

-- Cancella il cliente della fornitura p_k dalla porta di manutenzione.
CREATE FUNCTION pg_temp.cancella(p_k text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    PERFORM set_config('zeroerp.maintenance_ruoli_delete', 'on', true);
    DELETE FROM anagrafiche.clienti c
     WHERE c.billing_account_id = (SELECT f.ba_id FROM _f f WHERE f.k = p_k);
    PERFORM set_config('zeroerp.maintenance_ruoli_delete', '', true);
END
$$;

SET CONSTRAINTS ALL DEFERRED;
SELECT pg_temp.fornitura('X', 'X', true);
SELECT pg_temp.fornitura('Y', 'Y', true);
SELECT pg_temp.fornitura('Z', 'Z', true);
SELECT pg_temp.fornitura('K1', 'K', false);
SELECT pg_temp.fornitura('K2', 'K', false);
SELECT pg_temp.fornitura('K3', 'K', false);
SET CONSTRAINTS ALL IMMEDIATE;

SELECT pg_temp.cliente('X', -300, -251);
SELECT pg_temp.cliente('Y', -200, -151);
SELECT pg_temp.cliente('Z', -100);
SELECT pg_temp.cliente('K1', -300, -251);
SELECT pg_temp.cliente('K2', -200, -151);
SELECT pg_temp.cliente('K3', -100);

-- ============================================================
-- 1-2. Sul PDP: Y cancellato
-- ============================================================
SELECT pg_temp.cancella('Y');

SELECT is(pg_temp.padre('Y'), '-', '1) Y cancellato: la sua istanza resta senza padre');
SELECT is(pg_temp.padre('Z'), 'X', '2) ... e Z punta a X');

-- ============================================================
-- 3-4. Sulle fittizie: K2 cancellato
-- ============================================================
SELECT pg_temp.cancella('K2');

SELECT is(pg_temp.padre('K2'), '-', '3) K2 cancellato: la sua istanza fittizia resta senza padre');
SELECT is(pg_temp.padre('K3'), 'K1', '4) ... e K3 punta a K1 (la chiave letta dal cliente tolto)');

SELECT * FROM finish();

ROLLBACK;
