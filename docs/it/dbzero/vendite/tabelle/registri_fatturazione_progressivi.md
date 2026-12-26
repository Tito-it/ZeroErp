{% include-markdown "it/dbzero/vendite/manual/registri_fatturazione_progressivi.md" %}
# 📚 Tabella `registri_fatturazione_progressivi`

> 📝 **Descrizione**
>
> I contatori dei registri di numerazione: una riga per registro, anno del secchio e serie, con l'ultimo numero consegnato (last_numero) e la data dell'ultimo documento numerato (ultima_data). L'anno del secchio vale 0 per un registro che non azzera mai. Li scrive il motore, vendite.fn_get_next_progressivo. Un contatore va solo avanti: last_numero e ultima_data non scendono, un secchio scritto a mano parte almeno dal seme, la riga non si cancella e la sua chiave non cambia.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| registro_id | bigint | NO |  |
| anno | smallint | NO |  |
| serie | character varying(8) | NO | ''::character varying |
| last_numero | bigint | NO | 0 |
| attivo | boolean | YES |  |
| ultima_data | date | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_registri_progressivi_registro | registro_id |
| PRIMARY KEY | pk_registri_progressivi | id |
| UNIQUE | uq_regprog_key | registro_id, anno, serie |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_registri_progressivi | `CREATE UNIQUE INDEX pk_registri_progressivi ON vendite.registri_fatturazione_progressivi USING btree (id)` |
| uq_regprog_key | `CREATE UNIQUE INDEX uq_regprog_key ON vendite.registri_fatturazione_progressivi USING btree (registro_id, anno, serie)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_registri_fatturazione_progressivi_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('anno', 'E_CONTATORE_CHIAVE_IMMUTABILE', 'registro_id', 'E_CONTATORE_CHIAVE_IMMUTABILE', 'serie', 'E_CONTATORE_CHIAVE_IMMUTABILE')` |
| trg_registri_fatturazione_progressivi_a09_padri_esistent_1a208e | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_registri_fatturazione_progressivi_a09_padri_esistent_1a208e | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_registri_fatturazione_progressivi_a10_delete_block_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_delete_block_by_guc('zeroerp.maintenance_progressivi')` |
| trg_registri_fatturazione_progressivi_a10_non_arretra_iu | BEFORE | INSERT | `EXECUTE FUNCTION vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra()` |
| trg_registri_fatturazione_progressivi_a10_non_arretra_iu | BEFORE | UPDATE | `EXECUTE FUNCTION vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra()` |
| trg_registri_fatturazione_progressivi_a10_registri_fattu_285752 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'registri_fatturazione', 'attivo', 'registro_id', 'id')` |
| trg_registri_fatturazione_progressivi_a10_registri_fattu_285752 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'registri_fatturazione', 'attivo', 'registro_id', 'id')` |

---
{% include-markdown "signature-core.md" %}
