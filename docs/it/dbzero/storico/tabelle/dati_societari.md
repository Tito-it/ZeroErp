{% include-markdown "it/dbzero/storico/manual/dati_societari.md" %}
# 📚 Tabella `dati_societari`

> 📝 **Descrizione**
>
> Tabella storica per i dati_societari con snapshot JSONB e campi di audit

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| valid_from | timestamp with time zone | NO | now() |
| valid_to | timestamp with time zone | YES |  |
| change_type | character(1) | YES | 'A'::bpchar |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | script.fn_nome_utente_di_sessione() |
| dati_societari_id | bigint | NO |  |
| snapshot | jsonb | NO |  |
| tipo_operazione | smallint | YES |  |
| tx_id | uuid | YES |  |
| origine_schema | text | NO |  |
| scope_emittente_fiscale_id | bigint | YES |  |
| ruolo_sessione | text | YES | SESSION_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| PRIMARY KEY | pk_storico_dati_societari | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_dati_societari_scope_ef | `CREATE INDEX ix_dati_societari_scope_ef ON storico.dati_societari USING btree (scope_emittente_fiscale_id)` |
| pk_storico_dati_societari | `CREATE UNIQUE INDEX pk_storico_dati_societari ON storico.dati_societari USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_dati_societari_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_dati_societari_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
