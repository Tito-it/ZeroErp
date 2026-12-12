{% include-markdown "it/dbzero/anagrafiche/manual/identita_digitali.md" %}
# 📚 Tabella `identita_digitali`

> 📝 **Descrizione**
>
> Le vesti: il legame fra una credenziale (django.auth_user) e un ruolo anagrafico (anagrafiche.soggetti_ruoli), col tipo di veste (ruolo_applicativo) che decide namespace API, scope dei dati e profilo. Una credenziale ha piu' vesti; la veste CLIENTE e' per azienda (emittente_soggetto_ruolo_id). Accese al piu': una OPERATORE o API_CLIENT per credenziale e una per ruolo anagrafico (uq_identita_digitali_auth_user_ruolo_attivo, uq_identita_digitali_sr_ruolo_attivo); una per credenziale, ruolo, tipo e azienda per le altre (uq_identita_digitali_credenziale_sr_ruolo_azienda_attivo). La credenziale e' accesa se almeno una sua veste e' utilizzabile oggi (anagrafiche.fn_sync_auth_user_is_active, script.fn_veste_utilizzabile). Il tipo di ruolo che ogni veste vuole lo dice anagrafiche.trgfn_identita_digitali_guard_coerenza; la natura della credenziale, persona o macchina, anagrafiche.trgfn_identita_digitali_guard_natura_credenziale; la revoca dell'amministratore, anagrafiche.trgfn_identita_digitali_guard_revoca. Row level security: le vesti CLIENTE le vede l'operatore della loro azienda e la credenziale stessa; le altre tutti. Le regole che decidono su tutte le vesti leggono da proprietario. L'applicazione legge soltanto: una veste nasce, si accende, si revoca e si cancella dai verbi.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| soggetto_ruolo_id | bigint | NO |  |
| auth_user_id | integer | NO |  |
| ruolo_applicativo | config.ruolo_applicativo | NO |  |
| attivo | boolean | NO | false |
| valido_dal | date | NO | script.fn_data_operativa() |
| valido_al | date | YES |  |
| invito_inviato_at | timestamp with time zone | YES |  |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tecnica | boolean | NO | false |
| revocata_at | timestamp with time zone | YES |  |
| revocata_da_user_id | integer | YES |  |
| emittente_soggetto_ruolo_id | bigint | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_identita_digitali_azienda_del_cliente |  |
| CHECK | chk_identita_digitali_date |  |
| CHECK | chk_identita_digitali_revoca_coerente |  |
| CHECK | chk_identita_digitali_ruolo_non_ritirato |  |
| FOREIGN KEY | fk_identita_digitali_auth_user | auth_user_id |
| FOREIGN KEY | fk_identita_digitali_emittente | emittente_soggetto_ruolo_id |
| FOREIGN KEY | fk_identita_digitali_revocata_da_auth_user | revocata_da_user_id |
| FOREIGN KEY | fk_identita_digitali_soggetti_ruoli | soggetto_ruolo_id |
| PRIMARY KEY | pk_identita_digitali | id |
| UNIQUE | uq_identita_digitali_id_credenziale | id, auth_user_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_identita_digitali_auth_user_id | `CREATE INDEX ix_identita_digitali_auth_user_id ON anagrafiche.identita_digitali USING btree (auth_user_id)` |
| pk_identita_digitali | `CREATE UNIQUE INDEX pk_identita_digitali ON anagrafiche.identita_digitali USING btree (id)` |
| uq_identita_digitali_auth_user_ruolo_attivo | `CREATE UNIQUE INDEX uq_identita_digitali_auth_user_ruolo_attivo ON anagrafiche.identita_digitali USING btree (auth_user_id, ruolo_applicativo) WHERE ((attivo = true) AND (ruolo_applicativo = ANY (ARRAY['OPERATORE'::config.ruolo_applicativo, 'API_CLIENT'::config.ruolo_applicativo])))` |
| uq_identita_digitali_credenziale_sr_ruolo_azienda_attivo | `CREATE UNIQUE INDEX uq_identita_digitali_credenziale_sr_ruolo_azienda_attivo ON anagrafiche.identita_digitali USING btree (auth_user_id, soggetto_ruolo_id, ruolo_applicativo, emittente_soggetto_ruolo_id) NULLS NOT DISTINCT WHERE attivo` |
| uq_identita_digitali_id_credenziale | `CREATE UNIQUE INDEX uq_identita_digitali_id_credenziale ON anagrafiche.identita_digitali USING btree (id, auth_user_id)` |
| uq_identita_digitali_sr_ruolo_attivo | `CREATE UNIQUE INDEX uq_identita_digitali_sr_ruolo_attivo ON anagrafiche.identita_digitali USING btree (soggetto_ruolo_id, ruolo_applicativo) WHERE ((attivo = true) AND (ruolo_applicativo = ANY (ARRAY['OPERATORE'::config.ruolo_applicativo, 'API_CLIENT'::config.ruolo_applicativo])))` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_identita_digitali_a05_guard_revoca_dal_verbo_ins_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo()` |
| trg_identita_digitali_a05_guard_revoca_dal_verbo_ins_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo()` |
| trg_identita_digitali_a05_guard_revoca_dal_verbo_ins_upd_dlt | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo()` |
| trg_identita_digitali_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_identita_digitali_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_identita_digitali_a10_date_validita_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_date_validita()` |
| trg_identita_digitali_a10_date_validita_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_date_validita()` |
| trg_identita_digitali_a10_emittenti_fiscali_require_atti_cad181 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_identita_digitali_a10_emittenti_fiscali_require_atti_cad181 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_identita_digitali_a10_guard_coerenza_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_coerenza()` |
| trg_identita_digitali_a10_guard_coerenza_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_coerenza()` |
| trg_identita_digitali_a10_guard_conto_azienda_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_conto_azienda()` |
| trg_identita_digitali_a10_guard_conto_azienda_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_conto_azienda()` |
| trg_identita_digitali_a10_guard_natura_credenziale_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_natura_credenziale()` |
| trg_identita_digitali_a10_guard_natura_credenziale_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_natura_credenziale()` |
| trg_identita_digitali_a10_guard_revoca_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca()` |
| trg_identita_digitali_a10_guard_revoca_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca()` |
| trg_identita_digitali_a10_guard_ultimo_super_admin_upd | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_guard_ultimo_super_admin()` |
| trg_identita_digitali_a10_identita_scope_bindings_block_ef3f5e | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'identita_scope_bindings', 'identita_digitale_id', 'id', 'attivo')` |
| trg_identita_digitali_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_identita_digitali_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_identita_digitali_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_identita_digitali_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_identita_digitali_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('identita_digitali_id')` |
| trg_identita_digitali_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('identita_digitali_id')` |
| trg_identita_digitali_z90_sync_auth_user_active_dlt | AFTER | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_sync_auth_user_active()` |
| trg_identita_digitali_z90_sync_auth_user_active_ins | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_sync_auth_user_active()` |
| trg_identita_digitali_z90_sync_auth_user_active_upd | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_identita_digitali_sync_auth_user_active()` |

---
{% include-markdown "signature-core.md" %}
