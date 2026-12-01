{% include-markdown "it/dbzero/storico/manual/catasto_unita_immobiliari.md" %}
# 📚 Tabella `catasto_unita_immobiliari`

> 📝 **Descrizione**
>
> Storico snapshot (JSONB) per anagrafiche.catasto_unita_immobiliari con campi di audit e tx_id.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| valid_from | timestamp with time zone | NO | now() |
| valid_to | timestamp with time zone | YES |  |
| change_type | character(1) | YES | 'A'::bpchar |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | script.fn_nome_utente_di_sessione() |
| catasto_unita_immobiliari_id | bigint | NO |  |
| snapshot | jsonb | NO |  |
| tipo_operazione | smallint | YES |  |
| tx_id | uuid | YES |  |
| origine_schema | text | NO |  |
| scope_emittente_fiscale_id | bigint | YES |  |
| ruolo_sessione | text | YES | SESSION_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| PRIMARY KEY | pk_storico_catasto_unita_immobiliari | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_catasto_unita_immobiliari_scope_ef | `CREATE INDEX ix_catasto_unita_immobiliari_scope_ef ON storico.catasto_unita_immobiliari USING btree (scope_emittente_fiscale_id)` |
| pk_storico_catasto_unita_immobiliari | `CREATE UNIQUE INDEX pk_storico_catasto_unita_immobiliari ON storico.catasto_unita_immobiliari USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_catasto_unita_immobiliari_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_catasto_unita_immobiliari_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
