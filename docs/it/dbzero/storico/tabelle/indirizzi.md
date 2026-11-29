{% include-markdown "it/dbzero/storico/manual/indirizzi.md" %}
# 📚 Tabella `indirizzi`

> 📝 **Descrizione**
>
> Storico degli indirizzi associati a soggetto/ruolo per tipo indirizzo

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | integer | NO |  |
| valid_from | timestamp with time zone | NO | now() |
| valid_to | timestamp with time zone | YES |  |
| data_insert | timestamp with time zone | YES | now() |
| user_insert | text | YES | script.fn_nome_utente_di_sessione() |
| indirizzi_id | bigint | YES |  |
| snapshot | jsonb | NO |  |
| tipo_operazione | smallint | NO |  |
| tx_id | uuid | YES |  |
| change_type | character(1) | NO | 'A'::bpchar |
| origine_schema | text | NO |  |
| scope_emittente_fiscale_id | bigint | YES |  |
| ruolo_sessione | text | YES | SESSION_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| PRIMARY KEY | pk_indirizzi | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_indirizzi_scope_ef | `CREATE INDEX ix_indirizzi_scope_ef ON storico.indirizzi USING btree (scope_emittente_fiscale_id)` |
| pk_indirizzi | `CREATE UNIQUE INDEX pk_indirizzi ON storico.indirizzi USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_indirizzi_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_indirizzi_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
