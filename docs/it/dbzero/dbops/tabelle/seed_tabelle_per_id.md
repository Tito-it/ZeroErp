{% include-markdown "it/dbzero/dbops/manual/seed_tabelle_per_id.md" %}
# 📚 Tabella `seed_tabelle_per_id`

> 📝 **Descrizione**
>
> Le tabelle che il programma semina da un CSV con l'id scritto: una riga per tabella. In queste tabelle l'id e' diviso in due: i numeri sotto la soglia sono del programma (gli id dei CSV), da li' in su dell'installazione, che li prende dalla sequenza. Cosi' una riga nuova del seed non arriva mai sull'id di una riga creata dall'installazione. La soglia e la sequenza di ogni tabella le rende dbops.fn_tabelle_id_riservato(); le sequenze le porta alla soglia un passo di fine migrazione. Chi aggiunge un seed con l'id su una tabella nuova la iscrive qui (db/changelog/migrations_v2/80_data/sql/dbops/seed_tabelle_per_id.csv): lo pretende scripts/guardrail_forme_changeset.py, regola seed-id-non-iscritto. Lo scrive solo la migrazione.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | integer | NO |  |
| schema_name | text | NO |  |
| table_name | text | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_seed_tabelle_per_id_nome_tabella |  |
| PRIMARY KEY | pk_seed_tabelle_per_id | id |
| UNIQUE | uq_seed_tabelle_per_id_tabella | schema_name, table_name |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_seed_tabelle_per_id | `CREATE UNIQUE INDEX pk_seed_tabelle_per_id ON dbops.seed_tabelle_per_id USING btree (id)` |
| uq_seed_tabelle_per_id_tabella | `CREATE UNIQUE INDEX uq_seed_tabelle_per_id_tabella ON dbops.seed_tabelle_per_id USING btree (schema_name, table_name)` |

---
{% include-markdown "signature-core.md" %}
