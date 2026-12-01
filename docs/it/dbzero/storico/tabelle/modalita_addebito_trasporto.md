# 📚 Tabella `modalita_addebito_trasporto`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.modalita_addebito_trasporto_id_seq'::regclass) |
| modalita_addebito_trasporto_id | bigint | NO |  |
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
| PRIMARY KEY | pk_storico_modalita_addebito_trasporto | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_modalita_addebito_trasporto_modalita_addebito_trasporto_id_f | `CREATE INDEX ix_modalita_addebito_trasporto_modalita_addebito_trasporto_id_f ON storico.modalita_addebito_trasporto USING btree (modalita_addebito_trasporto_id)` |
| ix_modalita_addebito_trasporto_scope_ef | `CREATE INDEX ix_modalita_addebito_trasporto_scope_ef ON storico.modalita_addebito_trasporto USING btree (scope_emittente_fiscale_id)` |
| pk_storico_modalita_addebito_trasporto | `CREATE UNIQUE INDEX pk_storico_modalita_addebito_trasporto ON storico.modalita_addebito_trasporto USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_modalita_addebito_trasporto_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_modalita_addebito_trasporto_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
