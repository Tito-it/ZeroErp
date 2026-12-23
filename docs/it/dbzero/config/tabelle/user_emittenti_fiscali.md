{% include-markdown "it/dbzero/config/manual/user_emittenti_fiscali.md" %}
# 📚 Tabella `user_emittenti_fiscali`

> 📝 **Descrizione**
>
> Perimetro operativo: l'emittente fiscale su cui l'utente puo' operare. Al massimo una riga per utente (UNIQUE su auth_user_id), quindi al massimo un emittente. Fail-closed: un operatore SENZA riga non vede NESSUN emittente; la riga mancante e' un errore di configurazione, non un permesso. L'unico attore su piu' emittenti e' il super admin, che passa da script.fn_is_super_admin e non da questa tabella; per restringersi a un emittente usa la GUC app.current_emittente_id, che restringe soltanto e non allarga mai. Chi e' senza riga si vede in dbops.vw_operatori_senza_emittente. Il perimetro lo calcola script.fn_get_emittenti_scope_pk_ids (in convenzione soggetto-ruolo script.fn_get_emittenti_scope_sr_ids): le policy lo confrontano con script.fn_scope_ef_perimetro, verbi e guard chiedono di una chiave con script.fn_scope_ef_via.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| auth_user_id | integer | NO |  |
| emittente_fiscale_id | bigint | NO |  |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_config_user_emittenti_fiscali_auth_user | auth_user_id |
| FOREIGN KEY | fk_user_emittenti_fiscali_emittente | emittente_fiscale_id |
| PRIMARY KEY | pk_user_emittenti_fiscali | id |
| UNIQUE | uq_user_emittenti_fiscali_auth_user | auth_user_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_user_emittenti_fiscali_emittente_id | `CREATE INDEX ix_user_emittenti_fiscali_emittente_id ON config.user_emittenti_fiscali USING btree (emittente_fiscale_id)` |
| pk_user_emittenti_fiscali | `CREATE UNIQUE INDEX pk_user_emittenti_fiscali ON config.user_emittenti_fiscali USING btree (id)` |
| uq_user_emittenti_fiscali_auth_user | `CREATE UNIQUE INDEX uq_user_emittenti_fiscali_auth_user ON config.user_emittenti_fiscali USING btree (auth_user_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_user_emittenti_fiscali_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('emittente_fiscale_id', 'E_EMITTENTE_NON_MODIFICABILE')` |
| trg_user_emittenti_fiscali_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_user_emittenti_fiscali_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_user_emittenti_fiscali_a10_emittenti_fiscali_require_4dae7e | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_fiscale_id', 'id')` |
| trg_user_emittenti_fiscali_a10_emittenti_fiscali_require_4dae7e | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_fiscale_id', 'id')` |
| trg_user_emittenti_fiscali_a10_guard_delete_dlt | BEFORE | DELETE | `EXECUTE FUNCTION config.trgfn_user_emittenti_fiscali_guard_delete()` |
| trg_user_emittenti_fiscali_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_user_emittenti_fiscali_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_user_emittenti_fiscali_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_user_emittenti_fiscali_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_user_emittenti_fiscali_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('user_emittenti_fiscali_id')` |
| trg_user_emittenti_fiscali_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('user_emittenti_fiscali_id')` |

---
{% include-markdown "signature-core.md" %}
