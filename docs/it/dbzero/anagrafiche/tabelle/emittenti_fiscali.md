{% include-markdown "it/dbzero/anagrafiche/manual/emittenti_fiscali.md" %}
# 📚 Tabella `emittenti_fiscali`

> 📝 **Descrizione**
>
> Le aziende per cui l'installazione emette documenti. Ogni riga è il ruolo di emittente fiscale (EF) di un soggetto: soggetto_ruolo_id, uno per ruolo e immutabile, è la sua identità, e le tabelle di vendita e di pagamento nominano l'azienda col ruolo o con id. La riga porta la sigla (codice: da 2 a 10 caratteri fra maiuscole e cifre, unica e immutabile, perché entra nei codici dei documenti), il regime fiscale (regime_fiscale_rf, con chi l'ha confermato e quando), le regole del bollo, l'arrotondamento, la valuta e il branding (brand_meta). Nasce da anagrafiche.fn_crea_emittente_fiscale. Non si cancella: si spegne, e lo spegnimento è fermato dalle righe figlie attive. Per quale azienda fattura un billing account lo dice anagrafiche.emittenti_fiscali_billing_account; per quale lavora un operatore, config.user_emittenti_fiscali.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| uid | uuid | NO | uuidv7() |
| soggetto_ruolo_id | bigint | NO |  |
| codice | character varying(32) | NO |  |
| attivo | boolean | NO | true |
| regime_fiscale_rf | character varying(8) | NO | 'RF01'::character varying |
| bollo_auto | boolean | YES |  |
| bollo_soglia | numeric(12,2) | YES |  |
| rounding_policy | character varying(16) | YES |  |
| brand_meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| valuta_id | integer | YES |  |
| regime_fiscale_confermato_il | timestamp with time zone | YES |  |
| regime_fiscale_confermato_da | text | YES |  |
| obsoleto_dal | date | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_emittenti_fiscali_bollo_soglia |  |
| CHECK | chk_emittenti_fiscali_bollo_soglia_finito |  |
| CHECK | chk_emittenti_fiscali_codice_forma |  |
| CHECK | chk_emittenti_fiscali_codice_non_vuoto |  |
| CHECK | chk_emittenti_fiscali_regime_conferma_coppia |  |
| CHECK | chk_emittenti_fiscali_rounding_policy |  |
| FOREIGN KEY | fk_emittenti_fiscali_regimi_fiscali | regime_fiscale_rf |
| FOREIGN KEY | fk_emittenti_fiscali_ruolo | soggetto_ruolo_id |
| FOREIGN KEY | fk_emittenti_fiscali_valute | valuta_id |
| PRIMARY KEY | pk_emittf | id |
| UNIQUE | uq_emittenti_fiscali_codice | codice |
| UNIQUE | uq_emittenti_fiscali_ruolo | soggetto_ruolo_id |
| UNIQUE | uq_emittenti_fiscali_uid | uid |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_emittenti_fiscali_attivo | `CREATE INDEX ix_emittenti_fiscali_attivo ON anagrafiche.emittenti_fiscali USING btree (attivo)` |
| ix_emittenti_fiscali_codice_trgm | `CREATE INDEX ix_emittenti_fiscali_codice_trgm ON anagrafiche.emittenti_fiscali USING gin (codice gin_trgm_ops)` |
| pk_emittf | `CREATE UNIQUE INDEX pk_emittf ON anagrafiche.emittenti_fiscali USING btree (id)` |
| uq_emittenti_fiscali_codice | `CREATE UNIQUE INDEX uq_emittenti_fiscali_codice ON anagrafiche.emittenti_fiscali USING btree (codice)` |
| uq_emittenti_fiscali_ruolo | `CREATE UNIQUE INDEX uq_emittenti_fiscali_ruolo ON anagrafiche.emittenti_fiscali USING btree (soggetto_ruolo_id)` |
| uq_emittenti_fiscali_uid | `CREATE UNIQUE INDEX uq_emittenti_fiscali_uid ON anagrafiche.emittenti_fiscali USING btree (uid)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_emittenti_fiscali_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_emittenti_fiscali_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_emittenti_fiscali_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice', 'E_CODICE_NON_MODIFICABILE', 'soggetto_ruolo_id', 'E_EMITTENTE_SOGGETTO_IMMUTABILE')` |
| trg_emittenti_fiscali_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_emittenti_fiscali_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_emittenti_fiscali_a10_assets_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'assets', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_categorie_clienti_listini_bloc_199f4f | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'categorie_clienti_listini', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_commesse_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'commesse', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_contratti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'contratti', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_ddt_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ddt', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_default_bootstrap_ins | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_default_bootstrap()` |
| trg_emittenti_fiscali_a10_delete_block_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_delete_block_by_guc('zeroerp.maintenance_ruoli_delete')` |
| trg_emittenti_fiscali_a10_email_log_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'email_log', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_email_outbox_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'email_outbox', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_emittenti_fiscali_billing_acco_b98811 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'emittenti_fiscali_billing_account', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_emittenti_fiscali_porte_block_5a3683 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'emittenti_fiscali_porte', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_emittenti_fiscali_utilities_bl_fafe8a | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'emittenti_fiscali_utilities', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_enti_incasso_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('pagamenti', 'enti_incasso', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_fatturazione_lotti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'fatturazione_lotti', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_fatture_arrotondamenti_scope_b_ba9afa | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'fatture_arrotondamenti_scope', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_fatture_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'fatture', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_fatture_fondi_fattura_source_b_e76406 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'fatture_fondi_fattura_source', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_fornitori_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'fornitori', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_guard_codice_forma_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma()` |
| trg_emittenti_fiscali_a10_guard_codice_forma_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma()` |
| trg_emittenti_fiscali_a10_guard_regime_conferma_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_regime_conferma()` |
| trg_emittenti_fiscali_a10_guard_regime_conferma_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_regime_conferma()` |
| trg_emittenti_fiscali_a10_guard_ritiro_gestore_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore()` |
| trg_emittenti_fiscali_a10_guard_ritiro_gestore_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore()` |
| trg_emittenti_fiscali_a10_identita_digitali_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'identita_digitali', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_listini_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'listini', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_lotti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'lotti', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_magazzini_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'magazzini', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_offerte_commerciali_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'offerte_commerciali', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_ordini_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ordini', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_parameter_overrides_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'parameter_overrides', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_pratiche_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('pratiche', 'pratiche', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_preventivi_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'preventivi', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_regimi_fiscali_require_attivo_a46c76 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'regimi_fiscali', 'attivo', 'regime_fiscale_rf', 'codice_interno')` |
| trg_emittenti_fiscali_a10_regimi_fiscali_require_attivo_a46c76 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'regimi_fiscali', 'attivo', 'regime_fiscale_rf', 'codice_interno')` |
| trg_emittenti_fiscali_a10_registri_fatturazione_block_de_9c00ca | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'registri_fatturazione', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_resellers_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'resellers', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_resi_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'resi', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_sistemazioni_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('pagamenti', 'sistemazioni', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_soggetti_titoli_iva_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'soggetti_titoli_iva', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_template_asset_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('documenti', 'template_asset', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_template_documenti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('documenti', 'template_documenti', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_user_emittente_attivo_block_de_78b189 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'user_emittente_attivo', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_user_emittenti_fiscali_block_d_f876e4 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'user_emittenti_fiscali', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a10_vendite_contabili_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('pagamenti', 'vendite_contabili', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id', 'attivo')` |
| trg_emittenti_fiscali_a10_workflow_definizioni_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('pratiche', 'workflow_definizioni', 'emittente_fiscale_id', 'id', 'attivo')` |
| trg_emittenti_fiscali_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_emittenti_fiscali_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_emittenti_fiscali_a20_regime_conferma_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_regime_conferma()` |
| trg_emittenti_fiscali_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_emittenti_fiscali_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_emittenti_fiscali_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_emittenti_fiscali_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_emittenti_fiscali_guard_ruolo_emi_fis_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ruolo_emi_fis()` |
| trg_emittenti_fiscali_guard_ruolo_emi_fis_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ruolo_emi_fis()` |
| trg_emittenti_fiscali_z10_guard_soggetto_acceso_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()` |
| trg_emittenti_fiscali_z10_guard_soggetto_acceso_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()` |
| trg_emittenti_fiscali_z90_provision_registri_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION vendite.trgfn_emittenti_fiscali_provision_registri()` |
| trg_emittenti_fiscali_z90_provision_registri_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION vendite.trgfn_emittenti_fiscali_provision_registri()` |
| trg_emittenti_fiscali_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('emittenti_fiscali_id')` |
| trg_emittenti_fiscali_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('emittenti_fiscali_id')` |

---
{% include-markdown "signature-core.md" %}
