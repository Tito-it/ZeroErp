{% include-markdown "it/dbzero/storico/manual/ddt.md" %}
# 📚 Tabella `ddt`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.ddt_id_seq'::regclass) |
| ddt_id | bigint | NO |  |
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
| PRIMARY KEY | pk_storico_ddt | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_ddt_ddt_id_fk | `CREATE INDEX ix_ddt_ddt_id_fk ON storico.ddt USING btree (ddt_id)` |
| ix_ddt_scope_ef | `CREATE INDEX ix_ddt_scope_ef ON storico.ddt USING btree (scope_emittente_fiscale_id)` |
| pk_storico_ddt | `CREATE UNIQUE INDEX pk_storico_ddt ON storico.ddt USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_ddt_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_ddt_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
