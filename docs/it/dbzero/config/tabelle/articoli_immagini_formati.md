{% include-markdown "it/dbzero/config/manual/articoli_immagini_formati.md" %}
# 📚 Tabella `articoli_immagini_formati`

> 📝 **Descrizione**
>
> I formati di file ammessi per le immagini di un articolo (catalogo.articoli_immagini). Li fa valere catalogo.fn_aggiungi_immagine_articolo, e il backend legge da qui la lista da controllare sui byte. Sono formati a punti: un formato vettoriale puo' contenere codice, e l'immagine arriva nel browser del cliente. Un formato entra o esce con un changeSet; l'applicazione legge soltanto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| formato_file_id | bigint | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_articoli_immagini_formati_formato | formato_file_id |
| PRIMARY KEY | pk_articoli_immagini_formati | id |
| UNIQUE | uq_articoli_immagini_formati_formato | formato_file_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_articoli_immagini_formati | `CREATE UNIQUE INDEX pk_articoli_immagini_formati ON config.articoli_immagini_formati USING btree (id)` |
| uq_articoli_immagini_formati_formato | `CREATE UNIQUE INDEX uq_articoli_immagini_formati_formato ON config.articoli_immagini_formati USING btree (formato_file_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_articoli_immagini_formati_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articoli_immagini_formati_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articoli_immagini_formati_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articoli_immagini_formati_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articoli_immagini_formati_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_articoli_immagini_formati_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
