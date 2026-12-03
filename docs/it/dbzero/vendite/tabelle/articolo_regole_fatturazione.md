{% include-markdown "it/dbzero/vendite/manual/articolo_regole_fatturazione.md" %}
# 📚 Tabella `articolo_regole_fatturazione`

> 📝 **Descrizione**
>
> Policy di visibilità/calcolo/arrotondamenti per articolo

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| articolo_id | uuid | NO |  |
| calcolo_qta_padre | character varying(28) | NO | 'fissa'::character varying |
| arrotondamento_importi_dec | smallint | NO | 2 |
| arrotondamento_quantita_dec | smallint | NO | 3 |
| metodo_arrotondamento_importi | character varying(12) | NO | 'HALF_UP'::character varying |
| metodo_arrotondamento_quantita | character varying(12) | NO | 'HALF_UP'::character varying |
| meta | jsonb | YES | '{}'::jsonb |
| user_insert | text | NO | CURRENT_USER |
| user_update | text | NO | CURRENT_USER |
| data_insert | timestamp with time zone | NO | now() |
| data_update | timestamp with time zone | NO | now() |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_regole_calcolo_qta_padre |  |
| CHECK | chk_regole_decimali_importi |  |
| CHECK | chk_regole_decimali_quantita |  |
| CHECK | chk_regole_metodo_arrotondamento_importi |  |
| CHECK | chk_regole_metodo_arrotondamento_quantita |  |
| FOREIGN KEY | fk_articolo_regole_fatturazione_articoli | articolo_id |
| PRIMARY KEY | pk_articolo_regole_fatturazione | id |
| UNIQUE | uq_articolo_regole_fatturazione_articolo | articolo_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_articolo_regole_fatturazione | `CREATE UNIQUE INDEX pk_articolo_regole_fatturazione ON vendite.articolo_regole_fatturazione USING btree (id)` |
| uq_articolo_regole_fatturazione_articolo | `CREATE UNIQUE INDEX uq_articolo_regole_fatturazione_articolo ON vendite.articolo_regole_fatturazione USING btree (articolo_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_articolo_regole_fatturazione_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articolo_regole_fatturazione_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_articolo_regole_fatturazione_a10_articoli_require_at_3eb707 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('catalogo', 'articoli', 'attivo', 'articolo_id', 'id')` |
| trg_articolo_regole_fatturazione_a10_articoli_require_at_3eb707 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('catalogo', 'articoli', 'attivo', 'articolo_id', 'id')` |
| trg_articolo_regole_fatturazione_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articolo_regole_fatturazione_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_articolo_regole_fatturazione_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_articolo_regole_fatturazione_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_articolo_regole_fatturazione_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('articolo_regole_fatturazione_id')` |
| trg_articolo_regole_fatturazione_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('articolo_regole_fatturazione_id')` |

---
{% include-markdown "signature-core.md" %}
