# 📚 Tabella `unita_organizzative`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.unita_organizzative_id_seq'::regclass) |
| unita_organizzative_id | integer | NO |  |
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
| PRIMARY KEY | pk_storico_unita_organizzative | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_unita_organizzative_scope_ef | `CREATE INDEX ix_unita_organizzative_scope_ef ON storico.unita_organizzative USING btree (scope_emittente_fiscale_id)` |
| ix_unita_organizzative_unita_organizzative_id_fk | `CREATE INDEX ix_unita_organizzative_unita_organizzative_id_fk ON storico.unita_organizzative USING btree (unita_organizzative_id)` |
| pk_storico_unita_organizzative | `CREATE UNIQUE INDEX pk_storico_unita_organizzative ON storico.unita_organizzative USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_unita_organizzative_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_unita_organizzative_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
