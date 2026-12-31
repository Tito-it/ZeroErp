{% include-markdown "it/dbzero/shop/manual/categorie.md" %}
# 📚 Tabella `categorie`

> 📝 **Descrizione**
>
> Le categorie del negozio: cio' che il cliente tocca per filtrare il catalogo. Un elenco a un livello, separato da gruppo e tipologia dell'articolo, che decidono anche l'IVA. La riga senza azienda e' comune a tutte le aziende e la scrive il solo SUPER_ADMIN; ogni azienda puo' avere le sue accanto a quelle comuni. La scrive shop.fn_categoria_scrivi; l'applicazione legge. Una categoria con degli articoli non si cancella: si spegne, e il cliente non la vede piu'.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| emittente_soggetto_ruolo_id | bigint | YES |  |
| codice | character varying(30) | NO |  |
| descrizione | character varying(120) | NO |  |
| ordine | integer | NO | 0 |
| attivo | boolean | NO | true |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_categorie_codice_non_vuoto |  |
| CHECK | chk_categorie_descrizione_non_vuota |  |
| FOREIGN KEY | fk_categorie_emittente_sr | emittente_soggetto_ruolo_id |
| PRIMARY KEY | pk_categorie | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_categorie | `CREATE UNIQUE INDEX pk_categorie ON shop.categorie USING btree (id)` |
| uq_categorie_emittente_codice | `CREATE UNIQUE INDEX uq_categorie_emittente_codice ON shop.categorie USING btree (emittente_soggetto_ruolo_id, codice) NULLS NOT DISTINCT` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_categorie_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_categorie_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_categorie_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('emittente_soggetto_ruolo_id', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_categorie_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_categorie_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_categorie_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_categorie_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_categorie_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_categorie_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_categorie_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_categorie_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
