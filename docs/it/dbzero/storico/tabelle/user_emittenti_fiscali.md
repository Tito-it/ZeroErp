{% include-markdown "it/dbzero/storico/manual/user_emittenti_fiscali.md" %}
# 📚 Tabella `user_emittenti_fiscali`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.user_emittenti_fiscali_id_seq'::regclass) |
| user_emittenti_fiscali_id | bigint | NO |  |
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
| PRIMARY KEY | pk_storico_user_emittenti_fiscali | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_user_emittenti_fiscali_scope_ef | `CREATE INDEX ix_user_emittenti_fiscali_scope_ef ON storico.user_emittenti_fiscali USING btree (scope_emittente_fiscale_id)` |
| ix_user_emittenti_fiscali_user_emittenti_fiscali_id_fk | `CREATE INDEX ix_user_emittenti_fiscali_user_emittenti_fiscali_id_fk ON storico.user_emittenti_fiscali USING btree (user_emittenti_fiscali_id)` |
| pk_storico_user_emittenti_fiscali | `CREATE UNIQUE INDEX pk_storico_user_emittenti_fiscali ON storico.user_emittenti_fiscali USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_user_emittenti_fiscali_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_user_emittenti_fiscali_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
