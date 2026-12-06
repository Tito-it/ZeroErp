{% include-markdown "it/dbzero/anagrafiche/manual/psp.md" %}
# 📚 Tabella `psp`

> 📝 **Descrizione**
>
> Il payment service provider: la specializzazione del ruolo PSP di un soggetto, una per ruolo. I canali d'incasso di tipo PSP (pagamenti.enti_incasso) lo nominano col ruolo. Non si cancella; non si spegne finche' un suo canale e' acceso (E_PSP_ENTI_INCASSO_ATTIVI).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| uid | uuid | NO | uuidv7() |
| soggetto_ruolo_id | bigint | NO |  |
| codice | character varying(50) | NO |  |
| descrizione | character varying(255) | NO |  |
| attivo | boolean | NO | true |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_psp_codice_non_vuoto |  |
| FOREIGN KEY | fk_psp_ruolo | soggetto_ruolo_id |
| PRIMARY KEY | pk_psp | id |
| UNIQUE | uq_psp_codice | codice |
| UNIQUE | uq_psp_ruolo | soggetto_ruolo_id |
| UNIQUE | uq_psp_uid | uid |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_psp_attivo | `CREATE INDEX ix_psp_attivo ON anagrafiche.psp USING btree (attivo)` |
| ix_psp_codice_trgm | `CREATE INDEX ix_psp_codice_trgm ON anagrafiche.psp USING gin (codice gin_trgm_ops)` |
| pk_psp | `CREATE UNIQUE INDEX pk_psp ON anagrafiche.psp USING btree (id)` |
| uq_psp_codice | `CREATE UNIQUE INDEX uq_psp_codice ON anagrafiche.psp USING btree (codice)` |
| uq_psp_ruolo | `CREATE UNIQUE INDEX uq_psp_ruolo ON anagrafiche.psp USING btree (soggetto_ruolo_id)` |
| uq_psp_uid | `CREATE UNIQUE INDEX uq_psp_uid ON anagrafiche.psp USING btree (uid)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_psp_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_psp_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_psp_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice', 'E_CODICE_NON_MODIFICABILE', 'soggetto_ruolo_id', 'E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE')` |
| trg_psp_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_psp_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_psp_a10_delete_block_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_delete_block_by_guc('zeroerp.maintenance_ruoli_delete')` |
| trg_psp_a10_gen_codice_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_psp_gen_codice()` |
| trg_psp_a10_gen_codice_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_psp_gen_codice()` |
| trg_psp_a10_guard_enti_incasso_attivi_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_psp_guard_enti_incasso_attivi()` |
| trg_psp_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_psp_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_psp_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_psp_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_psp_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_psp_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_psp_guard_ruolo_psp_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_psp_guard_ruolo_psp()` |
| trg_psp_guard_ruolo_psp_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_psp_guard_ruolo_psp()` |
| trg_psp_z10_guard_soggetto_acceso_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()` |
| trg_psp_z10_guard_soggetto_acceso_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()` |
| trg_psp_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('psp_id')` |
| trg_psp_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('psp_id')` |

---
{% include-markdown "signature-core.md" %}
