{% include-markdown "it/dbzero/documenti/manual/template_asset.md" %}
# 📚 Tabella `template_asset`

> 📝 **Descrizione**
>
> Le risorse grafiche di un'azienda per i suoi modelli: logo, firma, immagini, PDF, fogli di stile. La riga descrive il file (tipo MIME, nome, peso, impronta, chiave nello storage); il file sta nello storage. Una versione di modello cita la risorsa col suo codice_interno, cercata fra quelle dell'azienda del documento: nessuna FK la lega a un modello o a una stampa. Il file non cambia (documenti.trgfn_template_asset_protect_file), la risorsa non cambia azienda (E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE) e non si cancella (E_DOCUMENTI_ASSET_DELETE_BLOCKED): lo stesso codice interno indica sempre gli stessi byte della stessa azienda, ed e' cosi' che la ristampa fedele ritrova il file di allora. Si ritira chiudendo valido_al o spegnendola; quelle che si usano oggi le dice documenti.vw_template_asset_utilizzabili.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice | character varying(120) | NO |  |
| codice_interno | character varying(120) | NO |  |
| descrizione | text | NO |  |
| asset_tipo_id | bigint | NO |  |
| mime_type | character varying(120) | NO |  |
| file_name | text | NO |  |
| file_size_bytes | bigint | NO |  |
| storage_key | text | NO |  |
| sha256 | character varying(64) | NO |  |
| emittente_fiscale_id | bigint | NO |  |
| valido_dal | date | NO | script.fn_data_operativa() |
| valido_al | date | YES |  |
| attivo | boolean | NO | true |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| validita | daterange | NO |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_template_asset_codice_interno_non_vuoto |  |
| CHECK | chk_template_asset_codice_non_vuoto |  |
| CHECK | chk_template_asset_descrizione_non_vuota |  |
| CHECK | chk_template_asset_file_name_non_vuoto |  |
| CHECK | chk_template_asset_file_size_pos |  |
| CHECK | chk_template_asset_mime_type_non_vuoto |  |
| CHECK | chk_template_asset_sha256_len |  |
| CHECK | chk_template_asset_storage_key_non_vuoto |  |
| FOREIGN KEY | template_asset_asset_tipo_id_fkey | asset_tipo_id |
| FOREIGN KEY | template_asset_emittente_fiscale_id_fkey | emittente_fiscale_id |
| PRIMARY KEY | template_asset_pkey | id |
| UNIQUE | uq_template_asset_emittente_codice | emittente_fiscale_id, codice |
| UNIQUE | uq_template_asset_emittente_codice_interno | emittente_fiscale_id, codice_interno |
| UNIQUE | uq_template_asset_emittente_sha256 | emittente_fiscale_id, sha256 |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_template_asset_attivo | `CREATE INDEX ix_template_asset_attivo ON documenti.template_asset USING btree (attivo)` |
| ix_template_asset_storage_key | `CREATE INDEX ix_template_asset_storage_key ON documenti.template_asset USING btree (storage_key)` |
| ix_template_asset_tipo | `CREATE INDEX ix_template_asset_tipo ON documenti.template_asset USING btree (asset_tipo_id)` |
| template_asset_pkey | `CREATE UNIQUE INDEX template_asset_pkey ON documenti.template_asset USING btree (id)` |
| uq_template_asset_emittente_codice | `CREATE UNIQUE INDEX uq_template_asset_emittente_codice ON documenti.template_asset USING btree (emittente_fiscale_id, codice)` |
| uq_template_asset_emittente_codice_interno | `CREATE UNIQUE INDEX uq_template_asset_emittente_codice_interno ON documenti.template_asset USING btree (emittente_fiscale_id, codice_interno)` |
| uq_template_asset_emittente_sha256 | `CREATE UNIQUE INDEX uq_template_asset_emittente_sha256 ON documenti.template_asset USING btree (emittente_fiscale_id, sha256)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_template_asset_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_template_asset_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_template_asset_a03_block_delete_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_DOCUMENTI_ASSET_DELETE_BLOCKED')` |
| trg_template_asset_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE', 'emittente_fiscale_id', 'E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE')` |
| trg_template_asset_a03_protect_file_upd | BEFORE | UPDATE | `EXECUTE FUNCTION documenti.trgfn_template_asset_protect_file()` |
| trg_template_asset_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_template_asset_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_template_asset_a10_date_validita_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_date_validita()` |
| trg_template_asset_a10_date_validita_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_date_validita()` |
| trg_template_asset_a10_default_emittente_ins | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_default_emittente_fiscale('SOLLEVA')` |
| trg_template_asset_a10_emittenti_fiscali_require_attivo_1ac740 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_fiscale_id', 'id')` |
| trg_template_asset_a10_emittenti_fiscali_require_attivo_1ac740 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_fiscale_id', 'id')` |
| trg_template_asset_a10_tipo_ammette_formato_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION documenti.trgfn_guard_formato_ammesso()` |
| trg_template_asset_a10_tipo_ammette_formato_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION documenti.trgfn_guard_formato_ammesso()` |
| trg_template_asset_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_template_asset_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_template_asset_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_template_asset_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_template_asset_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_template_asset_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_template_asset_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('template_asset_id')` |
| trg_template_asset_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('template_asset_id')` |

---
{% include-markdown "signature-core.md" %}
