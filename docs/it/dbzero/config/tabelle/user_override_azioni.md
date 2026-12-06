{% include-markdown "it/dbzero/config/manual/user_override_azioni.md" %}
# 📚 Tabella `user_override_azioni`

> 📝 **Descrizione**
>
> Override individuale su azione di processo.
>  Sovrascrive l'abilitazione ereditata dal reparto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| auth_user_id | integer | NO |  |
| azione_id | integer | NO |  |
| abilitata | boolean | NO |  |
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
| CHECK | chk_user_override_azioni_validita |  |
| FOREIGN KEY | fk_config_user_override_azioni_auth_user | auth_user_id |
| FOREIGN KEY | fk_user_override_azioni_azione | azione_id |
| PRIMARY KEY | pk_user_override_azioni | id |
| UNIQUE | uq_user_override_azioni_user_azione | auth_user_id, azione_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_user_override_azioni_azione_id | `CREATE INDEX ix_user_override_azioni_azione_id ON config.user_override_azioni USING btree (azione_id)` |
| pk_user_override_azioni | `CREATE UNIQUE INDEX pk_user_override_azioni ON config.user_override_azioni USING btree (id)` |
| uq_user_override_azioni_user_azione | `CREATE UNIQUE INDEX uq_user_override_azioni_user_azione ON config.user_override_azioni USING btree (auth_user_id, azione_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_user_override_azioni_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_user_override_azioni_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_user_override_azioni_a10_azioni_processo_require_att_9319b4 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'azioni_processo', 'attivo', 'azione_id', 'id')` |
| trg_user_override_azioni_a10_azioni_processo_require_att_9319b4 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'azioni_processo', 'attivo', 'azione_id', 'id')` |
| trg_user_override_azioni_a10_date_validita_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_date_validita()` |
| trg_user_override_azioni_a10_date_validita_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_date_validita()` |
| trg_user_override_azioni_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_user_override_azioni_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_user_override_azioni_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_user_override_azioni_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_user_override_azioni_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('user_override_azioni_id')` |
| trg_user_override_azioni_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('user_override_azioni_id')` |

---
{% include-markdown "signature-core.md" %}
