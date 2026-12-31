{% include-markdown "it/dbzero/shop/manual/articoli_vendibili.md" %}
# 📚 Tabella `articoli_vendibili`

> 📝 **Descrizione**
>
> Che cosa e' in vendita nel negozio dell'area clienti: una riga per articolo e azienda, che dice si' o no. La riga senza azienda vale per tutte le aziende e la scrive il solo SUPER_ADMIN; la riga di un'azienda vince su quella generale, anche quando dice no, e porta le sue categorie senza sommarle a quelle generali. L'articolo resta comune a tutte le aziende. Entra in vetrina la sola merce (E_SHOP_ARTICOLO_NON_MERCE). Che un articolo vendibile si veda davvero lo dice shop.fn_articolo_in_vista, che guarda anche il listino dell'utility e la riga d'ordine. La scrive shop.fn_vendibile_scrivi; l'applicazione legge. E' anagrafica dell'articolo, non un suo uso: non lo rende «usato» (catalogo.fn_articolo_usato) e se ne va con lui.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| articolo_id | uuid | NO |  |
| emittente_soggetto_ruolo_id | bigint | YES |  |
| vendibile | boolean | NO |  |
| omaggio | boolean | NO | false |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_articoli_vendibili_omaggio_solo_azienda |  |
| FOREIGN KEY | fk_articoli_vendibili_articolo | articolo_id |
| FOREIGN KEY | fk_articoli_vendibili_emittente_sr | emittente_soggetto_ruolo_id |
| PRIMARY KEY | pk_articoli_vendibili | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_articoli_vendibili | `CREATE UNIQUE INDEX pk_articoli_vendibili ON shop.articoli_vendibili USING btree (id)` |
| uq_articoli_vendibili_articolo_emittente | `CREATE UNIQUE INDEX uq_articoli_vendibili_articolo_emittente ON shop.articoli_vendibili USING btree (articolo_id, emittente_soggetto_ruolo_id) NULLS NOT DISTINCT` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_articoli_vendibili_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('articolo_id', 'E_COLONNA_NON_MODIFICABILE', 'emittente_soggetto_ruolo_id', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_articoli_vendibili_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articoli_vendibili_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articoli_vendibili_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articoli_vendibili_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articoli_vendibili_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_articoli_vendibili_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
