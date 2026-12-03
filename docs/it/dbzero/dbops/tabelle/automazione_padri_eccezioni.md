# 📚 Tabella `automazione_padri_eccezioni`

> 📝 **Descrizione**
>
> Le tabelle su cui l'automazione PADRI_ESISTENTI NON monta il controllo della chiave inesistente. La regola e' per esclusione: ogni tabella dell'ambito con almeno una FK monocolonna riceve il trigger script.trgfn_padri_esistenti, che rifiuta una chiave che il padre non ha con E_PADRE_INESISTENTE e il campo, prima della FK. Qui stanno le tabelle su cui il trigger non puo' girare (le scrive un ruolo che non vede dbops) o non deve, col motivo obbligatorio. Una riga toglie il trigger al giro successivo (dbops.fn_run_automations_padri_esistenti, azione TOGLIE). Seed da 80_data (CSV dbops/automazione_padri_eccezioni.csv).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | integer | NO |  |
| schema_name | text | NO |  |
| table_name | text | NO |  |
| motivo | text | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_automazione_padri_eccezioni_motivo |  |
| CHECK | chk_automazione_padri_eccezioni_nomi_forma |  |
| PRIMARY KEY | pk_automazione_padri_eccezioni | id |
| UNIQUE | uq_automazione_padri_eccezioni_tabella | schema_name, table_name |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_automazione_padri_eccezioni | `CREATE UNIQUE INDEX pk_automazione_padri_eccezioni ON dbops.automazione_padri_eccezioni USING btree (id)` |
| uq_automazione_padri_eccezioni_tabella | `CREATE UNIQUE INDEX uq_automazione_padri_eccezioni_tabella ON dbops.automazione_padri_eccezioni USING btree (schema_name, table_name)` |

---
{% include-markdown "signature-core.md" %}
