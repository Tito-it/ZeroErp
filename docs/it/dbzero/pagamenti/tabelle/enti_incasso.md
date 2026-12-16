{% include-markdown "it/dbzero/pagamenti/manual/enti_incasso.md" %}
# 📚 Tabella `enti_incasso`

> 📝 **Descrizione**
>
> I canali d'incasso: da dove arriva il denaro dei clienti (banca, poste, PSP, altro) e su quale conto dell'azienda atterra. Il conto dice di quale azienda e' ogni distinta del canale. L'applicazione legge soltanto: scrivono pagamenti.fn_crea_ente_incasso e pagamenti.fn_modifica_ente_incasso. Dalla prima distinta conto, centro, tipo e prestatore non cambiano piu'; un canale che non si usa piu' si ritira con obsoleto_dal.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice | text | NO |  |
| codice_interno | text | YES |  |
| descrizione | text | NO |  |
| tipo | text | NO |  |
| attivo | boolean | NO | true |
| centro_riscossione_id | bigint | NO |  |
| soggetto_ruolo_id | bigint | YES |  |
| formato_flusso | text | YES |  |
| regole_match | jsonb | NO | '{}'::jsonb |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |
| soggetto_ruolo_conto_bancario_id | bigint | NO |  |
| emittente_soggetto_ruolo_id | bigint | NO |  |
| obsoleto_dal | date | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_enti_incasso_ruolo_solo_psp |  |
| CHECK | chk_enti_incasso_tipo |  |
| FOREIGN KEY | fk_enti_incasso_centro_riscossione | centro_riscossione_id |
| FOREIGN KEY | fk_enti_incasso_conto_incasso | soggetto_ruolo_conto_bancario_id |
| FOREIGN KEY | fk_enti_incasso_emittente | emittente_soggetto_ruolo_id |
| FOREIGN KEY | fk_enti_incasso_soggetto_ruolo | soggetto_ruolo_id |
| PRIMARY KEY | pk_enti_incasso | id |
| UNIQUE | uq_enti_incasso_emittente_codice | emittente_soggetto_ruolo_id, codice |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_enti_incasso | `CREATE UNIQUE INDEX pk_enti_incasso ON pagamenti.enti_incasso USING btree (id)` |
| uq_enti_incasso_emittente_codice | `CREATE UNIQUE INDEX uq_enti_incasso_emittente_codice ON pagamenti.enti_incasso USING btree (emittente_soggetto_ruolo_id, codice)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_enti_incasso_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_enti_incasso_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_enti_incasso_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE')` |
| trg_enti_incasso_a05_guard_identita_upd | BEFORE | UPDATE | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_identita()` |
| trg_enti_incasso_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_enti_incasso_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_enti_incasso_a10_centri_riscossione_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('pagamenti', 'centri_riscossione', 'attivo', 'centro_riscossione_id', 'id')` |
| trg_enti_incasso_a10_centri_riscossione_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('pagamenti', 'centri_riscossione', 'attivo', 'centro_riscossione_id', 'id')` |
| trg_enti_incasso_a10_conto_non_ritirato_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_via_ponte('soggetto_ruolo_conto_bancario_id', 'anagrafiche', 'soggetti_ruoli_conti_bancari', 'id', 'conto_bancario_id', 'anagrafiche', 'conti_bancari', 'id', 'obsoleto_dal')` |
| trg_enti_incasso_a10_conto_non_ritirato_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_non_obsolete_via_ponte('soggetto_ruolo_conto_bancario_id', 'anagrafiche', 'soggetti_ruoli_conti_bancari', 'id', 'conto_bancario_id', 'anagrafiche', 'conti_bancari', 'id', 'obsoleto_dal')` |
| trg_enti_incasso_a10_emittente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_emittente()` |
| trg_enti_incasso_a10_emittente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_emittente()` |
| trg_enti_incasso_a10_emittenti_fiscali_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_enti_incasso_a10_emittenti_fiscali_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_enti_incasso_a10_guard_centro_interno_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_centro_interno()` |
| trg_enti_incasso_a10_guard_centro_interno_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_centro_interno()` |
| trg_enti_incasso_a10_guard_conto_incasso_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_conto_incasso()` |
| trg_enti_incasso_a10_guard_conto_incasso_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_conto_incasso()` |
| trg_enti_incasso_a10_guard_emittente_scope_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('soggetto_ruolo', 'emittente_soggetto_ruolo_id')` |
| trg_enti_incasso_a10_guard_emittente_scope_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_guard_emittente_scope('soggetto_ruolo', 'emittente_soggetto_ruolo_id')` |
| trg_enti_incasso_a10_guard_ritiro_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_ritiro()` |
| trg_enti_incasso_a10_guard_ritiro_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_ritiro()` |
| trg_enti_incasso_a10_vendite_contabili_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('pagamenti', 'vendite_contabili', 'ente_incasso_id', 'id', 'attivo')` |
| trg_enti_incasso_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_enti_incasso_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_enti_incasso_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_enti_incasso_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_enti_incasso_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_enti_incasso_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_enti_incasso_guard_psp_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_psp()` |
| trg_enti_incasso_guard_psp_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION pagamenti.trgfn_enti_incasso_guard_psp()` |
| trg_enti_incasso_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('enti_incasso_id')` |
| trg_enti_incasso_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('enti_incasso_id')` |

---
{% include-markdown "signature-core.md" %}
