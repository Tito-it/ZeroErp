# 📚 Tabella `canali_pratiche`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.canali_pratiche_id_seq'::regclass) |
| canali_pratiche_id | integer | NO |  |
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
| PRIMARY KEY | pk_storico_canali_pratiche | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_canali_pratiche_canali_pratiche_id_fk | `CREATE INDEX ix_canali_pratiche_canali_pratiche_id_fk ON storico.canali_pratiche USING btree (canali_pratiche_id)` |
| ix_canali_pratiche_scope_ef | `CREATE INDEX ix_canali_pratiche_scope_ef ON storico.canali_pratiche USING btree (scope_emittente_fiscale_id)` |
| pk_storico_canali_pratiche | `CREATE UNIQUE INDEX pk_storico_canali_pratiche ON storico.canali_pratiche USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_canali_pratiche_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_canali_pratiche_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
