{% include-markdown "it/dbzero/magazzino/manual/note_evento_asset.md" %}
# 📚 Tabella `note_evento_asset`

> 📝 **Descrizione**
>
> Partizione di magazzino.note per magazzino.eventi_assets (target_tipo EVENTO_ASSET): target_id è la riga di magazzino.eventi_assets, con la FK verso di lei. Cancellata la cosa annotata, la nota va con lei.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| target_tipo | character varying(50) | NO |  |
| target_id | bigint | NO |  |
| target_riga_id | bigint | YES |  |
| anchor_tipo | character varying(12) | NO |  |
| posizione | character varying(12) | NO |  |
| seq | integer | NO | 10 |
| testo | text | YES |  |
| testo_md | text | YES |  |
| id_stile | bigint | NO |  |
| id_lingua | bigint | YES |  |
| in_stampa | boolean | NO | true |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_note_anchor_tipo |  |
| CHECK | chk_note_evento_asset_anchor |  |
| CHECK | chk_note_posizione |  |
| CHECK | chk_note_seq_pos |  |
| FOREIGN KEY | fk_mag_note_id_lingua | id_lingua |
| FOREIGN KEY | fk_mag_note_id_stile | id_stile |
| FOREIGN KEY | fk_mag_note_target_tipo | target_tipo |
| FOREIGN KEY | fk_note_evento_asset_testata | target_id |
| PRIMARY KEY | note_evento_asset_pkey | target_tipo, id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_note_evento_asset_render | `CREATE INDEX ix_note_evento_asset_render ON magazzino.note_evento_asset USING btree (target_id, anchor_tipo, posizione, seq) WITH (fillfactor='100', deduplicate_items='true')` |
| note_evento_asset_pkey | `CREATE UNIQUE INDEX note_evento_asset_pkey ON magazzino.note_evento_asset USING btree (target_tipo, id)` |
| note_evento_asset_target_tipo_target_id_anchor_tipo_posizio_idx | `CREATE INDEX note_evento_asset_target_tipo_target_id_anchor_tipo_posizio_idx ON magazzino.note_evento_asset USING btree (target_tipo, target_id, anchor_tipo, posizione, seq) WITH (fillfactor='100', deduplicate_items='true')` |
| note_evento_asset_target_tipo_target_id_target_riga_id_anch_idx | `CREATE INDEX note_evento_asset_target_tipo_target_id_target_riga_id_anch_idx ON magazzino.note_evento_asset USING btree (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq) WHERE (target_riga_id IS NOT NULL)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_note_evento_asset_a10_eventi_assets_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'eventi_assets', 'attivo', 'target_id', 'id')` |
| trg_note_evento_asset_a10_eventi_assets_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'eventi_assets', 'attivo', 'target_id', 'id')` |
| trg_note_evento_asset_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_note_evento_asset_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |

---
{% include-markdown "signature-core.md" %}
