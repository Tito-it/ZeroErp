{% include-markdown "it/dbzero/magazzino/manual/trasferimenti.md" %}
# 📚 Tabella `trasferimenti`

> 📝 **Descrizione**
>
> Il trasferimento interno di merce, senza trasporto: fra due magazzini dello stesso emittente, oppure dentro un magazzino che lavora per ubicazioni, da uno scaffale a un altro (magazzino.trgfn_trasferimenti_guard_stesso_magazzino). Il trasferimento con trasporto è la bolla con causale TRASFERIMENTO (vendite.ddt). La registrazione (magazzino.fn_posta_trasferimento) scrive per ogni riga l'uscita dalla partenza e l'entrata nell'arrivo. Stessa famiglia di inventari e rettifiche: DRAFT -&gt; CONFIRM -&gt; POSTED, oppure DRAFT -&gt; CANCEL; un documento confermato si riporta in bozza, e da lì si corregge o si annulla (magazzino.fn_documento_interno_transizioni). Partenza, arrivo e provenienza non cambiano dopo la nascita. Storicizzato. Perimetro: l'emittente del magazzino di partenza; l'arrivo lo garantisce magazzino.trgfn_trasferimenti_guard_stesso_emittente.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| uid | uuid | NO | uuidv7() |
| data | date | NO | script.fn_data_operativa() |
| stato_trasferimento | character varying(16) | NO | 'DRAFT'::character varying |
| magazzino_id_from | bigint | NO |  |
| magazzino_id_to | bigint | NO |  |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| sorgente_tipo_id | bigint | YES |  |
| sorgente_uid | uuid | YES |  |
| sorgente_riga | bigint | YES |  |
| sorgente_id | bigint | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_mag_trasferimenti_sorgente_forma |  |
| CHECK | chk_mag_trasferimenti_stato |  |
| FOREIGN KEY | fk_mag_trasf_sorgente_tipo | sorgente_tipo_id |
| FOREIGN KEY | fk_mag_trasferimenti_magazzino_from | magazzino_id_from |
| FOREIGN KEY | fk_mag_trasferimenti_magazzino_to | magazzino_id_to |
| PRIMARY KEY | pk_mag_trasferimenti | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_mag_trasferimenti_data | `CREATE INDEX ix_mag_trasferimenti_data ON magazzino.trasferimenti USING btree (data)` |
| ix_mag_trasferimenti_from_to | `CREATE INDEX ix_mag_trasferimenti_from_to ON magazzino.trasferimenti USING btree (magazzino_id_from, magazzino_id_to)` |
| ix_mag_trasferimenti_sorgente_id | `CREATE INDEX ix_mag_trasferimenti_sorgente_id ON magazzino.trasferimenti USING btree (sorgente_tipo_id, sorgente_id) WHERE (sorgente_id IS NOT NULL)` |
| ix_mag_trasferimenti_sorgente_riga | `CREATE INDEX ix_mag_trasferimenti_sorgente_riga ON magazzino.trasferimenti USING btree (sorgente_tipo_id, sorgente_riga) WHERE (sorgente_riga IS NOT NULL)` |
| ix_mag_trasferimenti_sorgente_uid | `CREATE INDEX ix_mag_trasferimenti_sorgente_uid ON magazzino.trasferimenti USING btree (sorgente_tipo_id, sorgente_uid) WHERE (sorgente_uid IS NOT NULL)` |
| ix_mag_trasferimenti_stato | `CREATE INDEX ix_mag_trasferimenti_stato ON magazzino.trasferimenti USING btree (stato_trasferimento)` |
| pk_mag_trasferimenti | `CREATE UNIQUE INDEX pk_mag_trasferimenti ON magazzino.trasferimenti USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_magazzino_trasferimenti_a10_sorgente_in_uscita_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_sorgente_in_uscita()` |
| trg_trasferimenti_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('magazzino_id_from', 'E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE', 'magazzino_id_to', 'E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE', 'sorgente_id', 'E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE', 'sorgente_riga', 'E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE', 'sorgente_tipo_id', 'E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE', 'sorgente_uid', 'E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE')` |
| trg_trasferimenti_a05_guard_stato_strada_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION magazzino.trgfn_documento_interno_guard_stato_strada('stato_trasferimento', 'zeroerp.magazzino_posting_trasferimento')` |
| trg_trasferimenti_a05_guard_stato_strada_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION magazzino.trgfn_documento_interno_guard_stato_strada('stato_trasferimento', 'zeroerp.magazzino_posting_trasferimento')` |
| trg_trasferimenti_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_trasferimenti_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_trasferimenti_a10_guard_emittente_scope_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('magazzino', 'magazzino_id_from')` |
| trg_trasferimenti_a10_guard_emittente_scope_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('magazzino', 'magazzino_id_from')` |
| trg_trasferimenti_a10_guard_sorgente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_sorgente('DOCUMENTO', 'BLOCCA')` |
| trg_trasferimenti_a10_guard_sorgente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_sorgente('DOCUMENTO', 'BLOCCA')` |
| trg_trasferimenti_a10_guard_stesso_emittente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION magazzino.trgfn_trasferimenti_guard_stesso_emittente()` |
| trg_trasferimenti_a10_guard_stesso_emittente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION magazzino.trgfn_trasferimenti_guard_stesso_emittente()` |
| trg_trasferimenti_a10_guard_stesso_magazzino_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION magazzino.trgfn_trasferimenti_guard_stesso_magazzino()` |
| trg_trasferimenti_a10_guard_stesso_magazzino_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION magazzino.trgfn_trasferimenti_guard_stesso_magazzino()` |
| trg_trasferimenti_a10_guard_transizione_upd | BEFORE | UPDATE | `EXECUTE FUNCTION magazzino.trgfn_documento_interno_guard_transizione('stato_trasferimento')` |
| trg_trasferimenti_a10_magazzini_require_attivo_ins_upd_2a21c3 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id_from', 'id')` |
| trg_trasferimenti_a10_magazzini_require_attivo_ins_upd_2a21c3 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id_from', 'id')` |
| trg_trasferimenti_a10_magazzini_require_attivo_ins_upd_cb7f68 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id_to', 'id')` |
| trg_trasferimenti_a10_magazzini_require_attivo_ins_upd_cb7f68 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('magazzino', 'magazzini', 'attivo', 'magazzino_id_to', 'id')` |
| trg_trasferimenti_a10_magazzino_from_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id_from', 'id')` |
| trg_trasferimenti_a10_magazzino_from_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id_from', 'id')` |
| trg_trasferimenti_a10_magazzino_to_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id_to', 'id')` |
| trg_trasferimenti_a10_magazzino_to_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('magazzino', 'magazzini', 'obsoleto_dal', 'magazzino_id_to', 'id')` |
| trg_trasferimenti_a10_sorgenti_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'sorgenti', 'attivo', 'sorgente_tipo_id', 'id')` |
| trg_trasferimenti_a10_sorgenti_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'sorgenti', 'attivo', 'sorgente_tipo_id', 'id')` |
| trg_trasferimenti_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_trasferimenti_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_trasferimenti_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_trasferimenti_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_trasferimenti_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('trasferimenti_id')` |
| trg_trasferimenti_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('trasferimenti_id')` |

---
{% include-markdown "signature-core.md" %}
