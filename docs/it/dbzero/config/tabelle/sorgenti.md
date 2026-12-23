{% include-markdown "it/dbzero/config/manual/sorgenti.md" %}
# 📚 Tabella `sorgenti`

> 📝 **Descrizione**
>
> Dizionario delle sorgenti applicative per collegamenti/idempotenza (ex source/sorgente_tipo).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice_interno | character varying(50) | NO |  |
| codice | character varying(50) | NO |  |
| categoria | character varying(24) | NO |  |
| descrizione | character varying(160) | YES |  |
| attivo | boolean | NO | true |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| target_table | regclass | YES |  |
| key_selector | text | NO | 'id'::text |
| tipo_doc_fiscale_id | bigint | YES |  |
| scope | character varying(30) | NO |  |
| label_selector | character varying(63) | YES |  |
| etichetta | character varying(60) | NO |  |
| apribile | boolean | NO |  |
| citato_in_fattura | boolean | NO | false |
| righe_table | regclass | YES |  |
| righe_fk_column | character varying(63) | YES |  |
| dettaglio_table | regclass | YES |  |
| dettaglio_fk_column | character varying(63) | YES |  |
| controparte_selector | character varying(63) | YES |  |
| altre_parti_selector | text[] | YES |  |
| data_selector | character varying(63) | YES |  |
| emittente_selector | character varying(63) | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_sorgenti_altre_parti_selector_forma |  |
| CHECK | chk_sorgenti_categoria |  |
| CHECK | chk_sorgenti_codice_interno_non_vuoto |  |
| CHECK | chk_sorgenti_controparte_selector_identificatore |  |
| CHECK | chk_sorgenti_data_selector_identificatore |  |
| CHECK | chk_sorgenti_data_sotto_documento |  |
| CHECK | chk_sorgenti_dettaglio_coppia |  |
| CHECK | chk_sorgenti_dettaglio_fk_column_identificatore |  |
| CHECK | chk_sorgenti_dettaglio_sotto_righe |  |
| CHECK | chk_sorgenti_emittente_selector_identificatore |  |
| CHECK | chk_sorgenti_emittente_sotto_documento |  |
| CHECK | chk_sorgenti_etichetta_non_vuota |  |
| CHECK | chk_sorgenti_key_selector_values |  |
| CHECK | chk_sorgenti_label_selector_identificatore |  |
| CHECK | chk_sorgenti_parti_sotto_documento |  |
| CHECK | chk_sorgenti_righe_coppia |  |
| CHECK | chk_sorgenti_righe_fk_column_identificatore |  |
| CHECK | chk_sorgenti_righe_sotto_documento |  |
| CHECK | chk_sorgenti_scope |  |
| FOREIGN KEY | fk_sorgenti_tipo_doc_fiscale | tipo_doc_fiscale_id |
| PRIMARY KEY | sorgenti_pkey | id |
| UNIQUE | uq_sorgenti_codice | codice |
| UNIQUE | uq_sorgenti_codice_interno | codice_interno |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| sorgenti_pkey | `CREATE UNIQUE INDEX sorgenti_pkey ON config.sorgenti USING btree (id)` |
| uq_sorgenti_codice | `CREATE UNIQUE INDEX uq_sorgenti_codice ON config.sorgenti USING btree (codice)` |
| uq_sorgenti_codice_interno | `CREATE UNIQUE INDEX uq_sorgenti_codice_interno ON config.sorgenti USING btree (codice_interno)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_sorgenti_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_sorgenti_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_sorgenti_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE', 'categoria', 'E_CODICE_NON_MODIFICABILE')` |
| trg_sorgenti_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_sorgenti_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_sorgenti_a10_commesse_attivita_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'commesse_attivita', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_commesse_sorgenti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'commesse_sorgenti', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_contratti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'contratti', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_contratti_righe_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'contratti_righe', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_ddt_block_deact_upd_296186 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('acquisti', 'ddt', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_ddt_block_deact_upd_fcb9b2 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ddt', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_ddt_righe_block_deact_upd_5972b2 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ddt_righe', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_ddt_righe_block_deact_upd_5f0c30 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('acquisti', 'ddt_righe', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_email_template_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'email_template', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_eventi_assets_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'eventi_assets', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_famiglie_documento_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'famiglie_documento', 'codice_interno', 'codice_interno', 'attivo')` |
| trg_sorgenti_a10_fatture_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'fatture', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_inventari_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'inventari', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_movimenti_attesi_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'movimenti_attesi', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_movimenti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'movimenti', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_nature_vendita_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'nature_vendita', 'destinazione_tipo', 'codice_interno', 'attivo')` |
| trg_sorgenti_a10_ordini_block_deact_upd_1a6490 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('acquisti', 'ordini', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_ordini_block_deact_upd_1ace41 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ordini', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_ordini_righe_block_deact_upd_884d9f | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ordini_righe', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_ordini_righe_block_deact_upd_be6723 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('acquisti', 'ordini_righe', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_pratiche_sorgenti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('pratiche', 'pratiche_sorgenti', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_preventivi_righe_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'preventivi_righe', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_resi_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'resi', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_rettifiche_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'rettifiche', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_template_documenti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('documenti', 'template_documenti', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_template_flussi_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('pratiche', 'template_flussi', 'attende_sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a10_tipi_doc_fiscale_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'tipi_doc_fiscale', 'attivo', 'tipo_doc_fiscale_id', 'id')` |
| trg_sorgenti_a10_tipi_doc_fiscale_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'tipi_doc_fiscale', 'attivo', 'tipo_doc_fiscale_id', 'id')` |
| trg_sorgenti_a10_tipi_indirizzi_allowed_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'tipi_indirizzi_allowed', 'ambito', 'codice_interno', 'attivo')` |
| trg_sorgenti_a10_trasferimenti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'trasferimenti', 'sorgente_tipo_id', 'id', 'attivo')` |
| trg_sorgenti_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_sorgenti_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_sorgenti_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_sorgenti_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_sorgenti_normalize_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION config.trgfn_sorgenti_normalize()` |
| trg_sorgenti_normalize_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION config.trgfn_sorgenti_normalize()` |
| trg_sorgenti_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('sorgenti_id')` |
| trg_sorgenti_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('sorgenti_id')` |

---
{% include-markdown "signature-core.md" %}
