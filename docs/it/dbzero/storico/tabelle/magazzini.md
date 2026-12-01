{% include-markdown "it/dbzero/storico/manual/magazzini.md" %}
# 📚 Tabella `magazzini`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.magazzini_id_seq'::regclass) |
| magazzini_id | bigint | NO |  |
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
| PRIMARY KEY | pk_storico_magazzini | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_magazzini_magazzini_id_fk | `CREATE INDEX ix_magazzini_magazzini_id_fk ON storico.magazzini USING btree (magazzini_id)` |
| ix_magazzini_scope_ef | `CREATE INDEX ix_magazzini_scope_ef ON storico.magazzini USING btree (scope_emittente_fiscale_id)` |
| pk_storico_magazzini | `CREATE UNIQUE INDEX pk_storico_magazzini ON storico.magazzini USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_magazzini_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_magazzini_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
