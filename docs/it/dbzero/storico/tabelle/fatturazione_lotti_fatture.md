{% include-markdown "it/dbzero/storico/manual/fatturazione_lotti_fatture.md" %}
# 📚 Tabella `fatturazione_lotti_fatture`

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO | nextval('storico.fatturazione_lotti_fatture_id_seq'::regclass) |
| fatturazione_lotti_fatture_id | bigint | NO |  |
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
| PRIMARY KEY | pk_storico_fatturazione_lotti_fatture | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_fatturazione_lotti_fatture_fatturazione_lotti_fatture_id_fk | `CREATE INDEX ix_fatturazione_lotti_fatture_fatturazione_lotti_fatture_id_fk ON storico.fatturazione_lotti_fatture USING btree (fatturazione_lotti_fatture_id)` |
| ix_fatturazione_lotti_fatture_scope_ef | `CREATE INDEX ix_fatturazione_lotti_fatture_scope_ef ON storico.fatturazione_lotti_fatture USING btree (scope_emittente_fiscale_id)` |
| pk_storico_fatturazione_lotti_fatture | `CREATE UNIQUE INDEX pk_storico_fatturazione_lotti_fatture ON storico.fatturazione_lotti_fatture USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_fatturazione_lotti_fatture_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_fatturazione_lotti_fatture_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
