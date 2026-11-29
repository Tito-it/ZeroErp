{% include-markdown "it/dbzero/storico/manual/articolo_regole_fatturazione.md" %}
# 📚 Tabella `articolo_regole_fatturazione`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.articolo_regole_fatturazione_id_seq'::regclass) |
| articolo_regole_fatturazione_id | bigint | NO |  |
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
| PRIMARY KEY | pk_storico_articolo_regole_fatturazione | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_articolo_regole_fatturazione_articolo_regole_fatturazione_id | `CREATE INDEX ix_articolo_regole_fatturazione_articolo_regole_fatturazione_id ON storico.articolo_regole_fatturazione USING btree (articolo_regole_fatturazione_id)` |
| ix_articolo_regole_fatturazione_scope_ef | `CREATE INDEX ix_articolo_regole_fatturazione_scope_ef ON storico.articolo_regole_fatturazione USING btree (scope_emittente_fiscale_id)` |
| pk_storico_articolo_regole_fatturazione | `CREATE UNIQUE INDEX pk_storico_articolo_regole_fatturazione ON storico.articolo_regole_fatturazione USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_articolo_regole_fatturazione_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_articolo_regole_fatturazione_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
