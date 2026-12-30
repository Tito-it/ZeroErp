{% include-markdown "it/dbzero/catalogo/manual/articoli_immagini.md" %}
# 📚 Tabella `articoli_immagini`

> 📝 **Descrizione**
>
> Le immagini di un articolo, quante servono: comuni a tutte le aziende, come l'articolo. La riga descrive il file, che sta nello storage. Una e' la principale, quella che il catalogo del negozio mostra accanto all'articolo. Le scrivono solo catalogo.fn_aggiungi_immagine_articolo, catalogo.fn_ordina_immagini_articolo e catalogo.fn_togli_immagine_articolo; l'applicazione legge. Il cliente le riceve dal negozio, per i soli articoli che vede. Non ha storico: il file tolto si cancella, e una versione ne nominerebbe la chiave a vuoto. E' anagrafica dell'articolo: non lo rende «usato», non ne ferma lo spegnimento e si cambia anche ad articolo spento.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| articolo_id | uuid | NO |  |
| ordine | integer | NO | 0 |
| principale | boolean | NO | false |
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
| CHECK | chk_articoli_immagini_file_name_non_vuoto |  |
| CHECK | chk_articoli_immagini_file_size_pos |  |
| CHECK | chk_articoli_immagini_mime_type_non_vuoto |  |
| CHECK | chk_articoli_immagini_sha256_forma |  |
| CHECK | chk_articoli_immagini_storage_key_non_vuoto |  |
| FOREIGN KEY | fk_articoli_immagini_articolo | articolo_id |
| PRIMARY KEY | pk_articoli_immagini | id |
| UNIQUE | uq_articoli_immagini_storage_key | storage_key |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_articoli_immagini_articolo_ordine | `CREATE INDEX ix_articoli_immagini_articolo_ordine ON catalogo.articoli_immagini USING btree (articolo_id, ordine, id)` |
| pk_articoli_immagini | `CREATE UNIQUE INDEX pk_articoli_immagini ON catalogo.articoli_immagini USING btree (id)` |
| uq_articoli_immagini_principale | `CREATE UNIQUE INDEX uq_articoli_immagini_principale ON catalogo.articoli_immagini USING btree (articolo_id) WHERE principale` |
| uq_articoli_immagini_storage_key | `CREATE UNIQUE INDEX uq_articoli_immagini_storage_key ON catalogo.articoli_immagini USING btree (storage_key)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_articoli_immagini_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('articolo_id', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_articoli_immagini_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articoli_immagini_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articoli_immagini_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articoli_immagini_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articoli_immagini_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_articoli_immagini_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
