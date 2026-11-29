# 📚 Tabella `soggetti_titoli_iva_movimenti`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.soggetti_titoli_iva_movimenti_id_seq'::regclass) |
| soggetti_titoli_iva_movimenti_id | bigint | NO |  |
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
| PRIMARY KEY | pk_storico_soggetti_titoli_iva_movimenti | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_soggetti_titoli_iva_movimenti_scope_ef | `CREATE INDEX ix_soggetti_titoli_iva_movimenti_scope_ef ON storico.soggetti_titoli_iva_movimenti USING btree (scope_emittente_fiscale_id)` |
| ix_soggetti_titoli_iva_movimenti_soggetti_titoli_iva_movimenti_ | `CREATE INDEX ix_soggetti_titoli_iva_movimenti_soggetti_titoli_iva_movimenti_ ON storico.soggetti_titoli_iva_movimenti USING btree (soggetti_titoli_iva_movimenti_id)` |
| pk_storico_soggetti_titoli_iva_movimenti | `CREATE UNIQUE INDEX pk_storico_soggetti_titoli_iva_movimenti ON storico.soggetti_titoli_iva_movimenti USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_soggetti_titoli_iva_movimenti_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_soggetti_titoli_iva_movimenti_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
