-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
--
-- Test: il RITIRO di un magazzino e di un'ubicazione (colonna obsoleto_dal):
--   si ritira solo un posto vuoto e senza niente di aperto, su un posto
--   ritirato non nasce niente di nuovo e non si registra nessun movimento,
--   e il magazzino predefinito resta in uso.
--   Oggetti: script.fn_check_magazzino_ritirabile, script.fn_magazzino_documenti_aperti,
--   i due trigger a10_guard_ritiro, i guard generici sul padre ritirato,
--   script.fn_check_riga_magazzino, magazzino.fn_scrivi_movimento, fn_apri_blocco,
--   il magazzino proposto a bolla e reso.
--
-- ⭐ I casi si COSTRUISCONO: un'azienda nuova con il suo operatore (TUTTO
--   sull'area magazzino), un magazzino per ogni storia. Gira come l'APPLICAZIONE:
--   il ritiro passa da fn_modifica_magazzino e fn_modifica_ubicazione.
--
-- Elenco test (plan 43):
--   i motivi, su M (10 pezzi in carico)
--    1) con giacenza: E_MAG_RITIRO_CON_GIACENZA
--    2) data futura: E_MAG_RITIRO_DATA_FUTURA
--    3) data prima dell'ultimo movimento: E_MAG_RITIRO_PRIMA_DI_UN_MOVIMENTO
--    4) la check ritorna TUTTI i motivi, nell'ordine
--    5) vuoto, con un blocco aperto: E_MAG_RITIRO_CON_BLOCCHI
--    6) vuoto, con un inventario in bozza: E_MAG_RITIRO_CON_DOCUMENTI_APERTI
--    7) vuoto, con una bolla in bozza: lo stesso codice
--    8) ...e il documento si nomina
--    9) vuoto e senza niente di aperto: si ritira da oggi
--   su M ritirato non nasce niente
--   10) inventario  11) rettifica  12) trasferimento in partenza  13) in arrivo
--   14) bolla in partenza  15) bolla di trasferimento in arrivo
--   16) ubicazione  17) blocco (E_MAG_MAGAZZINO_RITIRATO, dal verbo)
--   18) la check della riga mette il magazzino ritirato per primo
--   19) la descrizione di un magazzino ritirato si cambia
--   20) tolta la data, l'inventario nasce di nuovo
--   la merce in viaggio, verso N
--   21) bolla in arrivo in bozza: usa_ubicazioni si cambia
--   22) bolla partita: usa_ubicazioni no (E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO)
--   23) ...e il documento aperto e' in arrivo, con la merce in viaggio
--   24) ...e N non si ritira: E_MAG_RITIRO_CON_DOCUMENTI_APERTI
--   25) consegnata: il documento non e' piu' aperto, resta la giacenza
--   il predefinito
--   26) il predefinito non si ritira: E_MAG_PREDEFINITO_NON_IN_USO
--   27) un ritirato non si nomina predefinito: lo stesso codice
--   28) la rete sulla tabella esiste (chk_magazzini_predefinito_in_uso)
--   il reso confermato, su R
--   29) un reso confermato non tiene aperto il magazzino
--   30) annullarlo dopo il ritiro: E_RESO_ANNULLO_MERCE_USCITA, dalla check (il ritiro non e'
--       il motivo: la merce del reso e' uscita, ed e' per questo che il magazzino si e' ritirato)
--   31) un reso nuovo da quella bolla nasce senza magazzino
--   le ubicazioni, in U (SCAFFALE contiene RIPIANO)
--   32) RIPIANO con giacenza: E_MAG_RITIRO_CON_GIACENZA
--   33) SCAFFALE con RIPIANO in uso: E_MAG_RITIRO_CON_UBICAZIONI_IN_USO
--   34) vuoto RIPIANO, una riga di bozza lo nomina: E_MAG_RITIRO_CON_DOCUMENTI_APERTI
--   35) ritirati RIPIANO e poi SCAFFALE
--   36) RIPIANO non torna in uso da solo: E_MAG_UBICAZIONE_PADRE_RITIRATO
--   37) sotto SCAFFALE non nasce un'ubicazione
--   38) una riga d'inventario non nomina RIPIANO
--   39) la check della riga: UBICAZIONE_RITIRATA
--   40) tornano in uso dall'alto: SCAFFALE, poi RIPIANO
--   41) un magazzino si ritira con le sue ubicazioni ancora in uso
--   il codice
--   42) due magazzini con lo stesso codice nella stessa azienda: uq_magazzini_codice
--   43) lo stesso codice in un'altra azienda: passa
-- ------------------------------------------------------------
BEGIN;
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;
SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(43);

-- ============================================================
-- Fixture
-- ============================================================
CREATE TEMP TABLE _az AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az)); END $ctx$;
CREATE TEMP TABLE _m AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('RITM');
DO $az$
DECLARE v_u integer := (SELECT auth_user_id FROM _m);
BEGIN
    PERFORM dbops.fn_pgtap_concedi_azione(v_u, 'emetti_ddt');
    PERFORM dbops.fn_pgtap_concedi_azione(v_u, 'registra_magazzino');
    PERFORM dbops.fn_pgtap_concedi_azione(v_u, 'conferma_reso');
    PERFORM dbops.fn_pgtap_concedi_azione(v_u, 'blocca_merce');
    PERFORM dbops.fn_pgtap_concedi_livello_area(v_u, 'magazzino', 'TUTTO');
END $az$;

CREATE TEMP TABLE _fix (m bigint, b bigint, n bigint, p bigint, r bigint, u bigint,
                        scaffale bigint, ripiano bigint, art uuid, ind bigint, tipo bigint, oggi date);

-- Carica con un inventario di ieri, e svuota con una rettifica di oggi.
CREATE FUNCTION pg_temp.carica(p_mag bigint, p_art uuid, p_qta numeric, p_campi jsonb DEFAULT '{}') RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_inv bigint := dbops.fn_pgtap_crea_inventario(p_mag);
BEGIN
    PERFORM dbops.fn_pgtap_crea_riga_inventario(v_inv, p_art, p_qta, '{"costo_unitario": 5}'::jsonb || p_campi);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', v_inv, 'CONFIRM');
    PERFORM magazzino.fn_posta_inventario(v_inv);
END $$;
CREATE FUNCTION pg_temp.scarica(p_mag bigint, p_art uuid, p_qta numeric, p_campi jsonb DEFAULT '{}') RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_ret bigint := dbops.fn_pgtap_crea_rettifica(p_mag);
BEGIN
    PERFORM dbops.fn_pgtap_crea_riga_rettifica(v_ret, p_art, -p_qta, '{"motivo": "svuoto"}'::jsonb || p_campi);
    PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('RETTIFICA', v_ret, 'CONFIRM');
    PERFORM magazzino.fn_posta_rettifica(v_ret);
END $$;
-- Il codice con cui il ritiro e' rifiutato (NULL = ritirato).
CREATE FUNCTION pg_temp.ritira(p_mag bigint, p_dal date DEFAULT script.fn_data_operativa()) RETURNS text
LANGUAGE sql AS $$
    SELECT dbops.fn_pgtap_codice_errore(format('SELECT magazzino.fn_modifica_magazzino(%s, %L::jsonb)',
               p_mag, jsonb_build_object('obsoleto_dal', p_dal)))
$$;
CREATE FUNCTION pg_temp.ritira_ubi(p_mag bigint, p_ubi bigint, p_dal date) RETURNS text
LANGUAGE sql AS $$
    SELECT dbops.fn_pgtap_codice_errore(format('SELECT magazzino.fn_modifica_ubicazione(%s, %s, %L::jsonb)',
               p_mag, p_ubi, jsonb_build_object('obsoleto_dal', p_dal)))
$$;
-- Una bolla con una riga di merce.
CREATE FUNCTION pg_temp.bolla(p_tipo text, p_da bigint, p_a bigint, p_qta numeric) RETURNS bigint
LANGUAGE plpgsql AS $$
DECLARE v_ddt bigint;
BEGIN
    v_ddt := dbops.fn_pgtap_crea_ddt((SELECT billing_account_id FROM _m), (SELECT cliente_soggetto_ruolo_id FROM _m),
                                     p_tipo, p_da, p_a);
    INSERT INTO vendite.ddt_righe (ddt_id, riga_nr, articolo_id, descrizione, qta_operativa, quantita, prezzo_unitario, iva_id)
    SELECT v_ddt, 1, art, 'merce', p_qta, p_qta, CASE WHEN p_tipo = 'VENDITA' THEN 10 END,
           CASE WHEN p_tipo = 'VENDITA' THEN (SELECT i.id FROM config.iva i WHERE i.attivo ORDER BY i.id LIMIT 1) END
      FROM _fix;
    RETURN v_ddt;
END $$;

DO $fix$
DECLARE v_u bigint; v_sc bigint; v_ri bigint; v_art uuid;
BEGIN
    v_art := dbops.fn_pgtap_crea_articolo('PGT-RIT-ART', true, false, false);
    v_u   := dbops.fn_pgtap_crea_magazzino('PGT-RIT-U', true);
    v_sc  := dbops.fn_pgtap_crea_ubicazione(v_u, 'PGT-SCAFFALE');
    v_ri  := dbops.fn_pgtap_crea_ubicazione(v_u, 'PGT-RIPIANO', jsonb_build_object('parent_id', v_sc));
    INSERT INTO _fix
    SELECT dbops.fn_pgtap_crea_magazzino('PGT-RIT-M', false), dbops.fn_pgtap_crea_magazzino('PGT-RIT-B', false),
           dbops.fn_pgtap_crea_magazzino('PGT-RIT-N', false),
           dbops.fn_pgtap_crea_magazzino('PGT-RIT-P', false, '{"predefinito": true}'::jsonb),
           dbops.fn_pgtap_crea_magazzino('PGT-RIT-R', false), v_u, v_sc, v_ri, v_art,
           dbops.fn_pgtap_crea_indirizzo_dettaglio('PGT-RIT'),
           (SELECT t.id FROM config.tipi_ubicazione t WHERE t.attivo ORDER BY t.id LIMIT 1),
           script.fn_data_operativa();
    PERFORM pg_temp.carica(m, art, 10), pg_temp.carica(b, art, 10), pg_temp.carica(r, art, 5),
            pg_temp.carica(u, art, 3, jsonb_build_object('ubicazione_id', ripiano))
       FROM _fix;
END $fix$;

-- ============================================================
-- 1-9 I motivi
-- ============================================================
SELECT is(pg_temp.ritira(m), 'E_MAG_RITIRO_CON_GIACENZA', '1) con giacenza non si ritira') FROM _fix;
SELECT is(pg_temp.ritira(m, oggi + 1), 'E_MAG_RITIRO_DATA_FUTURA', '2) il ritiro non si programma') FROM _fix;
SELECT is(pg_temp.ritira(m, oggi - 30), 'E_MAG_RITIRO_PRIMA_DI_UN_MOVIMENTO', '3) la data non precede l''ultimo movimento') FROM _fix;

CREATE TEMP TABLE _bl AS SELECT magazzino.fn_apri_blocco(m, art, 1, NULL, 'fiera') AS blocco FROM _fix;
CREATE TEMP TABLE _bz AS SELECT dbops.fn_pgtap_crea_inventario(m) AS inv FROM _fix;
SELECT is(
    (SELECT string_agg(x.motivo ->> 'reason', ',' ORDER BY x.ord)
       FROM _fix, jsonb_array_elements(script.fn_check_magazzino_ritirabile(m, NULL, oggi - 30))
                  WITH ORDINALITY AS x(motivo, ord)),
    'RITIRO_PRIMA_DI_UN_MOVIMENTO,RITIRO_CON_GIACENZA,RITIRO_CON_BLOCCHI,RITIRO_CON_DOCUMENTI_APERTI',
    '4) la check ritorna tutti i motivi: data, merce, blocchi, documenti');

DO $l$ BEGIN PERFORM magazzino.fn_libera_blocco((SELECT blocco FROM _bl), 'si svuota'); END $l$;
DO $v$ BEGIN PERFORM pg_temp.scarica(m, art, 10) FROM _fix; END $v$;
CREATE TEMP TABLE _bl2 AS SELECT magazzino.fn_apri_blocco(m, art, 1, NULL, 'fiera') AS blocco FROM _fix;
SELECT is(pg_temp.ritira(m), 'E_MAG_RITIRO_CON_BLOCCHI', '5) un blocco aperto ferma il ritiro') FROM _fix;
DO $l$ BEGIN PERFORM magazzino.fn_libera_blocco((SELECT blocco FROM _bl2), 'si svuota'); END $l$;

SELECT is(pg_temp.ritira(m), 'E_MAG_RITIRO_CON_DOCUMENTI_APERTI', '6) un inventario in bozza ferma il ritiro') FROM _fix;
DO $a$ BEGIN PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', (SELECT inv FROM _bz), 'CANCEL'); END $a$;

CREATE TEMP TABLE _dm AS SELECT pg_temp.bolla('VENDITA', m, NULL, 1) AS ddt FROM _fix;
SELECT is(pg_temp.ritira(m), 'E_MAG_RITIRO_CON_DOCUMENTI_APERTI', '7) una bolla in bozza ferma il ritiro') FROM _fix;
SELECT is(
    (SELECT string_agg(d.famiglia || '|' || d.lato || '|' || d.merce_in_viaggio || '|' || (d.documento_id = (SELECT ddt FROM _dm)), ';')
       FROM _fix, script.fn_magazzino_documenti_aperti(m) d),
    'DDT_VENDITA|PARTENZA|false|true',
    '8) ...e l''unico documento aperto e'' quella bolla');
DO $a$ BEGIN PERFORM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _dm), 'ANNULLATO'); END $a$;

SELECT is(pg_temp.ritira(m), NULL, '9) vuoto e senza niente di aperto: si ritira da oggi') FROM _fix;

-- ============================================================
-- 10-20 Su M ritirato
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore(format(x.sql, VARIADIC ARRAY[f.m, f.b]::text[])), x.atteso, x.frase)
  FROM _fix f
 CROSS JOIN (VALUES
    (1, 'SELECT dbops.fn_pgtap_crea_inventario(%1$s)',            'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '10) inventario'),
    (2, 'SELECT dbops.fn_pgtap_crea_rettifica(%1$s)',             'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '11) rettifica'),
    (3, 'SELECT dbops.fn_pgtap_crea_trasferimento(%1$s, %2$s)',   'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '12) trasferimento in partenza'),
    (4, 'SELECT dbops.fn_pgtap_crea_trasferimento(%2$s, %1$s)',   'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '13) trasferimento in arrivo'),
    (5, 'SELECT pg_temp.bolla(''VENDITA'', %1$s, NULL, 1)',       'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '14) bolla in partenza'),
    (6, 'SELECT pg_temp.bolla(''TRASFERIMENTO'', %2$s, %1$s, 1)', 'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '15) bolla di trasferimento in arrivo'),
    (7, 'SELECT dbops.fn_pgtap_crea_ubicazione(%1$s, ''PGT-X'')', 'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '16) ubicazione'),
    (8, 'SELECT magazzino.fn_apri_blocco(%1$s, (SELECT art FROM _fix), 1, NULL, ''x'')', 'E_MAG_MAGAZZINO_RITIRATO', '17) blocco')
 ) AS x(ord, sql, atteso, frase)
 ORDER BY x.ord;

SELECT is((SELECT script.fn_check_riga_magazzino(m, art) -> 0 ->> 'reason' FROM _fix), 'MAGAZZINO_RITIRATO',
          '18) la check della riga mette il magazzino ritirato per primo');
SELECT is(dbops.fn_pgtap_codice_errore(format('SELECT magazzino.fn_modifica_magazzino(%s, ''{"descrizione": "chiuso"}'')', m)),
          NULL, '19) la descrizione di un magazzino ritirato si cambia') FROM _fix;
DO $t$ BEGIN PERFORM magazzino.fn_modifica_magazzino(m, '{"obsoleto_dal": null}'::jsonb) FROM _fix; END $t$;
SELECT is(dbops.fn_pgtap_codice_errore(format('SELECT dbops.fn_pgtap_crea_inventario(%s)', m)), NULL,
          '20) tolta la data, l''inventario nasce di nuovo') FROM _fix;

-- ============================================================
-- 21-25 La merce in viaggio verso N
-- ============================================================
CREATE TEMP TABLE _tr AS SELECT pg_temp.bolla('TRASFERIMENTO', b, n, 4) AS ddt FROM _fix;
CREATE FUNCTION pg_temp.grana(p_usa boolean) RETURNS text LANGUAGE sql AS $$
    SELECT dbops.fn_pgtap_codice_errore(format('SELECT magazzino.fn_modifica_magazzino(%s, %L::jsonb)', n,
               jsonb_build_object('usa_ubicazioni', p_usa))) FROM _fix $$;
SELECT is(format('%s|%s', pg_temp.grana(true), pg_temp.grana(false)), '|',
          '21) bolla in arrivo in bozza: usa_ubicazioni si cambia, e torna indietro');
DO $e$ BEGIN PERFORM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _tr), 'EMESSO'); END $e$;
SELECT is(pg_temp.grana(true), 'E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO', '22) bolla partita: usa_ubicazioni non si cambia');
SELECT is((SELECT string_agg(d.famiglia || '|' || d.lato || '|' || d.merce_in_viaggio, ';')
             FROM _fix, script.fn_magazzino_documenti_aperti(n) d),
          'DDT_VENDITA|ARRIVO|true', '23) il documento aperto e'' in arrivo, con la merce in viaggio');
SELECT is(pg_temp.ritira(n), 'E_MAG_RITIRO_CON_DOCUMENTI_APERTI', '24) ...e il magazzino d''arrivo non si ritira') FROM _fix;
DO $e$ BEGIN
    PERFORM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _tr), 'SPEDITO');
    PERFORM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _tr), 'CONSEGNATO');
END $e$;
SELECT is((SELECT string_agg(x ->> 'reason', ',') FROM _fix, jsonb_array_elements(script.fn_check_magazzino_ritirabile(n, NULL, oggi)) x),
          'RITIRO_CON_GIACENZA', '25) consegnata: il documento non e'' piu'' aperto, resta la giacenza');

-- ============================================================
-- 26-28 Il predefinito
-- ============================================================
SELECT is(pg_temp.ritira(p), 'E_MAG_PREDEFINITO_NON_IN_USO', '26) il predefinito non si ritira') FROM _fix;
CREATE TEMP TABLE _v AS SELECT dbops.fn_pgtap_crea_magazzino('PGT-RIT-V', false) AS v;
DO $v$ BEGIN
    PERFORM magazzino.fn_modifica_magazzino((SELECT v FROM _v), jsonb_build_object('obsoleto_dal', oggi)) FROM _fix;
    PERFORM magazzino.fn_modifica_magazzino(p, '{"predefinito": false}'::jsonb) FROM _fix;
END $v$;
SELECT is(dbops.fn_pgtap_codice_errore(format('SELECT magazzino.fn_modifica_magazzino(%s, ''{"predefinito": true}'')', v)),
          'E_MAG_PREDEFINITO_NON_IN_USO', '27) un ritirato non si nomina predefinito') FROM _v;
SELECT ok(EXISTS (SELECT 1 FROM pg_constraint c WHERE c.conname = 'chk_magazzini_predefinito_in_uso' AND c.conrelid = 'magazzino.magazzini'::regclass AND c.convalidated),
          '28) la rete sulla tabella c''e'' ed e'' valida');

-- ============================================================
-- 29-31 Il reso confermato
-- ============================================================
CREATE TEMP TABLE _rd AS SELECT pg_temp.bolla('VENDITA', r, NULL, 4) AS ddt FROM _fix;
DO $e$ BEGIN
    PERFORM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _rd), 'EMESSO');
    PERFORM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _rd), 'SPEDITO');
    PERFORM vendite.fn_cambia_stato_ddt((SELECT ddt FROM _rd), 'CONSEGNATO');
END $e$;
CREATE TEMP TABLE _rs AS SELECT * FROM dbops.fn_pgtap_crea_reso('RITM', (SELECT ddt FROM _rd), 2);
DO $v$ BEGIN PERFORM pg_temp.scarica(r, art, 3) FROM _fix; END $v$;
SELECT is(pg_temp.ritira(r), NULL, '29) un reso confermato non tiene aperto il magazzino') FROM _fix;
-- Un ritirato ha saldo zero: la merce del reso e' gia' uscita, e il primo motivo e' quello
--   (script.fn_check_reso_annullabile, letta da vendite.fn_annulla_reso).
SELECT is(dbops.fn_pgtap_codice_errore(format('SELECT vendite.fn_annulla_reso(%s)', reso_id)),
          'E_RESO_ANNULLO_MERCE_USCITA', '30) annullarlo dopo il ritiro: lo dice la merce uscita') FROM _rs;
CREATE TEMP TABLE _rn AS SELECT * FROM dbops.fn_pgtap_crea_reso('RITM', (SELECT ddt FROM _rd), 1, p_stato_codice_interno => 'DRAFT');
SELECT is((SELECT x.magazzino_id FROM vendite.resi x JOIN _rn ON _rn.reso_id = x.id), NULL,
          '31) un reso nuovo da quella bolla nasce senza magazzino');

-- ============================================================
-- 32-41 Le ubicazioni
-- ============================================================
SELECT is(pg_temp.ritira_ubi(u, ripiano, oggi), 'E_MAG_RITIRO_CON_GIACENZA', '32) un ripiano con giacenza non si ritira') FROM _fix;
SELECT is(pg_temp.ritira_ubi(u, scaffale, oggi), 'E_MAG_RITIRO_CON_UBICAZIONI_IN_USO', '33) uno scaffale col ripiano in uso non si ritira') FROM _fix;
DO $v$ BEGIN PERFORM pg_temp.scarica(u, art, 3, jsonb_build_object('ubicazione_id', ripiano)) FROM _fix; END $v$;
CREATE TEMP TABLE _iu AS SELECT dbops.fn_pgtap_crea_inventario(u) AS inv FROM _fix;
CREATE TEMP TABLE _iur AS SELECT dbops.fn_pgtap_crea_riga_inventario(inv, art, 1, jsonb_build_object('ubicazione_id', ripiano)) AS riga FROM _iu, _fix;
SELECT is(pg_temp.ritira_ubi(u, ripiano, oggi), 'E_MAG_RITIRO_CON_DOCUMENTI_APERTI', '34) una riga di bozza nomina il ripiano') FROM _fix;
DO $a$ BEGIN PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', (SELECT inv FROM _iu), 'CANCEL'); END $a$;
CREATE TEMP TABLE _ri (esito text);
DO $r$ BEGIN INSERT INTO _ri SELECT pg_temp.ritira_ubi(u, ripiano, oggi) FROM _fix; END $r$;
DO $r$ BEGIN INSERT INTO _ri SELECT pg_temp.ritira_ubi(u, scaffale, oggi) FROM _fix; END $r$;
SELECT is((SELECT count(*) FILTER (WHERE esito IS NULL) FROM _ri), 2::bigint, '35) ritirati il ripiano e poi lo scaffale');
SELECT is(pg_temp.ritira_ubi(u, ripiano, NULL), 'E_MAG_UBICAZIONE_PADRE_RITIRATO', '36) il ripiano non torna in uso da solo') FROM _fix;
SELECT is(dbops.fn_pgtap_codice_errore(format('SELECT dbops.fn_pgtap_crea_ubicazione(%s, ''PGT-Y'', ''{"parent_id": %s}'')', u, scaffale)),
          'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '37) sotto uno scaffale ritirato non nasce un''ubicazione') FROM _fix;
CREATE TEMP TABLE _iu2 AS SELECT dbops.fn_pgtap_crea_inventario(u) AS inv FROM _fix;
SELECT is(dbops.fn_pgtap_codice_errore(format('SELECT dbops.fn_pgtap_crea_riga_inventario(%s, %L, 1, ''{"ubicazione_id": %s}'')', inv, art, ripiano)),
          'E_CATALOGO_OBSOLETO_NUOVA_ISTANZA', '38) una riga d''inventario non nomina un ripiano ritirato') FROM _iu2, _fix;
SELECT is((SELECT script.fn_check_riga_magazzino(u, art, p_ubicazione_id => ripiano) -> 0 ->> 'reason' FROM _fix),
          'UBICAZIONE_RITIRATA', '39) la check della riga: UBICAZIONE_RITIRATA');
CREATE TEMP TABLE _to (esito text);
DO $r$ BEGIN INSERT INTO _to SELECT pg_temp.ritira_ubi(u, scaffale, NULL) FROM _fix; END $r$;
DO $r$ BEGIN INSERT INTO _to SELECT pg_temp.ritira_ubi(u, ripiano, NULL) FROM _fix; END $r$;
SELECT is((SELECT count(*) FILTER (WHERE esito IS NULL) FROM _to), 2::bigint, '40) tornano in uso dall''alto');
DO $a$ BEGIN PERFORM dbops.fn_pgtap_cambia_stato_documento_interno('INVENTARIO', (SELECT inv FROM _iu2), 'CANCEL'); END $a$;
SELECT is(pg_temp.ritira(u), NULL, '41) un magazzino si ritira con le sue ubicazioni ancora in uso') FROM _fix;

-- ============================================================
-- 42-43 Il codice
-- ============================================================
SELECT is(dbops.fn_pgtap_codice_errore('SELECT dbops.fn_pgtap_crea_magazzino(''PGT-RIT-M'')'), 'uq_magazzini_codice',
          '42) due magazzini con lo stesso codice nella stessa azienda');
CREATE TEMP TABLE _az2 AS SELECT * FROM dbops.fn_pgtap_crea_emittente_operatore();
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore((SELECT auth_user_id FROM _az2)); END $ctx$;
SELECT is(dbops.fn_pgtap_codice_errore('SELECT dbops.fn_pgtap_crea_magazzino(''PGT-RIT-M'')'), NULL,
          '43) lo stesso codice in un''altra azienda');

SELECT * FROM finish();
ROLLBACK;
