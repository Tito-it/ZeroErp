{% include-markdown "it/dbzero/config/manual/storico_set_storicizza.md" %}
# 📚 Tabella `storico_set_storicizza`

> 📝 **Descrizione**
>
> Il registro delle madri storicizzate: una madre ha lo storico se e solo se ha una riga qui. È l'unico marcatore della classe: lo leggono il provisioning della shadow (dbops.fn_run_automations_storico_provision), il montaggio del trigger (dbops.fn_run_automations_storico, che smonta il trigger dalle madri fuori registro) e il trigger script.trgfn_storico_generic, che fuori registro non scrive. È un seed dichiarato, dal CSV di 80_data: una tabella è storicizzata perché qualcuno l'ha scritto, non per un default di colonna. L'applicazione la legge soltanto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| table_name | text | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| classe | text | NO |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_storico_set_storicizza_classe |  |
| PRIMARY KEY | storico_set_storicizza_pkey | table_name |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| storico_set_storicizza_pkey | `CREATE UNIQUE INDEX storico_set_storicizza_pkey ON config.storico_set_storicizza USING btree (table_name)` |

---
{% include-markdown "signature-core.md" %}
