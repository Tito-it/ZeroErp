# 📚 Tabella `assets_ownership`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.assets_ownership_id_seq'::regclass) |
| assets_ownership_id | bigint | NO |  |
| change_type | character(1) | YES | 'A'::bpchar |
| tipo_operazione | smallint | YES |  |
| snapshot | jsonb | YES |  |
| user_insert | text | YES | script.fn_nome_utente_di_sessione() |
| data_insert | timestamp with time zone | YES | now() |
| tx_id | uuid | YES |  |
| valid_from | timestamp with time zone | YES | now() |
| valid_to | timestamp with time zone | YES |  |
| origine_schema | text | NO |  |
| scope_emittente_fiscale_id | bigint | YES |  |
| ruolo_sessione | text | YES | SESSION_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| PRIMARY KEY | pk_storico_assets_ownership | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_assets_ownership_assets_ownership_id_fk | `CREATE INDEX ix_assets_ownership_assets_ownership_id_fk ON storico.assets_ownership USING btree (assets_ownership_id)` |
| ix_assets_ownership_scope_ef | `CREATE INDEX ix_assets_ownership_scope_ef ON storico.assets_ownership USING btree (scope_emittente_fiscale_id)` |
| pk_storico_assets_ownership | `CREATE UNIQUE INDEX pk_storico_assets_ownership ON storico.assets_ownership USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_assets_ownership_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_assets_ownership_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
