# 📚 Tabella `articoli_spesa`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.articoli_spesa_id_seq'::regclass) |
| articoli_spesa_id | integer | NO |  |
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
| PRIMARY KEY | pk_storico_articoli_spesa | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_articoli_spesa_articoli_spesa_id_fk | `CREATE INDEX ix_articoli_spesa_articoli_spesa_id_fk ON storico.articoli_spesa USING btree (articoli_spesa_id)` |
| ix_articoli_spesa_scope_ef | `CREATE INDEX ix_articoli_spesa_scope_ef ON storico.articoli_spesa USING btree (scope_emittente_fiscale_id)` |
| pk_storico_articoli_spesa | `CREATE UNIQUE INDEX pk_storico_articoli_spesa ON storico.articoli_spesa USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_articoli_spesa_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_articoli_spesa_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
