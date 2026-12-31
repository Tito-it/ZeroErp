{% include-markdown "it/dbzero/shop/manual/articoli_vendibili_categorie.md" %}
# 📚 Tabella `articoli_vendibili_categorie`

> 📝 **Descrizione**
>
> Le categorie di una riga «vendibile», quante servono: lo stesso articolo si mostra in piu' categorie senza duplicarlo. Sono legate alla riga vendibile e non all'articolo, cosi' la riga di un'azienda porta le sue. La riga di un'azienda prende le categorie sue e quelle comuni; la riga generale solo quelle comuni (E_SHOP_CATEGORIA_ALTRA_AZIENDA). Le scrive shop.fn_vendibile_scrivi, insieme alla riga.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| articolo_vendibile_id | bigint | NO |  |
| categoria_id | bigint | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_articoli_vendibili_categorie_articolo_vendibile | articolo_vendibile_id |
| FOREIGN KEY | fk_articoli_vendibili_categorie_categoria | categoria_id |
| PRIMARY KEY | pk_articoli_vendibili_categorie | id |
| UNIQUE | uq_articoli_vendibili_categorie_vendibile_categoria | articolo_vendibile_id, categoria_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_articoli_vendibili_categorie_categoria_id | `CREATE INDEX ix_articoli_vendibili_categorie_categoria_id ON shop.articoli_vendibili_categorie USING btree (categoria_id)` |
| pk_articoli_vendibili_categorie | `CREATE UNIQUE INDEX pk_articoli_vendibili_categorie ON shop.articoli_vendibili_categorie USING btree (id)` |
| uq_articoli_vendibili_categorie_vendibile_categoria | `CREATE UNIQUE INDEX uq_articoli_vendibili_categorie_vendibile_categoria ON shop.articoli_vendibili_categorie USING btree (articolo_vendibile_id, categoria_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_articoli_vendibili_categorie_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('articolo_vendibile_id', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_articoli_vendibili_categorie_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articoli_vendibili_categorie_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articoli_vendibili_categorie_a10_categorie_require_a_30e2cf | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('shop', 'categorie', 'attivo', 'categoria_id', 'id')` |
| trg_articoli_vendibili_categorie_a10_categorie_require_a_30e2cf | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('shop', 'categorie', 'attivo', 'categoria_id', 'id')` |
| trg_articoli_vendibili_categorie_a10_guard_azienda_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION shop.trgfn_articoli_vendibili_categorie_guard_azienda()` |
| trg_articoli_vendibili_categorie_a10_guard_azienda_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION shop.trgfn_articoli_vendibili_categorie_guard_azienda()` |
| trg_articoli_vendibili_categorie_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articoli_vendibili_categorie_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articoli_vendibili_categorie_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_articoli_vendibili_categorie_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
