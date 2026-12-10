{% include-markdown "it/dbzero/magazzino/manual/eventi_assets.md" %}
# 📚 Tabella `eventi_assets`

> 📝 **Descrizione**
>
> Eventi di vita asset: installazione, rientro, swap, manutenzione, ecc.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| asset_id | bigint | NO |  |
| data_evento | timestamp with time zone | NO | now() |
| magazzino_id_from | bigint | YES |  |
| magazzino_id_to | bigint | YES |  |
| attivo | boolean | NO | true |
| meta | jsonb | YES | '{}'::jsonb |
| tx_id | uuid | YES |  |
| user_insert | text | YES |  |
| user_update | text | NO | CURRENT_USER |
| data_insert | timestamp with time zone | NO | now() |
| data_update | timestamp with time zone | YES |  |
| tipo_evento_id | bigint | NO |  |
| stato_da_id | bigint | YES |  |
| stato_a_id | bigint | YES |  |
| sorgente_tipo_id | bigint | YES |  |
| sorgente_uid | uuid | YES |  |
| sorgente_riga | bigint | YES |  |
| sorgente_id | bigint | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_mag_eventi_assets_da_a_distinti |  |
| CHECK | chk_mag_eventi_assets_sorgente_forma |  |
| FOREIGN KEY | fk_mag_eventi_assets_asset | asset_id |
| FOREIGN KEY | fk_mag_eventi_assets_magazzino_from | magazzino_id_from |
| FOREIGN KEY | fk_mag_eventi_assets_magazzino_to | magazzino_id_to |
| FOREIGN KEY | fk_mag_eventi_assets_sorgente_tipo | sorgente_tipo_id |
| FOREIGN KEY | fk_mag_eventi_assets_stato_a | stato_a_id |
| FOREIGN KEY | fk_mag_eventi_assets_stato_da | stato_da_id |
| FOREIGN KEY | fk_mag_eventi_assets_tipo_evento | tipo_evento_id |
| PRIMARY KEY | pk_mag_eventi_assets | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_mag_eventi_assets_data | `CREATE INDEX ix_mag_eventi_assets_data ON magazzino.eventi_assets USING btree (data_evento)` |
| ix_mag_eventi_assets_sorgente_id | `CREATE INDEX ix_mag_eventi_assets_sorgente_id ON magazzino.eventi_assets USING btree (sorgente_tipo_id, sorgente_id) WHERE (sorgente_id IS NOT NULL)` |
| ix_mag_eventi_assets_sorgente_riga | `CREATE INDEX ix_mag_eventi_assets_sorgente_riga ON magazzino.eventi_assets USING btree (sorgente_tipo_id, sorgente_riga) WHERE (sorgente_riga IS NOT NULL)` |
| ix_mag_eventi_assets_sorgente_uid | `CREATE INDEX ix_mag_eventi_assets_sorgente_uid ON magazzino.eventi_assets USING btree (sorgente_tipo_id, sorgente_uid) WHERE (sorgente_uid IS NOT NULL)` |
| ix_mag_eventi_assets_stato_a_id | `CREATE INDEX ix_mag_eventi_assets_stato_a_id ON magazzino.eventi_assets USING btree (stato_a_id)` |
| ix_mag_eventi_assets_stato_da_id | `CREATE INDEX ix_mag_eventi_assets_stato_da_id ON magazzino.eventi_assets USING btree (stato_da_id)` |
| ix_magazzino_eventi_assets_asset_id | `CREATE INDEX ix_magazzino_eventi_assets_asset_id ON magazzino.eventi_assets USING btree (asset_id)` |
| ix_magazzino_eventi_assets_tipo_evento_id | `CREATE INDEX ix_magazzino_eventi_assets_tipo_evento_id ON magazzino.eventi_assets USING btree (tipo_evento_id)` |
| pk_mag_eventi_assets | `CREATE UNIQUE INDEX pk_mag_eventi_assets ON magazzino.eventi_assets USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_eventi_assets_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_eventi_assets_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_eventi_assets_a10_assets_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'assets', 'attivo', 'asset_id', 'id')` |
| trg_eventi_assets_a10_assets_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'assets', 'attivo', 'asset_id', 'id')` |
| trg_eventi_assets_a10_guard_emittente_scope_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('asset', 'asset_id')` |
| trg_eventi_assets_a10_guard_emittente_scope_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('asset', 'asset_id')` |
| trg_eventi_assets_a10_guard_rif_mag_from_emittente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_riferimento_stesso_emittente('asset', 'asset_id', 'magazzino', 'magazzino_id_from')` |
| trg_eventi_assets_a10_guard_rif_mag_from_emittente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_riferimento_stesso_emittente('asset', 'asset_id', 'magazzino', 'magazzino_id_from')` |
| trg_eventi_assets_a10_guard_rif_mag_to_emittente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_riferimento_stesso_emittente('asset', 'asset_id', 'magazzino', 'magazzino_id_to')` |
| trg_eventi_assets_a10_guard_rif_mag_to_emittente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_riferimento_stesso_emittente('asset', 'asset_id', 'magazzino', 'magazzino_id_to')` |
| trg_eventi_assets_a10_guard_sorgente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_sorgente('DOCUMENTO', 'BLOCCA')` |
| trg_eventi_assets_a10_guard_sorgente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_sorgente('DOCUMENTO', 'BLOCCA')` |
| trg_eventi_assets_a10_magazzini_require_attivo_ins_upd_396f3d | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id_to', 'id')` |
| trg_eventi_assets_a10_magazzini_require_attivo_ins_upd_396f3d | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id_to', 'id')` |
| trg_eventi_assets_a10_magazzini_require_attivo_ins_upd_f97a7b | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id_from', 'id')` |
| trg_eventi_assets_a10_magazzini_require_attivo_ins_upd_f97a7b | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id_from', 'id')` |
| trg_eventi_assets_a10_magazzino_from_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id_from', 'id')` |
| trg_eventi_assets_a10_magazzino_from_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id_from', 'id')` |
| trg_eventi_assets_a10_magazzino_to_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id_to', 'id')` |
| trg_eventi_assets_a10_magazzino_to_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id_to', 'id')` |
| trg_eventi_assets_a10_sorgenti_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'sorgenti', 'attivo', 'sorgente_tipo_id', 'id')` |
| trg_eventi_assets_a10_sorgenti_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'sorgenti', 'attivo', 'sorgente_tipo_id', 'id')` |
| trg_eventi_assets_a10_stati_assets_require_attivo_ins_up_3a0df7 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'stati_assets', 'attivo', 'stato_a_id', 'id')` |
| trg_eventi_assets_a10_stati_assets_require_attivo_ins_up_3a0df7 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'stati_assets', 'attivo', 'stato_a_id', 'id')` |
| trg_eventi_assets_a10_stati_assets_require_attivo_ins_up_753494 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'stati_assets', 'attivo', 'stato_da_id', 'id')` |
| trg_eventi_assets_a10_stati_assets_require_attivo_ins_up_753494 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'stati_assets', 'attivo', 'stato_da_id', 'id')` |
| trg_eventi_assets_a10_tipi_evento_assets_require_attivo_5f1efd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'tipi_evento_assets', 'attivo', 'tipo_evento_id', 'id')` |
| trg_eventi_assets_a10_tipi_evento_assets_require_attivo_5f1efd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'tipi_evento_assets', 'attivo', 'tipo_evento_id', 'id')` |
| trg_eventi_assets_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_eventi_assets_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_eventi_assets_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_eventi_assets_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_magazzino_eventi_assets_a10_sorgente_in_uscita_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_sorgente_in_uscita()` |

---
{% include-markdown "signature-core.md" %}
