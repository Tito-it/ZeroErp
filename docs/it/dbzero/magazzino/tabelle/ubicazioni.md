{% include-markdown "it/dbzero/magazzino/manual/ubicazioni.md" %}
# 📚 Tabella `ubicazioni`

> 📝 **Descrizione**
>
> Le posizioni dentro un magazzino (aree, scaffali, bin), per i magazzini che lavorano per ubicazioni (magazzini.usa_ubicazioni). Il codice è unico nel magazzino (uq_mag_ubicazioni_mag_codice) e si salva in maiuscolo; il magazzino non cambia dopo la nascita (E_MAG_UBICAZIONE_MAGAZZINO_IMMUTABILE). La gerarchia (parent_id) resta dentro il magazzino e non ha cicli (magazzino.trgfn_ubicazioni_guard_parent). Un'ubicazione nominata dal registro o da un documento non si spegne: si ritira con obsoleto_dal, solo vuota. Perimetro: l'emittente del magazzino.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| magazzino_id | bigint | NO |  |
| codice | character varying(64) | NO |  |
| descrizione | character varying(120) | YES |  |
| tipo_id | bigint | NO |  |
| parent_id | bigint | YES |  |
| area | character varying(32) | YES |  |
| corsia | character varying(32) | YES |  |
| scaffale | character varying(32) | YES |  |
| piano | character varying(32) | YES |  |
| posizione | character varying(32) | YES |  |
| attivo | boolean | NO | true |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| obsoleto_dal | date | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_mag_tipi_ubicazione_magazzino | tipo_id |
| FOREIGN KEY | fk_mag_ubicazioni_magazzino | magazzino_id |
| FOREIGN KEY | fk_mag_ubicazioni_parent | parent_id |
| PRIMARY KEY | pk_mag_ubicazioni | id |
| UNIQUE | uq_mag_ubicazioni_mag_codice | magazzino_id, codice |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_magazzino_ubicazioni_parent_id | `CREATE INDEX ix_magazzino_ubicazioni_parent_id ON magazzino.ubicazioni USING btree (parent_id)` |
| ix_magazzino_ubicazioni_tipo_id | `CREATE INDEX ix_magazzino_ubicazioni_tipo_id ON magazzino.ubicazioni USING btree (tipo_id)` |
| pk_mag_ubicazioni | `CREATE UNIQUE INDEX pk_mag_ubicazioni ON magazzino.ubicazioni USING btree (id)` |
| uq_mag_ubicazioni_mag_codice | `CREATE UNIQUE INDEX uq_mag_ubicazioni_mag_codice ON magazzino.ubicazioni USING btree (magazzino_id, codice)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_ubicazioni_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_ubicazioni_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_ubicazioni_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('magazzino_id', 'E_MAG_UBICAZIONE_MAGAZZINO_IMMUTABILE')` |
| trg_ubicazioni_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_ubicazioni_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_ubicazioni_a10_ddt_righe_prelievi_block_deact_upd_593fdf | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ddt_righe_prelievi', 'ubicazione_arrivo_id', 'id', 'attivo')` |
| trg_ubicazioni_a10_ddt_righe_prelievi_block_deact_upd_fb1afc | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ddt_righe_prelievi', 'ubicazione_id', 'id', 'attivo')` |
| trg_ubicazioni_a10_guard_emittente_scope_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('magazzino', 'magazzino_id')` |
| trg_ubicazioni_a10_guard_emittente_scope_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('magazzino', 'magazzino_id')` |
| trg_ubicazioni_a10_guard_ritiro_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION magazzino.trgfn_ubicazioni_guard_ritiro()` |
| trg_ubicazioni_a10_guard_ritiro_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION magazzino.trgfn_ubicazioni_guard_ritiro()` |
| trg_ubicazioni_a10_inventari_righe_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'inventari_righe', 'ubicazione_id', 'id', 'attivo')` |
| trg_ubicazioni_a10_magazzini_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id', 'id')` |
| trg_ubicazioni_a10_magazzini_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id', 'id')` |
| trg_ubicazioni_a10_magazzino_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id', 'id')` |
| trg_ubicazioni_a10_magazzino_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id', 'id')` |
| trg_ubicazioni_a10_movimenti_attesi_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'movimenti_attesi', 'ubicazione_id', 'id', 'attivo')` |
| trg_ubicazioni_a10_movimenti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'movimenti', 'ubicazione_id', 'id', 'attivo')` |
| trg_ubicazioni_a10_parent_guard_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION magazzino.trgfn_ubicazioni_guard_parent()` |
| trg_ubicazioni_a10_parent_guard_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION magazzino.trgfn_ubicazioni_guard_parent()` |
| trg_ubicazioni_a10_parent_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'ubicazioni', 'obsoleto_dal', 'parent_id', 'id')` |
| trg_ubicazioni_a10_parent_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'ubicazioni', 'obsoleto_dal', 'parent_id', 'id')` |
| trg_ubicazioni_a10_resi_righe_rientri_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'resi_righe_rientri', 'ubicazione_id', 'id', 'attivo')` |
| trg_ubicazioni_a10_rettifiche_righe_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'rettifiche_righe', 'ubicazione_id', 'id', 'attivo')` |
| trg_ubicazioni_a10_tipi_ubicazione_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'tipi_ubicazione', 'attivo', 'tipo_id', 'id')` |
| trg_ubicazioni_a10_tipi_ubicazione_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'tipi_ubicazione', 'attivo', 'tipo_id', 'id')` |
| trg_ubicazioni_a10_trasferimenti_righe_block_deact_upd_5b3ac3 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'trasferimenti_righe', 'ubicazione_id_da', 'id', 'attivo')` |
| trg_ubicazioni_a10_trasferimenti_righe_block_deact_upd_b564be | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'trasferimenti_righe', 'ubicazione_id_a', 'id', 'attivo')` |
| trg_ubicazioni_a10_ubicazioni_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'ubicazioni', 'parent_id', 'id', 'attivo')` |
| trg_ubicazioni_a10_ubicazioni_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'ubicazioni', 'attivo', 'parent_id', 'id')` |
| trg_ubicazioni_a10_ubicazioni_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'ubicazioni', 'attivo', 'parent_id', 'id')` |
| trg_ubicazioni_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_ubicazioni_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_ubicazioni_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_ubicazioni_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |

---
{% include-markdown "signature-core.md" %}
