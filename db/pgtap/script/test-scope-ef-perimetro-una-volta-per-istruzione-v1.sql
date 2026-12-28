-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP per Zero ERP
-- Copyright (C) 2026 Tid (Michele Carlo Titini)
--
-- Rilasciato sotto GNU AGPLv3 o versione successiva.
-- Vedi LICENSE.md per il testo completo della licenza.
-- ------------------------------------------------------------
--
-- Test: le policy ef_whitelist dirette calcolano il perimetro dell'operatore
--       UNA volta per istruzione, non una volta per riga.
--       changeSet 20261018-16..-21, forma a una sottoquery 20261018-24..-29
--       (D-3b-2, D-3b-2c di brief-db-plancache-funzioni-con-query-incorporate
--       §5quinquies). Rev 2026-10-21 (20261021-24..-27, brief-db-perimetro-una-
--       volta-famiglie-residue P-1 e P-3): gli smistatori dei padri delle note
--       (fn_scope_note_ef_perimetro, fn_scope_note_magazzino_ef_perimetro) sono
--       funzioni di scope col perimetro come fn_scope_ef_perimetro, e via_coppia
--       e' uscita dalle policy: il debito del test 5 e' a zero.
--
-- ⛔ IL PUNTO DI QUESTO FILE. Il perimetro (super admin, veste utilizzabile,
--   whitelist, emittente attivo) non dipende dalla riga. Con
--   script.fn_scope_ef_whitelist(utente, emittente) la canonica plpgsql lo
--   ricalcolava a ogni riga letta. Ora la policy chiama
--   script.fn_scope_ef_perimetro(perimetro, emittente) con il perimetro
--   (script.fn_get_emittenti_scope_pk_ids) in UNA SOTTOQUERY NON CORRELATA:
--   PostgreSQL la valuta una volta per istruzione (InitPlan), e per riga
--   resta la funzione di scope, pura (~1,5 µs).
--   ⭐ Rev 2026-10-18 (D-3b-2c): UNA sottoquery, non due. Con due (la forma
--   di -19, per farsi incorporare) il perimetro si calcolava due volte per
--   istruzione, e le letture di una riga pagavano il doppio.
--   Le risposte restano le stesse (lo dicono i pgTAP della canonica e
--   script/test-fn-get-emittenti-scope-pk-ids-and-parity): se ne accorge solo
--   il tempo. Per questo il presidio guarda la FORMA e il PIANO.
--
-- ⚠️ TRE MODI DI ROMPERLA SENZA ERRORE, e i test 3 e 4 li vedono:
--   - una policy che passa il perimetro come espressione e non come
--     sottoquery: torna per riga (test 3);
--   - la canonica o il perimetro chiamati per riga nel Filter (test 4);
--   - il perimetro calcolato PIU' di una volta per policy, tornando alla
--     forma a due sottoquery (test 3: la prima sottoquery e' il perimetro,
--     non un «IS NULL» su di lui).
--   ⚠️ Nel PIANO il perimetro puo' comparire piu' volte, ed e' giusto: una
--   per policy applicata. Le policy di soggetti_titoli_iva_ambiti e
--   _movimenti fanno un EXISTS sul titolo padre, che ha la sua policy.
--
-- ⭐ «Funzione di scope col perimetro» = fn_scope_ef_perimetro e gli
--   smistatori delle note che lo ricevono (fn_scope_note_*ef_perimetro): la
--   stessa forma, il perimetro come primo argomento in una sottoquery. Lo
--   dice la regex _perimetro qui sotto, una per tutti i test.
--   Rev 2026-10-21 (giro 5, 20261021-41): e fn_scope_email_ambito_perimetro, a
--   cui la policy passa in sottoquery le quattro risposte su chi guarda.
--   Rev 2026-11-07 (20261107-52, giro 5 di brief-db-revisione-dbops): e
--   fn_scope_coda_lavori_perimetro, la stessa forma con tre risposte.
--   Rev 2026-10-21 (giro 4, 20261021-38): e gli smistatori delle note di
--   cliente e shop (fn_scope_note_cliente_perimetro, fn_scope_note_shop_perimetro).
--   Rev 2026-10-21 (20261021-29..-32, giro 2): anche fn_scope_sr_perimetro, la
--   forma delle vesti di CONTROPARTE (cliente, shop, fornitore): il perimetro
--   e' il soggetto dell'identita' (fn_get_identita_sr_perimetro), per riga il
--   soggetto della riga (fn_resolve_controparte_sr_id).
--   Rev 2026-12-04 (brief-db-accessi-area-clienti §5.13, lotto G7): la veste
--   CLIENTE e' per azienda, e il suo perimetro sono i CONTI
--   (20261203-28 … -34): fn_scope_ba_perimetro riceve in sottoquery
--   fn_get_identita_ba_perimetro, e per riga il conto della riga
--   (fn_resolve_controparte_ba_id); lo smistatore delle note del cliente lo
--   riceve uguale. ⛔ Prima di questa revisione la regex non conosceva `ba`, e
--   le 22 policy del cliente stavano fuori dai test 1, 3 e 4 senza che niente lo
--   dicesse. fn_scope_note_shop_perimetro e' ritirata (20261203-34): esce
--   dalla regex; il test 6 continua a rifiutarne il nome.
--   Rev 2026-12-26 (20261226-03, -17): e fn_scope_ruolo_perimetro, la riga che puo'
--   essere di piu' aziende (i figli del ruolo cliente).
--
-- Elenco test (plan 9):
--  1) la derivazione non e' cieca: ci sono policy che chiamano una funzione
--     di scope col perimetro
--  2) ⭐ nessuna policy chiama piu' fn_scope_ef_whitelist( — la forma per riga
--  3) ogni chiamata a una funzione di scope col perimetro in una policy
--     riceve il perimetro in UNA sottoquery (non la forma a due, con «IS NULL»)
--  4) ⭐ il PIANO di ogni tabella con quelle policy: il perimetro in InitPlan,
--     nessuna funzione della catena nel Filter
--  5) ⭐ nessuna policy chiama un adattatore fn_scope_ef_whitelist_via_*, ne'
--     script.fn_scope_ef_via che fa la stessa domanda per ogni chiave (la
--     canonica per riga, e sotto la policy del padre), ne' uno smistatore delle
--     note che li chiama (fn_scope_note_*ef_whitelist): l'emittente per riga
--     lo da' script.fn_resolve_emittente_fiscale_id, il billing account
--     script.fn_get_ba_emittente_sr_id col perimetro in convenzione SR (giro
--     1b, 20261018-31..-33; ondata 2, 20261018-48..-51), il BA di una coppia
--     script.fn_get_ba_id_da_coppia (20261021-24..-26). Il debito dichiarato
--     e' a zero dal 2026-10-21: chi ne aggiunge uno a una policy fa rosso.
--     ⚠️ Prima le note non le vedeva: il loro nome non era fn_scope_ef_whitelist_via_*.
--  6) ⭐ le funzioni di scope di CONTROPARTE che calcolano il perimetro per riga
--     (identita', veste, veste utilizzabile a ogni riga) non stanno in nessuna
--     policy, salvo quelle DICHIARATE qui per nome: il debito dei giri
--     successivi del brief, che deve solo calare.
--  7) ⭐ il test di ruolo (app.ruolo_applicativo) sta in una sottoquery in
--     ogni policy, USING e WITH CHECK, senza eccezioni
--  8) ⭐ la stima: su una tabella sotto policy il test di ruolo in sottoquery
--     non riduce la stima a una manciata di righe, scritto nudo si'
--  9) ⭐ le VISTE che filtrano da se' il perimetro dell'operatore: nel PIANO
--     nessuna lo calcola in un filtro o in una condizione di join
--
-- ⭐ Rev 2026-12-10 (20261209-35, stesso brief, §8): il test 9. Una vista puo'
--   avere il perimetro nel corpo, e il difetto e' lo stesso della policy.
--   ⛔ Guarda il piano e NON il testo: una LATERAL con la chiamata nuda si
--   stampa «( SELECT script.fn_get_emittenti_scope_sr_ids(…) AS sr_ids)», cioe'
--   comincia gia' come una sottoquery, ma il pianificatore la appiattisce e la
--   porta nel Filter della tabella.
--
-- ⭐ Rev 2026-12-09 (20261209-01 … -12, brief-db-policy-test-di-ruolo-una-
--   volta-per-istruzione, Q-TR-3): anche la VESTE si calcola una volta per
--   istruzione. Scritto nudo, current_setting('app.ruolo_applicativo', true)
--   = 'X' costa poco per riga, ma sotto una policy il pianificatore lo stima
--   come un'uguaglianza qualunque (lo 0,5% delle righe): ogni tabella sotto
--   policy risultava stimata a una manciata di righe, e i piani con piu'
--   tabelle sotto policy degeneravano in cicli annidati. In sottoquery e' un
--   parametro calcolato una volta. Lo guardano tre test: il 7 sul testo (ogni
--   occorrenza preceduta da «( SELECT (»), il 4 sul piano (la veste non sta in
--   un Filter per riga), l'8 sulla conseguenza (la stima).
-- ------------------------------------------------------------

BEGIN;

-- ⚠️ Vincoli DIFFERITI: scattano al COMMIT, e qui il COMMIT non arriva mai.
SET CONSTRAINTS ALL IMMEDIATE;

-- Contesto applicativo: il test gira come gira l'applicazione (OPERATORE + RLS).
DO $ctx$ BEGIN PERFORM script.fn_pgtap_set_contesto_operatore(); END $ctx$;

SELECT plan(9);

-- La funzione di scope col perimetro, in tutte le sue forme (vedi testata).
CREATE TEMP TABLE _re AS SELECT 'fn_scope_((note_|note_magazzino_)?ef|sr|ba|ruolo|soggetto|note_cliente|email_ambito|coda_lavori)_perimetro\('::text AS perimetro;

-- ⚠️ Il DEBITO di controparte (test 6): le funzioni di scope che calcolano
--   ancora il perimetro dell'identita' per riga, curate dai giri successivi
--   del brief. Un elenco solo, letto dai test 4 e 6: chi ne cura una la toglie
--   da qui.
CREATE TEMP TABLE _debito_controparte (nome text);
  -- Rev 2026-10-21: uscite le tre fn_scope_cliente_ownership* (giro 3,
  --   20261021-35), le tre fn_scope_shop_via_* e gli smistatori delle note di
  --   cliente e shop (giro 4, 20261021-39), fn_scope_fornitore_ownership e
  --   fn_scope_email_ambito (giro 5, 20261021-43). ⭐ Il debito e' a ZERO: la
  --   tabella resta, VUOTA, perche' i test 4 e 6 non ammettano piu' nessuno.
  --   Chi ne aggiunge uno lo fa con un INSERT qui, e con la sua ragione.

-- Le policy, con il testo di USING e WITH CHECK insieme.
CREATE TEMP TABLE _pol AS
SELECT p.polrelid AS rel, p.polname,
       coalesce(pg_get_expr(p.polqual, p.polrelid), '') || ' '
       || coalesce(pg_get_expr(p.polwithcheck, p.polrelid), '') AS testo
  FROM pg_policy p;

SELECT ok(
  (SELECT count(*) FROM _pol, _re WHERE testo ~ _re.perimetro) > 0,
  format('1) %s policy su %s tabelle chiamano una funzione di scope col perimetro (la derivazione vede)',
         (SELECT count(*) FROM _pol, _re WHERE testo ~ _re.perimetro),
         (SELECT count(DISTINCT rel) FROM _pol, _re WHERE testo ~ _re.perimetro)));

SELECT is(
  (SELECT coalesce(string_agg(rel::regclass::text || '.' || polname, ', ' ORDER BY 1), '')
     FROM _pol WHERE testo ~ 'fn_scope_ef_whitelist\('),
  '',
  '2) nessuna policy chiama fn_scope_ef_whitelist( (il perimetro per riga)');

-- Ogni occorrenza di una funzione di scope col perimetro e' seguita dalla
-- sottoquery: il catalogo stampa una sottoquery come «( SELECT».
SELECT is(
  (SELECT coalesce(string_agg(rel::regclass::text || '.' || polname, ', ' ORDER BY 1), '')
     FROM _pol, _re
    WHERE (SELECT count(*) FROM regexp_matches(testo, _re.perimetro, 'g'))
       <> (SELECT count(*) FROM regexp_matches(testo, _re.perimetro || '\( SELECT', 'g'))
       -- la forma a due sottoquery (D-3b-2c): la prima era «(SELECT (perimetro IS NULL))»
       OR testo ~ (_re.perimetro || '\( SELECT \(')),
  '',
  '3) ogni chiamata a una funzione di scope col perimetro in una policy riceve il perimetro in una sottoquery sola');

-- ============================================================
-- 4) ⭐ Il PIANO. EXPLAIN (senza ANALYZE: non esegue niente) di SELECT * su
--    ogni tabella con quelle policy. Come app la policy si applica; da
--    owner no, finche' FORCE e' spento: lo si accende DENTRO la
--    transazione (linee-guida-sql §10.5), e il ROLLBACK lo spegne.
-- ============================================================
CREATE TEMP TABLE _piano (tabella regclass, riga text);

DO $piani$
DECLARE
    v_tab  regclass;
    v_riga text;
BEGIN
    FOR v_tab IN
        SELECT DISTINCT c.oid::regclass
          FROM _pol x
          JOIN pg_class c ON c.oid = x.rel
         WHERE x.testo ~ (SELECT perimetro FROM _re)
           -- Solo dove la RLS e' accesa: una policy inerte la vede
           --   dbops.vw_rls_perimetro_scoperto (rls/test-rls-perimetro-scoperto).
           AND c.relrowsecurity
           AND has_schema_privilege(c.relnamespace, 'USAGE')
           AND has_table_privilege(c.oid, 'SELECT')
    LOOP
        IF NOT row_security_active(v_tab)
           AND pg_has_role(current_user,
                           (SELECT relowner FROM pg_class WHERE oid = v_tab), 'MEMBER') THEN
            EXECUTE format('ALTER TABLE %s FORCE ROW LEVEL SECURITY', v_tab);
        END IF;
        FOR v_riga IN EXECUTE format('EXPLAIN (VERBOSE) SELECT * FROM %s', v_tab) LOOP
            INSERT INTO _piano VALUES (v_tab, v_riga);
        END LOOP;
    END LOOP;
END
$piani$;

SELECT is(
  (SELECT coalesce(string_agg(t::text, ', ' ORDER BY t::text), '')
     FROM (SELECT tabella AS t FROM _piano
            GROUP BY tabella
           HAVING NOT bool_or(riga ~ 'InitPlan')
               OR bool_or(riga ~ 'Filter' AND riga ~ 'fn_get_emittenti_scope_pk_ids\(|fn_get_emittenti_scope_sr_ids\(|fn_check_user_emittente_scope\(')
               -- Rev 2026-12-09: la veste nel Filter e' un test per riga, stimato
               --   come un'uguaglianza qualunque (test 7 e 8).
               --   Rev 2026-12-24: la veste la legge script.fn_ruolo_applicativo_di_sessione.
               OR bool_or(riga ~ 'Filter' AND riga ~ 'fn_ruolo_applicativo_di_sessione\(|current_setting\(''app\.ruolo_applicativo''')
               -- La catena di controparte (giro 2), salvo sulle tabelle con una
               --   policy nel debito dichiarato: li' e' ancora per riga, ed e' detto.
               --   Rev 2026-12-04: e quella del cliente sui conti (fn_get_identita_ba_perimetro).
               OR (bool_or(riga ~ 'Filter' AND riga ~ 'fn_get_identita_sr_perimetro\(|fn_get_identita_ba_perimetro\(|fn_get_identita_soggetti_perimetro\(|fn_veste_utilizzabile\(')
                   AND NOT EXISTS (SELECT 1 FROM _pol p, _debito_controparte d
                                    WHERE p.rel = tabella AND p.testo ~ (d.nome || '\(')))) x),
  '',
  format('4) %s tabelle: il perimetro e'' in InitPlan e nessuna funzione della catena e'' nel Filter per riga',
         (SELECT count(DISTINCT tabella) FROM _piano)));

-- ============================================================
-- 5) Gli adattatori e gli smistatori per riga nelle policy. Il debito
--    dichiarato e' a zero dal 2026-10-21 (20261021-26): l'ultimo era
--    via_coppia, la cui chiave e' una coppia di colonne; ora la policy chiede
--    il BA a script.fn_get_ba_id_da_coppia.
-- ============================================================
SELECT is(
  (SELECT coalesce(string_agg(DISTINCT m[1], ', ' ORDER BY m[1]), '')
     FROM _pol, regexp_matches(testo, '(fn_scope_ef_whitelist_via_\w+|fn_scope_ef_via|fn_scope_note_\w*ef_whitelist)\(', 'g') m),
  '',
  '5) nessuna policy chiama un adattatore via_*, fn_scope_ef_via ne'' uno smistatore delle note per riga');

-- ============================================================
-- 6) Le funzioni di scope di controparte per riga. ⚠️ L'elenco e' il DEBITO
--    dei giri successivi (brief-db-perimetro-una-volta-famiglie-residue §2):
--    chi ne cura una la toglie anche da qui; una policy nuova che ne chiama
--    una fuori elenco fa rosso. La famiglia del cliente portale
--    (fn_scope_ba_ownership, _via_fattura, _via_fattura_sdi) e' uscita col
--    giro 2 (20261021-32), quella del cliente (fn_scope_cliente_ownership,
--    _via_ordine, _via_ordine_riga) col giro 3 (20261021-35), lo shop e le
--    note di cliente e shop col giro 4 (20261021-39).
-- ============================================================
SELECT is(
  (SELECT coalesce(string_agg(DISTINCT m[1], ', ' ORDER BY m[1]), '')
     FROM _pol, regexp_matches(testo,
            '(fn_scope_ba_ownership\w*|fn_scope_cliente_ownership\w*|fn_scope_shop_via_\w+|fn_scope_fornitore_ownership|fn_scope_note_cliente|fn_scope_note_shop|fn_scope_email_ambito)\(', 'g') m
    WHERE m[1] NOT IN (SELECT nome FROM _debito_controparte)),
  '',
  '6) nessuna policy chiama una funzione di scope di controparte per riga fuori dal debito dichiarato');

-- ============================================================
-- 7) ⭐ La veste in una sottoquery, in ogni policy. La veste la legge
--    script.fn_ruolo_applicativo_di_sessione (Rev 2026-12-24), e il catalogo
--    stampa la forma giusta come
--    «( SELECT (script.fn_ruolo_applicativo_di_sessione('…'::text) = …»:
--    ogni chiamata della sede deve esserlo. Nessuna eccezione. Lo schema e'
--    facoltativo nella regex: il deparse lo omette quando `script` e' nel
--    search_path di chi legge.
--    Che nessuna policy legga la GUC da se' lo dice
--    script/test-sedi-veste-e-identita-di-sessione-v1.
--    ⚠️ Se nessuna policy legge la veste il test e' rosso: la derivazione
--    sarebbe cieca, non verde.
-- ============================================================
SELECT is(
  (SELECT CASE WHEN count(*) FILTER (WHERE testo ~ 'fn_ruolo_applicativo_di_sessione\(') = 0
               THEN 'nessuna policy legge la veste: la derivazione e'' cieca'
               ELSE coalesce(string_agg(rel::regclass::text || '.' || polname, ', ' ORDER BY 1)
                               FILTER (WHERE (SELECT count(*) FROM regexp_matches(testo, 'fn_ruolo_applicativo_di_sessione\(', 'g'))
                                          <> (SELECT count(*) FROM regexp_matches(testo, '\( SELECT \((script\.)?fn_ruolo_applicativo_di_sessione\(', 'g'))),
                             '')
          END
     FROM _pol),
  '',
  format('7) %s policy leggono la veste, e tutte in una sottoquery (calcolata una volta per istruzione)',
         (SELECT count(*) FROM _pol WHERE testo ~ 'fn_ruolo_applicativo_di_sessione\(')));

-- ============================================================
-- 8) ⭐ La conseguenza, costruita: due tabelle uguali, due policy che
--    differiscono solo nella grafia del test di ruolo. Nuda, il pianificatore
--    la stima come un'uguaglianza qualunque (0,5%); in sottoquery come un
--    parametro booleano (1/2). Si confrontano le due stime fra loro, non con
--    un numero: i default possono cambiare con la versione di PostgreSQL.
--    FORCE perche' chi crea la tabella ne e' il proprietario; un ruolo che
--    passa sopra la RLS (superuser, BYPASSRLS) non vedrebbe le policy, e il
--    test lo dice invece di confrontare due piani senza policy.
-- ============================================================
CREATE TEMP TABLE _stima_nuda  (id integer);
CREATE TEMP TABLE _stima_sotto (id integer);
INSERT INTO _stima_nuda  SELECT g FROM generate_series(1, 1000) g;
INSERT INTO _stima_sotto SELECT g FROM generate_series(1, 1000) g;
ANALYZE _stima_nuda;
ANALYZE _stima_sotto;
ALTER TABLE _stima_nuda  ENABLE ROW LEVEL SECURITY;
ALTER TABLE _stima_nuda  FORCE ROW LEVEL SECURITY;
ALTER TABLE _stima_sotto ENABLE ROW LEVEL SECURITY;
ALTER TABLE _stima_sotto FORCE ROW LEVEL SECURITY;
CREATE POLICY p_nuda ON _stima_nuda
    USING (script.fn_ruolo_applicativo_di_sessione('pgtap.p_nuda') = 'OPERATORE');
CREATE POLICY p_sotto ON _stima_sotto
    USING ((SELECT script.fn_ruolo_applicativo_di_sessione('pgtap.p_sotto') = 'OPERATORE'));

CREATE TEMP TABLE _stime (forma text, righe numeric, rls boolean);
DO $stime$
DECLARE
    v_piano json;
BEGIN
    EXECUTE 'EXPLAIN (FORMAT JSON) SELECT * FROM _stima_nuda' INTO v_piano;
    INSERT INTO _stime VALUES ('nuda', (v_piano -> 0 -> 'Plan' ->> 'Plan Rows')::numeric,
                               row_security_active('_stima_nuda'));
    EXECUTE 'EXPLAIN (FORMAT JSON) SELECT * FROM _stima_sotto' INTO v_piano;
    INSERT INTO _stime VALUES ('sotto', (v_piano -> 0 -> 'Plan' ->> 'Plan Rows')::numeric,
                               row_security_active('_stima_sotto'));
END
$stime$;

SELECT is(
  (SELECT CASE WHEN NOT bool_and(rls) THEN 'la RLS non e'' attiva per chi esegue: le policy non entrano nel piano'
               WHEN max(righe) FILTER (WHERE forma = 'sotto') >= 10 * max(righe) FILTER (WHERE forma = 'nuda') THEN 'ok'
               ELSE format('stima in sottoquery %s, nuda %s', max(righe) FILTER (WHERE forma = 'sotto'),
                           max(righe) FILTER (WHERE forma = 'nuda'))
          END
     FROM _stime),
  'ok',
  format('8) su 1000 righe, la veste in sottoquery stima %s righe, nuda %s: la sottoquery non riduce la tabella a una manciata',
         (SELECT righe FROM _stime WHERE forma = 'sotto'), (SELECT righe FROM _stime WHERE forma = 'nuda')));

-- ============================================================
-- 9) ⭐ Le viste che calcolano il perimetro nel corpo. La derivazione e' dal
--    catalogo: chi ne scrive una nuova e' coperto senza toccare questo file.
--    EXPLAIN senza ANALYZE: non esegue niente. fn_utente_di_sessione e' in
--    elenco perche' e' l'argomento di ogni domanda su chi guarda: nel filtro
--    per riga c'e' lei, qualunque sia la funzione che la riceve.
--    ⚠️ Se nessuna vista ha la chiamata il test e' rosso: derivazione cieca.
-- ============================================================
CREATE TEMP TABLE _piano_viste (vista regclass, riga text);

DO $viste$
DECLARE
    v_vista regclass;
    v_riga  text;
BEGIN
    FOR v_vista IN
        SELECT c.oid::regclass
          FROM pg_class c
         WHERE c.relkind = 'v'
           AND pg_get_viewdef(c.oid) ~ '(fn_get_emittenti_scope_(sr|pk)_ids|fn_utente_di_sessione)\('
           AND has_schema_privilege(c.relnamespace, 'USAGE')
           AND has_table_privilege(c.oid, 'SELECT')
    LOOP
        FOR v_riga IN EXECUTE format('EXPLAIN (VERBOSE) SELECT * FROM %s', v_vista) LOOP
            INSERT INTO _piano_viste VALUES (v_vista, v_riga);
        END LOOP;
    END LOOP;
END
$viste$;

SELECT is(
  (SELECT CASE WHEN count(*) = 0 THEN 'nessuna vista calcola il perimetro: la derivazione e'' cieca'
               ELSE coalesce(string_agg(DISTINCT vista::text, ', ' ORDER BY vista::text)
                               FILTER (WHERE riga ~ '(Filter|Cond): '
                                         AND riga ~ '(fn_get_emittenti_scope_(sr|pk)_ids|fn_utente_di_sessione)\('), '')
          END
     FROM _piano_viste),
  '',
  format('9) %s viste calcolano il perimetro nel corpo, e nessuna lo fa in un filtro per riga',
         (SELECT count(DISTINCT vista) FROM _piano_viste)));

SELECT finish();

ROLLBACK;
