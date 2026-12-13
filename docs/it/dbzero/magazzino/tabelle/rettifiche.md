{% include-markdown "it/dbzero/magazzino/manual/rettifiche.md" %}
# 📚 Tabella `rettifiche`

> 📝 **Descrizione**
>
> La rettifica: una correzione a mano della giacenza di un magazzino, riga per riga col segno (merce ritrovata o persa). La registrazione (magazzino.fn_posta_rettifica) scrive un movimento RETT_POS o RETT_NEG per riga. Stessa famiglia di inventari e trasferimenti: DRAFT -&gt; CONFIRM -&gt; POSTED, oppure DRAFT -&gt; CANCEL; un documento confermato si riporta in bozza, e da lì si corregge o si annulla (magazzino.fn_documento_interno_transizioni). Magazzino e provenienza non cambiano dopo la nascita. Storicizzata. Perimetro: l'emittente del magazzino.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| uid | uuid | NO | uuidv7() |
| data | date | NO | script.fn_data_operativa() |
| stato_mag_rettifiche | character varying(16) | NO | 'DRAFT'::character varying |
| magazzino_id | bigint | NO |  |
| sorgente_tipo_id | bigint | YES |  |
| sorgente_uid | uuid | YES |  |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| sorgente_riga | bigint | YES |  |
| sorgente_id | bigint | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_mag_rettifiche_sorgente_forma |  |
| CHECK | chk_mag_rettifiche_stato |  |
| FOREIGN KEY | fk_mag_rettifiche_magazzino | magazzino_id |
| FOREIGN KEY | fk_mag_rettifiche_sorgente_tipo | sorgente_tipo_id |
| PRIMARY KEY | pk_mag_rettifiche | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_mag_rettifiche_data | `CREATE INDEX ix_mag_rettifiche_data ON magazzino.rettifiche USING btree (data)` |
| ix_mag_rettifiche_sorgente_id | `CREATE INDEX ix_mag_rettifiche_sorgente_id ON magazzino.rettifiche USING btree (sorgente_tipo_id, sorgente_id) WHERE (sorgente_id IS NOT NULL)` |
| ix_mag_rettifiche_sorgente_riga | `CREATE INDEX ix_mag_rettifiche_sorgente_riga ON magazzino.rettifiche USING btree (sorgente_tipo_id, sorgente_riga) WHERE (sorgente_riga IS NOT NULL)` |
| ix_mag_rettifiche_sorgente_uid | `CREATE INDEX ix_mag_rettifiche_sorgente_uid ON magazzino.rettifiche USING btree (sorgente_tipo_id, sorgente_uid) WHERE (sorgente_uid IS NOT NULL)` |
| ix_mag_rettifiche_stato | `CREATE INDEX ix_mag_rettifiche_stato ON magazzino.rettifiche USING btree (stato_mag_rettifiche)` |
| pk_mag_rettifiche | `CREATE UNIQUE INDEX pk_mag_rettifiche ON magazzino.rettifiche USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_magazzino_rettifiche_a10_sorgente_in_uscita_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_sorgente_in_uscita()` |
| trg_rettifiche_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('magazzino_id', 'E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE', 'sorgente_id', 'E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE', 'sorgente_riga', 'E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE', 'sorgente_tipo_id', 'E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE', 'sorgente_uid', 'E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE')` |
| trg_rettifiche_a05_guard_stato_strada_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION magazzino.trgfn_documento_interno_guard_stato_strada('stato_mag_rettifiche', 'zeroerp.magazzino_posting_rettifica')` |
| trg_rettifiche_a05_guard_stato_strada_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION magazzino.trgfn_documento_interno_guard_stato_strada('stato_mag_rettifiche', 'zeroerp.magazzino_posting_rettifica')` |
| trg_rettifiche_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_rettifiche_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_rettifiche_a10_guard_emittente_scope_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('magazzino', 'magazzino_id')` |
| trg_rettifiche_a10_guard_emittente_scope_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('magazzino', 'magazzino_id')` |
| trg_rettifiche_a10_guard_sorgente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_sorgente('DOCUMENTO', 'BLOCCA')` |
| trg_rettifiche_a10_guard_sorgente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_sorgente('DOCUMENTO', 'BLOCCA')` |
| trg_rettifiche_a10_guard_transizione_upd | BEFORE | UPDATE | `EXECUTE FUNCTION magazzino.trgfn_documento_interno_guard_transizione('stato_mag_rettifiche')` |
| trg_rettifiche_a10_magazzini_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id', 'id')` |
| trg_rettifiche_a10_magazzini_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id', 'id')` |
| trg_rettifiche_a10_magazzino_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id', 'id')` |
| trg_rettifiche_a10_magazzino_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id', 'id')` |
| trg_rettifiche_a10_sorgenti_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'sorgenti', 'attivo', 'sorgente_tipo_id', 'id')` |
| trg_rettifiche_a10_sorgenti_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'sorgenti', 'attivo', 'sorgente_tipo_id', 'id')` |
| trg_rettifiche_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_rettifiche_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_rettifiche_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_rettifiche_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_rettifiche_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('rettifiche_id')` |
| trg_rettifiche_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('rettifiche_id')` |

---
{% include-markdown "signature-core.md" %}
