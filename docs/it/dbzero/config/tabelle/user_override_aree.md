{% include-markdown "it/dbzero/config/manual/user_override_aree.md" %}
# 📚 Tabella `user_override_aree`

> 📝 **Descrizione**
>
> Override individuale su area funzionale. Sovrascrive il profilo del reparto.
>  Supporta validita' temporale per deleghe o restrizioni temporanee.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| auth_user_id | integer | NO |  |
| area_id | integer | NO |  |
| livello | config.livello_accesso | NO |  |
| motivo | text | YES |  |
| valido_dal | date | YES | script.fn_data_operativa() |
| valido_al | date | YES |  |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |
| validita | daterange | NO |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_user_override_aree_validita |  |
| FOREIGN KEY | fk_config_user_override_aree_auth_user | auth_user_id |
| FOREIGN KEY | fk_user_override_aree_area | area_id |
| PRIMARY KEY | pk_user_override_aree | id |
| UNIQUE | uq_user_override_aree_user_area | auth_user_id, area_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_user_override_aree_area_id | `CREATE INDEX ix_user_override_aree_area_id ON config.user_override_aree USING btree (area_id)` |
| pk_user_override_aree | `CREATE UNIQUE INDEX pk_user_override_aree ON config.user_override_aree USING btree (id)` |
| uq_user_override_aree_user_area | `CREATE UNIQUE INDEX uq_user_override_aree_user_area ON config.user_override_aree USING btree (auth_user_id, area_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_user_override_aree_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_user_override_aree_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_user_override_aree_a10_aree_funzionali_require_attiv_bb335d | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'aree_funzionali', 'attivo', 'area_id', 'id')` |
| trg_user_override_aree_a10_aree_funzionali_require_attiv_bb335d | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'aree_funzionali', 'attivo', 'area_id', 'id')` |
| trg_user_override_aree_a10_date_validita_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_date_validita()` |
| trg_user_override_aree_a10_date_validita_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_date_validita()` |
| trg_user_override_aree_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_user_override_aree_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_user_override_aree_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_user_override_aree_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_user_override_aree_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('user_override_aree_id')` |
| trg_user_override_aree_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('user_override_aree_id')` |

---
{% include-markdown "signature-core.md" %}
