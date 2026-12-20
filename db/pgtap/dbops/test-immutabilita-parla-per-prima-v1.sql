-- ------------------------------------------------------------
-- SPDX-License-Identifier: AGPL-3.0-or-later
-- pgTAP test per Zero ERP
-- pgtap-contesto: escluso — il file legge solo il catalogo (pg_trigger) e il registro
--   delle regole: nessuna riga di dominio, nessuna policy da attraversare.
--
-- Test: l'immutabilita' parla per prima — il lucchetto di colonna e i guard
--   d'immutabilita' scritti a mano girano prima di chi giudica il valore nuovo.
-- Brief: brief-db-immutabilita-parla-per-prima §8 (giro 1), §9 (giro 2), §11 (giri 4a e 4b)
-- ChangeSet: 20261205-06 (dbops.domini_task) · 80_data automation_rules_tbl.csv
--            (regola 8, template in a03) · 20261206-03 (default in due passaggi)
--            · 20261206-04 (guard in a03/a05, nomi interi)
--            · 20261207-13 … -27 (giro 4a: le funzioni miste divise)
--            · 20261207-32 … -48 (giro 4b: distinta, unita', prelievi, dati
--              societari, parametri)
--            · 20261208-20 (il guard della posizione delle righe, in a05)
--            · 20261208-31 (il guard delle note di riga della fattura, in a05)
--            · 20261213-06 (il guard della distinta contabile finale, in a05)
--            · 20261214-46 (il guard di fornitura sullo stato del cliente, in a05)
--            · 20261218-11 (il guard del reseller del billing account con storia, in a05)
--            · 20261219-50 (il registro delle mail in a03; gli allegati solo in bozza, da a10 ad a05)
--
-- Elenco test (plan 10):
--  1) ⛔ di lucchetti vivi ce ne sono: il presidio non passa a vuoto
--  2) il template della regola LOCK_COLUMNS e' in a03
--  3) ⭐ ogni lucchetto vivo si chiama come il template (anche quelli montati da
--     una migrazione fuori dall'ambito, come dbops.domini_task)
--  4) ⭐ PRESIDIO DELL'ORDINE EFFETTIVO: nessun BEFORE UPDATE di riga ordina
--     prima del lucchetto, tranne le fasi a00 … a03 della stessa tabella
--  5) ⭐ ogni montaggio di un guard «non si tocca mai» e' in a03, col nome
--     intero della tabella
--  6) ⭐ ogni montaggio di un guard «non in questo stato, non da questa strada»
--     e' in a05, col nome intero della tabella
--  7) sulle tabelle riportate al nome intero nessun trigger scritto a mano porta
--     piu' il prefisso accorciato (le famiglie generate restano: §11.5)
--  8) il default della definizione dei template e' montato in due passaggi:
--     forma in a01, giudizio in a10, nessun altro montaggio
--  9) il passaggio di forma ordina prima del guard dell'edizione (a03): il guard
--     giudica la riga con la definizione che avra'
-- 10) le appartenenze passate al lucchetto (giro 4b) le ferma il lucchetto: i
--     campi di struttura del legame di distinta, is_base della mappatura, la
--     riga e il componente del prelievo (elenco chiuso, letto da tgattr)
--
-- ────────────────────────────────────────────────────────────────
-- ⭐ SI CONFRONTA L'ORDINE CHE POSTGRESQL USA, NON LA FASE SCRITTA NEL NOME.
--   I trigger della stessa tabella e dello stesso evento girano in ordine di
--   nome, byte per byte (COLLATE "C"). Una fase giusta dietro un prefisso
--   diverso dal nome della tabella ordina prima o dopo secondo il prefisso: i
--   test 4, 5 e 6 vogliono il nome intero, trg_<tabella>_<fase>_.
--
-- ⛔ GLI ELENCHI DEI TEST 5 E 6 SONO PER FUNZIONE, CHIUSI. Un guard
--   d'immutabilita' nuovo entra qui nello stesso changeSet che lo monta; il
--   criterio che lo assegna (a03 o a05) sta in linee-guida-trigger.
-- ------------------------------------------------------------

BEGIN;

SET CONSTRAINTS ALL IMMEDIATE;

SELECT plan(10);

-- I guard d'immutabilita' scritti a mano e la loro fase.
CREATE TEMP TABLE _guard (funzione regprocedure, fase text) ON COMMIT DROP;
INSERT INTO _guard VALUES
    -- a03: non si tocca mai
    ('documenti.trgfn_template_asset_protect_file()',                     'a03'),
    ('documenti.trgfn_template_documenti_versioni_block_delete()',        'a03'),
    ('documenti.trgfn_documenti_generati_protect_snapshot()',             'a03'),
    ('documenti.trgfn_documenti_generati_file_protect_file()',            'a03'),
    ('pratiche.trgfn_calcoli_tempo_guard_immutabili()',                   'a03'),
    ('pratiche.trgfn_pratiche_guard_pin_immutabile()',                    'a03'),
    ('pratiche.trgfn_template_flussi_guard_immutabile()',                 'a03'),
    ('pratiche.trgfn_template_flussi_figli_guard_immutabile()',           'a03'),
    ('script.trgfn_canale_origine_immutable()',                           'a03'),
    ('script.trgfn_prevent_modification_generic()',                       'a03'),
    ('script.trgfn_righe_guard_esclusione_immutabile()',                  'a03'),
    ('vendite.trgfn_commesse_attivita_guard_prezzo_rettifica()',          'a03'),
    ('vendite.trgfn_fatture_guard_data_numerata()',                       'a03'),
    ('vendite.trgfn_fatture_guard_numero_fiscale()',                      'a03'),
    ('vendite.trgfn_fattura_satellite_guard_congelamento()',              'a03'),
    ('vendite.trgfn_v_ddt_protect_num()',                                 'a03'),
    ('vendite.trgfn_v_resi_protect_num()',                                'a03'),
    ('vendite.trgfn_event_log_append_only()',                             'a03'),
    ('dbops.trgfn_installazione_guard_immutabile()',                      'a03'),
    ('anagrafiche.trgfn_clienti_guard_data_chiusura_ferma()',             'a03'),
    ('pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma()',    'a03'),
    ('vendite.trgfn_promo_articoli_guard_campi_fermi()',                  'a03'),
    ('catalogo.trgfn_articoli_componenti_guard_legame_chiuso()',          'a03'),
    ('catalogo.trgfn_uom_guard_storia()',                                 'a03'),
    ('catalogo.trgfn_articoli_uom_operativa_guard_base_ferma()',          'a03'),
    ('config.trgfn_email_log_guard_registro()',                           'a03'),
    -- a05: non in questo stato, o non da questa strada
    ('anagrafiche.trgfn_indirizzi_dettaglio_protect_update()',            'a05'),
    ('config.trgfn_comuni_protect_update()',                              'a05'),
    ('config.trgfn_stradario_generale_protect_update()',                  'a05'),
    ('config.trgfn_toponomastica_protect_update()',                       'a05'),
    ('anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update()',   'a05'),
    ('anagrafiche.trgfn_soggetti_titoli_iva_guard_utilizzato()',          'a05'),
    ('anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile()',          'a05'),
    ('catalogo.trgfn_articoli_guard_struttura_se_usato()',                'a05'),
    ('magazzino.trgfn_documento_interno_righe_guard_testata()',           'a05'),
    ('pratiche.trgfn_flussi_guard_pratica_terminale()',                   'a05'),
    ('vendite.trgfn_guard_fatturazione_immediata_immutabile()',           'a05'),
    ('vendite.trgfn_listini_versioni_guard_per_stato()',                  'a05'),
    ('vendite.trgfn_listini_righe_comp_guard_immutabilita_v5()',          'a05'),
    ('vendite.trgfn_commesse_attivita_guard_quantita_immutabile()',       'a05'),
    ('vendite.trgfn_commesse_guard_chiave_immutabile()',                  'a05'),
    ('anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo()',      'a05'),
    ('documenti.trgfn_template_documenti_versioni_protect_pubblicata()',  'a05'),
    ('magazzino.trgfn_documento_interno_guard_stato_strada()',            'a05'),
    ('pagamenti.trgfn_sistemazioni_guard_atto_terminale()',               'a05'),
    ('pagamenti.trgfn_vendite_contabili_guard_finale()',                  'a05'),
    ('pagamenti.trgfn_enti_incasso_guard_identita()',                     'a05'),
    ('catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva()',        'a05'),
    ('script.trgfn_righe_guard_posizione()',                              'a05'),
    ('vendite.trgfn_note_fatture_guard_riga_dalla_generazione()',         'a05'),
    ('config.trgfn_stati_cliente_guard_fornitura_in_uso()',               'a05'),
    ('anagrafiche.trgfn_billing_account_guard_reseller_storia()',         'a05'),
    ('config.trgfn_email_allegato_guard_solo_bozza()',                    'a05');

-- I montaggi vivi dei guard, con la fase che il nome dice dopo trg_<tabella>_.
CREATE TEMP TABLE _montaggi ON COMMIT DROP AS
SELECT g.funzione, g.fase, t.tgrelid::regclass AS tabella, t.tgname,
       CASE WHEN left(t.tgname, length('trg_' || c.relname || '_')) = 'trg_' || c.relname || '_'
            THEN substring(substr(t.tgname, length('trg_' || c.relname || '_') + 1) from '^([amz][0-9]{2})_')
       END AS fase_nome
  FROM _guard g
  JOIN pg_catalog.pg_trigger t ON t.tgfoid = g.funzione AND NOT t.tgisinternal
  JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid;

-- I lucchetti vivi si riconoscono dalla funzione, come per ogni regola.
CREATE TEMP TABLE _lucchetti ON COMMIT DROP AS
SELECT t.tgrelid::regclass AS tabella, c.relname, c.relnamespace::regnamespace::text AS schema_name, t.tgname
  FROM pg_catalog.pg_trigger t
  JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
 WHERE t.tgfoid = 'script.trgfn_lock_columns()'::regprocedure
   AND NOT t.tgisinternal;

-- Chi ordina prima del lucchetto, fra i BEFORE UPDATE di riga della stessa
-- tabella. tgtype: ROW (1), BEFORE (2), UPDATE (16).
CREATE TEMP TABLE _prima ON COMMIT DROP AS
SELECT l.tabella, l.tgname AS lucchetto, o.tgname AS trigger_name
  FROM _lucchetti l
  JOIN pg_catalog.pg_trigger o
    ON o.tgrelid = l.tabella
   AND NOT o.tgisinternal
   AND o.tgname <> l.tgname
   AND (o.tgtype & 1) = 1 AND (o.tgtype & 2) = 2 AND (o.tgtype & 16) = 16
   AND o.tgname COLLATE "C" < l.tgname COLLATE "C"
 WHERE NOT (left(o.tgname, length('trg_' || l.relname || '_')) = 'trg_' || l.relname || '_'
            AND substr(o.tgname, length('trg_' || l.relname || '_') + 1) ~ '^a0[0-3]_');

SELECT cmp_ok(
    (SELECT count(*)::int FROM _lucchetti), '>', 0,
    '1) di lucchetti di colonna vivi ce ne sono: il presidio non passa a vuoto'
);

SELECT is(
    (SELECT r.name_template FROM dbops.automation_rules_tbl r WHERE r.rule_type = 'LOCK_COLUMNS'),
    'trg_{table}_a03_lock_columns_upd',
    '2) il template della regola LOCK_COLUMNS e'' in a03'
);

SELECT is(
    (SELECT COALESCE(array_agg(l.tabella::text || ' ' || l.tgname ORDER BY l.tabella::text, l.tgname), ARRAY[]::text[])
       FROM _lucchetti l
      WHERE l.tgname <> dbops.fn_name_from_template(
                (SELECT r.name_template FROM dbops.automation_rules_tbl r WHERE r.rule_type = 'LOCK_COLUMNS'),
                l.schema_name, l.relname::text, NULL, NULL, NULL, NULL)),
    ARRAY[]::text[],
    '3) ogni lucchetto vivo si chiama come il template della regola'
);

SELECT is(
    (SELECT COALESCE(array_agg(p.tabella::text || ' ' || p.trigger_name || ' < ' || p.lucchetto
                              ORDER BY p.tabella::text, p.trigger_name),
                     ARRAY[]::text[])
       FROM _prima p),
    ARRAY[]::text[],
    '4) nessun BEFORE UPDATE di riga ordina prima del lucchetto, tranne a00 … a03 della stessa tabella'
);

SELECT is(
    (SELECT COALESCE(array_agg(m.tabella::text || ' ' || m.tgname ORDER BY m.tabella::text, m.tgname), ARRAY[]::text[])
       FROM _montaggi m
      WHERE m.fase = 'a03' AND m.fase_nome IS DISTINCT FROM 'a03'),
    ARRAY[]::text[],
    '5) ogni montaggio di un guard «non si tocca mai» e'' trg_<tabella>_a03_'
);

SELECT is(
    (SELECT COALESCE(array_agg(m.tabella::text || ' ' || m.tgname ORDER BY m.tabella::text, m.tgname), ARRAY[]::text[])
       FROM _montaggi m
      WHERE m.fase = 'a05' AND m.fase_nome IS DISTINCT FROM 'a05'),
    ARRAY[]::text[],
    '6) ogni montaggio di un guard «non in questo stato, non da questa strada» e'' trg_<tabella>_a05_'
);

SELECT is(
    (SELECT COALESCE(array_agg(t.tgrelid::regclass::text || ' ' || t.tgname ORDER BY 1), ARRAY[]::text[])
       FROM pg_catalog.pg_trigger t
       JOIN pg_catalog.pg_class c ON c.oid = t.tgrelid
      WHERE NOT t.tgisinternal
        AND t.tgrelid IN ('anagrafiche.emittenti_fiscali_billing_account'::regclass,
                          'vendite.offerte_commerciali_eccezioni_componenti'::regclass,
                          'vendite.resi_righe_riconsegne'::regclass,
                          'vendite.resi_righe_accrediti'::regclass,
                          'catalogo.unita_misura_conversioni'::regclass)
        AND t.tgfoid NOT IN ('script.trgfn_audit_data_user_generic()'::regprocedure,
                             'dbops.trgfn_tx_id_managed()'::regprocedure,
                             'script.trgfn_padri_esistenti()'::regprocedure,
                             'script.trgfn_lock_columns()'::regprocedure,
                             'script.trgfn_codice_maiuscolo()'::regprocedure,
                             'script.trgfn_delete_block_by_guc()'::regprocedure)
        AND t.tgfoid NOT IN (SELECT p.oid FROM pg_catalog.pg_proc p
                              WHERE (p.pronamespace = 'script'::regnamespace AND p.proname LIKE 'trgfn\_storico\_%')
                                 OR (p.pronamespace = 'dbops'::regnamespace AND p.proname LIKE 'trgfn\_child\_requires\_%'))
        AND left(t.tgname, length('trg_' || c.relname || '_')) <> 'trg_' || c.relname || '_'),
    ARRAY[]::text[],
    '7) sulle tabelle riportate al nome intero nessun trigger scritto a mano ha il prefisso accorciato'
);

SELECT is(
    (SELECT array_agg(t.tgname || ' ' || encode(t.tgargs, 'escape') ORDER BY t.tgname COLLATE "C")
       FROM pg_catalog.pg_trigger t
      WHERE t.tgrelid = 'pratiche.template_flussi'::regclass
        AND t.tgfoid  = 'pratiche.trgfn_template_flussi_default_definizione()'::regprocedure),
    ARRAY['trg_template_flussi_a01_default_definizione_ins forma\000',
          'trg_template_flussi_a10_default_definizione_ins giudizio\000'],
    '8) il default della definizione: forma in a01, giudizio in a10, nessun altro montaggio'
);

SELECT ok(
    'trg_template_flussi_a01_default_definizione_ins' COLLATE "C"
      < (SELECT t.tgname FROM pg_catalog.pg_trigger t
          WHERE t.tgrelid = 'pratiche.template_flussi'::regclass
            AND t.tgfoid  = 'pratiche.trgfn_template_flussi_guard_immutabile()'::regprocedure) COLLATE "C",
    '9) il passaggio di forma del default ordina prima del guard dell''edizione pubblicata'
);

-- Le colonne che il giro 4b ha tolto ai guard scritti a mano: le ascolta il
-- lucchetto della tabella (UPDATE OF, da tgattr). Se una riga del registro si
-- spegne, o il lucchetto non e' montato, il test lo dice per colonna.
SELECT is(
    (SELECT array_agg(x ORDER BY x COLLATE "C")
       FROM (SELECT t.tgrelid::regclass::text || '.' || a.attname::text AS x
               FROM pg_catalog.pg_trigger t
               JOIN pg_catalog.pg_attribute a ON a.attrelid = t.tgrelid AND a.attnum = ANY (t.tgattr)
              WHERE t.tgfoid = 'script.trgfn_lock_columns()'::regprocedure
                AND NOT t.tgisinternal
                AND (t.tgrelid = 'catalogo.articoli_componenti'::regclass
                     OR (t.tgrelid = 'catalogo.articoli_uom_operativa'::regclass AND a.attname = 'is_base')
                     OR t.tgrelid = 'vendite.ddt_righe_prelievi'::regclass)) s),
    ARRAY['catalogo.articoli_componenti.coeff_qta',
          'catalogo.articoli_componenti.componente_id',
          'catalogo.articoli_componenti.esposizione_in_fattura',
          'catalogo.articoli_componenti.obbligatorio',
          'catalogo.articoli_componenti.prodotto_id',
          'catalogo.articoli_componenti.valido_dal',
          'catalogo.articoli_uom_operativa.is_base',
          'vendite.ddt_righe_prelievi.ddt_riga_componente_id',
          'vendite.ddt_righe_prelievi.ddt_riga_id'],
    '10) le appartenenze passate al lucchetto nel giro 4b le ascolta il lucchetto'
);

SELECT * FROM finish();
ROLLBACK;
