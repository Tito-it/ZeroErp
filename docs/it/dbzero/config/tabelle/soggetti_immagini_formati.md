{% include-markdown "it/dbzero/config/manual/soggetti_immagini_formati.md" %}
# 📚 Tabella `soggetti_immagini_formati`

> 📝 **Descrizione**
>
> I formati di file ammessi per l'immagine di un soggetto (anagrafiche.soggetti_immagini). Li fa valere anagrafiche.fn_imposta_immagine_soggetto, e il backend legge da qui la lista da controllare sui byte. Sono formati a punti: un formato vettoriale puo' contenere codice, e l'immagine la carica chiunque possa modificare un soggetto. Un formato entra o esce con un changeSet; l'applicazione legge soltanto.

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
| FOREIGN KEY | fk_soggetti_immagini_formati_formato | formato_file_id |
| PRIMARY KEY | pk_soggetti_immagini_formati | id |
| UNIQUE | uq_soggetti_immagini_formati_formato | formato_file_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_soggetti_immagini_formati | `CREATE UNIQUE INDEX pk_soggetti_immagini_formati ON config.soggetti_immagini_formati USING btree (id)` |
| uq_soggetti_immagini_formati_formato | `CREATE UNIQUE INDEX uq_soggetti_immagini_formati_formato ON config.soggetti_immagini_formati USING btree (formato_file_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_soggetti_immagini_formati_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_soggetti_immagini_formati_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_soggetti_immagini_formati_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_soggetti_immagini_formati_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_soggetti_immagini_formati_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_soggetti_immagini_formati_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
