{% include-markdown "it/dbzero/anagrafiche/manual/fornitori.md" %}
# 📚 Tabella `fornitori`

> 📝 **Descrizione**
>
> Il fornitore: la specializzazione del ruolo FO di un soggetto per un'azienda. Lo stesso soggetto ha una riga per ogni azienda che compra da lui (uq_fornitori_ruolo_emittente). Porta il codice (unico; se manca lo genera il database), lo stato operativo (stato_fornitore_id, config.stati_fornitore), la base commerciale (valuta, modalita' e termine di pagamento), la ritenuta d'acconto, il regime fiscale e la qualifica (rating, scadenza): sono tutti di quell'azienda. Split payment e instradamento FE sono del soggetto; contatti, indirizzi e conti sono del ruolo, comuni a tutte le aziende. Ne' il soggetto del ruolo (E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE) ne' l'azienda (E_COLONNA_NON_MODIFICABILE) cambiano. La vede e la scrive l'operatore della sua azienda (rls_fornitori_ef_whitelist); il fornitore, dal portale, legge le sue (rls_fornitori_self_ownership). Nasce da anagrafiche.fn_crea_fornitore, per l'azienda di chi la crea.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| soggetto_ruolo_id | bigint | NO |  |
| codice | character varying(32) | NO |  |
| attivo | boolean | NO | true |
| valuta_id | integer | YES |  |
| modalita_pagamento_id | integer | YES |  |
| ritenuta_acconto | boolean | YES |  |
| ritenuta_aliquota | numeric(5,2) | YES |  |
| regime_fiscale_rf | character varying(8) | YES |  |
| rating | smallint | YES |  |
| qualifica_scadenza | date | YES |  |
| note | text | YES |  |
| meta | jsonb | YES | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| uid | uuid | NO | uuidv7() |
| stato_fornitore_id | integer | NO |  |
| termine_pagamento_id | bigint | YES |  |
| emittente_soggetto_ruolo_id | bigint | NO |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_fornitori_rating |  |
| CHECK | chk_fornitori_ritenuta_aliquota |  |
| CHECK | chk_fornitori_ritenuta_aliquota_finito |  |
| FOREIGN KEY | fk_fornitori_emittente | emittente_soggetto_ruolo_id |
| FOREIGN KEY | fk_fornitori_modalita_pagamento | modalita_pagamento_id |
| FOREIGN KEY | fk_fornitori_regimi_fiscali | regime_fiscale_rf |
| FOREIGN KEY | fk_fornitori_soggetti_ruoli | soggetto_ruolo_id |
| FOREIGN KEY | fk_fornitori_stati_fornitore | stato_fornitore_id |
| FOREIGN KEY | fk_fornitori_termini_pagamento | termine_pagamento_id |
| FOREIGN KEY | fk_fornitori_valute | valuta_id |
| PRIMARY KEY | pk_fornitori | id |
| UNIQUE | uq_fornitori_codice | codice |
| UNIQUE | uq_fornitori_ruolo_emittente | soggetto_ruolo_id, emittente_soggetto_ruolo_id |
| UNIQUE | uq_fornitori_uid | uid |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_fornitori_attivo_stato | `CREATE INDEX ix_fornitori_attivo_stato ON anagrafiche.fornitori USING btree (attivo, stato_fornitore_id)` |
| ix_fornitori_codice_trgm | `CREATE INDEX ix_fornitori_codice_trgm ON anagrafiche.fornitori USING gin (codice gin_trgm_ops)` |
| pk_fornitori | `CREATE UNIQUE INDEX pk_fornitori ON anagrafiche.fornitori USING btree (id)` |
| uq_fornitori_codice | `CREATE UNIQUE INDEX uq_fornitori_codice ON anagrafiche.fornitori USING btree (codice)` |
| uq_fornitori_ruolo_emittente | `CREATE UNIQUE INDEX uq_fornitori_ruolo_emittente ON anagrafiche.fornitori USING btree (soggetto_ruolo_id, emittente_soggetto_ruolo_id)` |
| uq_fornitori_uid | `CREATE UNIQUE INDEX uq_fornitori_uid ON anagrafiche.fornitori USING btree (uid)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_fornitori_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_fornitori_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_fornitori_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice', 'E_CODICE_NON_MODIFICABILE', 'emittente_soggetto_ruolo_id', 'E_COLONNA_NON_MODIFICABILE', 'soggetto_ruolo_id', 'E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE')` |
| trg_fornitori_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_fornitori_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_fornitori_a10_delete_block_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_delete_block_by_guc('zeroerp.maintenance_ruoli_delete')` |
| trg_fornitori_a10_emittente_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('anagrafiche', 'emittenti_fiscali', 'obsoleto_dal', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_fornitori_a10_emittente_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('anagrafiche', 'emittenti_fiscali', 'obsoleto_dal', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_fornitori_a10_emittenti_fiscali_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_fornitori_a10_emittenti_fiscali_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_fornitori_a10_gen_codice_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_fornitori_gen_codice()` |
| trg_fornitori_a10_gen_codice_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_fornitori_gen_codice()` |
| trg_fornitori_a10_guard_emittente_scope_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('soggetto_ruolo', 'emittente_soggetto_ruolo_id')` |
| trg_fornitori_a10_guard_emittente_scope_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('soggetto_ruolo', 'emittente_soggetto_ruolo_id')` |
| trg_fornitori_a10_regimi_fiscali_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'regimi_fiscali', 'attivo', 'regime_fiscale_rf', 'codice_interno')` |
| trg_fornitori_a10_regimi_fiscali_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'regimi_fiscali', 'attivo', 'regime_fiscale_rf', 'codice_interno')` |
| trg_fornitori_a10_stati_fornitore_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'stati_fornitore', 'attivo', 'stato_fornitore_id', 'id')` |
| trg_fornitori_a10_stati_fornitore_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'stati_fornitore', 'attivo', 'stato_fornitore_id', 'id')` |
| trg_fornitori_a10_termini_pagamento_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'termini_pagamento', 'attivo', 'termine_pagamento_id', 'id')` |
| trg_fornitori_a10_termini_pagamento_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'termini_pagamento', 'attivo', 'termine_pagamento_id', 'id')` |
| trg_fornitori_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_fornitori_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_fornitori_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_fornitori_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_fornitori_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_fornitori_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_fornitori_guard_normalize_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_fornitori_guard_normalize()` |
| trg_fornitori_guard_normalize_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_fornitori_guard_normalize()` |
| trg_fornitori_guard_ruolo_fornitore_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_fornitori_guard_ruolo_fornitore()` |
| trg_fornitori_guard_ruolo_fornitore_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_fornitori_guard_ruolo_fornitore()` |
| trg_fornitori_z10_guard_soggetto_acceso_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()` |
| trg_fornitori_z10_guard_soggetto_acceso_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()` |
| trg_fornitori_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('fornitori_id')` |
| trg_fornitori_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('fornitori_id')` |

---
{% include-markdown "signature-core.md" %}
