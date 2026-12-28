{% include-markdown "it/dbzero/anagrafiche/manual/soggetti_immagini.md" %}
# 📚 Tabella `soggetti_immagini`

> 📝 **Descrizione**
>
> L'immagine di un soggetto, al piu' una (uq_soggetti_immagini_soggetto): il logo di un'azienda, la foto di una persona. La riga descrive il file, che sta nello storage. La scrivono solo anagrafiche.fn_imposta_immagine_soggetto e anagrafiche.fn_togli_immagine_soggetto; l'applicazione legge. L'operatore vede tutte le immagini, come vede tutti i soggetti; il cliente la propria e quella dell'azienda da cui entra. Non ha storico: il file sostituito si cancella, e una versione ne nominerebbe la chiave a vuoto. E' una parte del soggetto: non ne ferma lo spegnimento e si cambia anche a soggetto spento. Il logo delle stampe non sta qui, sta fra le risorse dei modelli (documenti.template_asset), dove un file non cambia mai.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| soggetto_id | uuid | NO |  |
| mime_type | character varying(120) | NO |  |
| file_name | text | NO |  |
| file_size_bytes | bigint | NO |  |
| storage_key | text | NO |  |
| sha256 | character varying(64) | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_soggetti_immagini_file_name_non_vuoto |  |
| CHECK | chk_soggetti_immagini_file_size_pos |  |
| CHECK | chk_soggetti_immagini_mime_type_non_vuoto |  |
| CHECK | chk_soggetti_immagini_sha256_forma |  |
| CHECK | chk_soggetti_immagini_storage_key_non_vuoto |  |
| FOREIGN KEY | fk_soggetti_immagini_soggetto | soggetto_id |
| PRIMARY KEY | pk_soggetti_immagini | id |
| UNIQUE | uq_soggetti_immagini_soggetto | soggetto_id |
| UNIQUE | uq_soggetti_immagini_storage_key | storage_key |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_soggetti_immagini | `CREATE UNIQUE INDEX pk_soggetti_immagini ON anagrafiche.soggetti_immagini USING btree (id)` |
| uq_soggetti_immagini_soggetto | `CREATE UNIQUE INDEX uq_soggetti_immagini_soggetto ON anagrafiche.soggetti_immagini USING btree (soggetto_id)` |
| uq_soggetti_immagini_storage_key | `CREATE UNIQUE INDEX uq_soggetti_immagini_storage_key ON anagrafiche.soggetti_immagini USING btree (storage_key)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_soggetti_immagini_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('soggetto_id', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_soggetti_immagini_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_soggetti_immagini_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_soggetti_immagini_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_soggetti_immagini_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_soggetti_immagini_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_soggetti_immagini_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
