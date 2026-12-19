{% include-markdown "it/dbzero/anagrafiche/manual/emittenti_fiscali_billing_account.md" %}
# 📚 Tabella `emittenti_fiscali_billing_account`

> 📝 **Descrizione**
>
> L'azienda (emittente fiscale) che fattura un billing account: una riga per billing account (uq_emittenti_fiscali_ba), piu' la riga predefinita, senza billing account e una sola (uq_emittenti_fiscali_ba_default), che risponde per chi un billing account non ce l'ha. La riga di un billing account nasce con lui (anagrafiche.trgfn_billing_account_link_ef), non si cancella e non passa a un altro billing account; l'azienda si cambia finche' il billing account non ha documenti (anagrafiche.trgfn_efba_guard_storia_emittente). La utility della riga e' quella del billing account, e l'azienda la gestisce (fk_emittenti_fiscali_ba_utility_gestita). L'albero di un billing account e la sua istanza restano di un'azienda sola.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| billing_account_id | bigint | YES |  |
| emittente_soggetto_ruolo_id | bigint | NO |  |
| is_default | boolean | NO | false |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| utility_id | integer | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_emittenti_fiscali_ba_default |  |
| CHECK | chk_emittenti_fiscali_ba_utility |  |
| FOREIGN KEY | fk_emittenti_fiscali_ba_billing_account_utility | billing_account_id, utility_id |
| FOREIGN KEY | fk_emittenti_fiscali_ba_utility_gestita | emittente_soggetto_ruolo_id, utility_id |
| FOREIGN KEY | fk_emittenti_fiscali_billing_account_ba | billing_account_id |
| FOREIGN KEY | fk_emittenti_fiscali_billing_account_emittente | emittente_soggetto_ruolo_id |
| PRIMARY KEY | pk_emittenti_fiscali_billing_account | id |
| UNIQUE | uq_emittenti_fiscali_ba | billing_account_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_emittenti_fiscali_billing_account | `CREATE UNIQUE INDEX pk_emittenti_fiscali_billing_account ON anagrafiche.emittenti_fiscali_billing_account USING btree (id)` |
| uq_emittenti_fiscali_ba | `CREATE UNIQUE INDEX uq_emittenti_fiscali_ba ON anagrafiche.emittenti_fiscali_billing_account USING btree (billing_account_id)` |
| uq_emittenti_fiscali_ba_default | `CREATE UNIQUE INDEX uq_emittenti_fiscali_ba_default ON anagrafiche.emittenti_fiscali_billing_account USING btree (is_default) WHERE (is_default = true)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_emittenti_fiscali_billing_account_a03_block_delete_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_BA_COLLEGAMENTO_NON_SI_TOGLIE')` |
| trg_emittenti_fiscali_billing_account_a03_block_sposta_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_BA_COLLEGAMENTO_NON_SI_SPOSTA')` |
| trg_emittenti_fiscali_billing_account_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('utility_id', 'E_BA_COLLEGAMENTO_UTILITY_IMMUTABILE')` |
| trg_emittenti_fiscali_billing_account_a09_padri_esistent_61870e | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_emittenti_fiscali_billing_account_a09_padri_esistent_61870e | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_emittenti_fiscali_billing_account_a10_default_guard_iud | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_default_guard()` |
| trg_emittenti_fiscali_billing_account_a10_default_guard_iud | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_default_guard()` |
| trg_emittenti_fiscali_billing_account_a10_default_guard_iud | AFTER | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_default_guard()` |
| trg_emittenti_fiscali_billing_account_a10_emittenti_fisc_5f60fb | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_emittenti_fiscali_billing_account_a10_emittenti_fisc_5f60fb | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_emittenti_fiscali_billing_account_a10_guard_gestore_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore()` |
| trg_emittenti_fiscali_billing_account_a10_guard_gestore_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore()` |
| trg_emittenti_fiscali_billing_account_a10_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('anagrafiche', 'emittenti_fiscali', 'obsoleto_dal', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_emittenti_fiscali_billing_account_a10_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_parent('anagrafiche', 'emittenti_fiscali', 'obsoleto_dal', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_emittenti_fiscali_billing_account_a10_storia_emittente_iud | BEFORE | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_storia_emittente()` |
| trg_emittenti_fiscali_billing_account_a10_storia_emittente_iud | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_storia_emittente()` |
| trg_emittenti_fiscali_billing_account_a10_storia_emittente_iud | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_storia_emittente()` |
| trg_emittenti_fiscali_billing_account_a10_vesti_accese_upd | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_vesti_accese_conto()` |
| trg_emittenti_fiscali_billing_account_a20_set_utility_ins | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_ba_set_utility()` |
| trg_emittenti_fiscali_billing_account_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_emittenti_fiscali_billing_account_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_emittenti_fiscali_billing_account_z60_catena_istanze_iu | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_efba_ricalcola_catena_istanze()` |
| trg_emittenti_fiscali_billing_account_z60_catena_istanze_iu | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_ricalcola_catena_istanze()` |
| trg_emittenti_fiscali_billing_account_z90_clienti_chiave_iud | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_clienti_chiave()` |
| trg_emittenti_fiscali_billing_account_z90_clienti_chiave_iud | AFTER | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_clienti_chiave()` |
| trg_emittenti_fiscali_billing_account_z90_clienti_chiave_iud | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_clienti_chiave()` |
| trg_emittenti_fiscali_billing_account_z95_albero_emittente_iud | AFTER | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_albero_emittente()` |
| trg_emittenti_fiscali_billing_account_z95_albero_emittente_iud | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_albero_emittente()` |
| trg_emittenti_fiscali_billing_account_z95_albero_emittente_iud | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_albero_emittente()` |
| trg_emittenti_fiscali_billing_account_z95_istanza_ef_iud | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_istanza_emittente()` |
| trg_emittenti_fiscali_billing_account_z95_istanza_ef_iud | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_istanza_emittente()` |
| trg_emittenti_fiscali_billing_account_z95_istanza_ef_iud | AFTER | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_efba_guard_istanza_emittente()` |
| trg_emittenti_fiscali_billing_account_z96_reseller_azienda_iu | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_guard_ba_reseller_azienda('billing_account_id')` |
| trg_emittenti_fiscali_billing_account_z96_reseller_azienda_iu | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_guard_ba_reseller_azienda('billing_account_id')` |

---
{% include-markdown "signature-core.md" %}
