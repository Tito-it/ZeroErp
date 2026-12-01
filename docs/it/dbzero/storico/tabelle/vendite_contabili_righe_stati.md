# 📚 Tabella `vendite_contabili_righe_stati`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.vendite_contabili_righe_stati_id_seq'::regclass) |
| vendite_contabili_righe_stati_id | smallint | NO |  |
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
| PRIMARY KEY | pk_storico_vendite_contabili_righe_stati | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_vendite_contabili_righe_stati_scope_ef | `CREATE INDEX ix_vendite_contabili_righe_stati_scope_ef ON storico.vendite_contabili_righe_stati USING btree (scope_emittente_fiscale_id)` |
| ix_vendite_contabili_righe_stati_vendite_contabili_righe_stati_ | `CREATE INDEX ix_vendite_contabili_righe_stati_vendite_contabili_righe_stati_ ON storico.vendite_contabili_righe_stati USING btree (vendite_contabili_righe_stati_id)` |
| pk_storico_vendite_contabili_righe_stati | `CREATE UNIQUE INDEX pk_storico_vendite_contabili_righe_stati ON storico.vendite_contabili_righe_stati USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_vendite_contabili_righe_stati_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_vendite_contabili_righe_stati_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
