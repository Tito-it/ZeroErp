{% include-markdown "it/dbzero/anagrafiche/manual/resellers.md" %}
# 📚 Tabella `resellers`

> 📝 **Descrizione**
>
> Il reseller (rivenditore): la specializzazione del ruolo RE di un soggetto per un'azienda. Lo stesso soggetto ha una riga per ogni azienda che lavora con lui (uq_resellers_ruolo_emittente), ciascuna col suo codice unico (uq_resellers_codice, generato da config.sistema_codici se non lo si scrive), descrizione, attivo e ritiro (obsoleto_dal). Ne' il soggetto del ruolo (E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE) ne' l'azienda (E_COLONNA_NON_MODIFICABILE) cambiano. La vede e la scrive l'operatore della sua azienda (rls_resellers_ef_whitelist). Lo nominano il billing account (anagrafiche.billing_account.reseller_id, al piu' uno, della stessa azienda, uguale in tutta la famiglia padre-figli) e la fattura (vendite.fatture.reseller_id, preso dal billing account di fatturazione). Un reseller nominato non si spegne: si ritira con obsoleto_dal. Si crea con anagrafiche.fn_crea_reseller, per l'azienda di chi lo crea.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| uid | uuid | NO | uuidv7() |
| soggetto_ruolo_id | bigint | NO |  |
| codice | character varying(32) | NO |  |
| descrizione | character varying(120) | NO |  |
| attivo | boolean | NO | true |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| obsoleto_dal | date | YES |  |
| emittente_soggetto_ruolo_id | bigint | NO |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_resellers_codice_non_vuoto |  |
| FOREIGN KEY | fk_resellers_emittente | emittente_soggetto_ruolo_id |
| FOREIGN KEY | fk_resellers_ruolo | soggetto_ruolo_id |
| PRIMARY KEY | pk_resellers | id |
| UNIQUE | uq_resellers_codice | codice |
| UNIQUE | uq_resellers_ruolo_emittente | soggetto_ruolo_id, emittente_soggetto_ruolo_id |
| UNIQUE | uq_resellers_uid | uid |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_resellers_attivo | `CREATE INDEX ix_resellers_attivo ON anagrafiche.resellers USING btree (attivo)` |
| pk_resellers | `CREATE UNIQUE INDEX pk_resellers ON anagrafiche.resellers USING btree (id)` |
| uq_resellers_codice | `CREATE UNIQUE INDEX uq_resellers_codice ON anagrafiche.resellers USING btree (codice)` |
| uq_resellers_ruolo_emittente | `CREATE UNIQUE INDEX uq_resellers_ruolo_emittente ON anagrafiche.resellers USING btree (soggetto_ruolo_id, emittente_soggetto_ruolo_id)` |
| uq_resellers_uid | `CREATE UNIQUE INDEX uq_resellers_uid ON anagrafiche.resellers USING btree (uid)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_resellers_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_resellers_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_resellers_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice', 'E_CODICE_NON_MODIFICABILE', 'emittente_soggetto_ruolo_id', 'E_COLONNA_NON_MODIFICABILE', 'soggetto_ruolo_id', 'E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE')` |
| trg_resellers_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_resellers_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_resellers_a10_billing_account_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'billing_account', 'reseller_id', 'id', 'attivo')` |
| trg_resellers_a10_delete_block_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_delete_block_by_guc('zeroerp.maintenance_ruoli_delete')` |
| trg_resellers_a10_emittente_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('anagrafiche', 'emittenti_fiscali', 'obsoleto_dal', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_resellers_a10_emittente_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('anagrafiche', 'emittenti_fiscali', 'obsoleto_dal', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_resellers_a10_emittenti_fiscali_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_resellers_a10_emittenti_fiscali_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_resellers_a10_fatture_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'fatture', 'reseller_id', 'id', 'attivo')` |
| trg_resellers_a10_gen_codice_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_resellers_gen_codice()` |
| trg_resellers_a10_gen_codice_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_resellers_gen_codice()` |
| trg_resellers_a10_guard_emittente_scope_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('soggetto_ruolo', 'emittente_soggetto_ruolo_id')` |
| trg_resellers_a10_guard_emittente_scope_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('soggetto_ruolo', 'emittente_soggetto_ruolo_id')` |
| trg_resellers_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_resellers_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_resellers_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_resellers_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_resellers_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_resellers_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_resellers_guard_ruolo_reseller_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_resellers_guard_ruolo_reseller()` |
| trg_resellers_guard_ruolo_reseller_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_resellers_guard_ruolo_reseller()` |
| trg_resellers_z10_guard_soggetto_acceso_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()` |
| trg_resellers_z10_guard_soggetto_acceso_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()` |
| trg_resellers_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('resellers_id')` |
| trg_resellers_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('resellers_id')` |

---
{% include-markdown "signature-core.md" %}
