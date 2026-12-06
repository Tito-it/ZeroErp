{% include-markdown "it/dbzero/config/manual/stati_doc_ddt.md" %}
# 📚 Tabella `stati_doc_ddt`

> 📝 **Descrizione**
>
> Dominio stati del documento ddt (codici stabili; descrizioni multilingua).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice_interno | character varying(32) | NO |  |
| codice | character varying(32) | NO |  |
| descrizione | character varying(120) | YES |  |
| attivo | boolean | NO | true |
| ordine | smallint | YES |  |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| pdf_mode | character varying | NO |  |
| pdf_allow_allegati | boolean | NO |  |
| fase | character varying(20) | NO |  |
| is_abortito | boolean | NO | false |
| iniziale | boolean | NO | false |
| emissione | boolean | NO | false |
| esito | character varying(50) | YES |  |
| terminale | boolean | NO | false |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_stati_doc_ddt_abortito_attivo |  |
| CHECK | chk_stati_doc_ddt_emissione_attivo |  |
| CHECK | chk_stati_doc_ddt_fase |  |
| CHECK | chk_stati_doc_ddt_iniziale_attivo |  |
| CHECK | chk_stati_doc_ddt_pdf_mode |  |
| CHECK | chk_stati_doc_ddt_terminale_chiuso |  |
| FOREIGN KEY | fk_stati_doc_ddt_esito | esito |
| PRIMARY KEY | pk_stati_doc_ddt | id |
| UNIQUE | uq_stati_doc_ddt_codice | codice |
| UNIQUE | uq_stati_doc_ddt_codice_interno | codice_interno |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_stati_doc_ddt_attivo | `CREATE INDEX ix_stati_doc_ddt_attivo ON config.stati_doc_ddt USING btree (attivo)` |
| pk_stati_doc_ddt | `CREATE UNIQUE INDEX pk_stati_doc_ddt ON config.stati_doc_ddt USING btree (id)` |
| uq_stati_doc_ddt_abortito | `CREATE UNIQUE INDEX uq_stati_doc_ddt_abortito ON config.stati_doc_ddt USING btree (is_abortito) WHERE is_abortito` |
| uq_stati_doc_ddt_codice | `CREATE UNIQUE INDEX uq_stati_doc_ddt_codice ON config.stati_doc_ddt USING btree (codice)` |
| uq_stati_doc_ddt_codice_interno | `CREATE UNIQUE INDEX uq_stati_doc_ddt_codice_interno ON config.stati_doc_ddt USING btree (codice_interno)` |
| uq_stati_doc_ddt_emissione | `CREATE UNIQUE INDEX uq_stati_doc_ddt_emissione ON config.stati_doc_ddt USING btree (emissione) WHERE emissione` |
| uq_stati_doc_ddt_iniziale | `CREATE UNIQUE INDEX uq_stati_doc_ddt_iniziale ON config.stati_doc_ddt USING btree (iniziale) WHERE iniziale` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_stati_doc_ddt_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_stati_doc_ddt_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_stati_doc_ddt_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE')` |
| trg_stati_doc_ddt_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_stati_doc_ddt_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_stati_doc_ddt_a10_ddt_block_deact_upd_560bc3 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('acquisti', 'ddt', 'stato_doc_ddt_id', 'id', 'attivo')` |
| trg_stati_doc_ddt_a10_ddt_block_deact_upd_7a56cc | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'ddt', 'stato_doc_ddt_id', 'id', 'attivo')` |
| trg_stati_doc_ddt_a10_esiti_flussi_pratiche_require_atti_ab6694 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'esiti_flussi_pratiche', 'attivo', 'esito', 'codice_interno')` |
| trg_stati_doc_ddt_a10_esiti_flussi_pratiche_require_atti_ab6694 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'esiti_flussi_pratiche', 'attivo', 'esito', 'codice_interno')` |
| trg_stati_doc_ddt_a10_guard_esito_verdetto_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION config.trgfn_stati_doc_guard_esito_verdetto()` |
| trg_stati_doc_ddt_a10_guard_esito_verdetto_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION config.trgfn_stati_doc_guard_esito_verdetto()` |
| trg_stati_doc_ddt_a10_terminale_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_doc_terminale_senza_uscita_manuale('vendite.ddt')` |
| trg_stati_doc_ddt_a10_terminale_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION script.trgfn_doc_terminale_senza_uscita_manuale('vendite.ddt')` |
| trg_stati_doc_ddt_a10_transizioni_stati_ddt_block_deact_664aa3 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'transizioni_stati_ddt', 'stato_a_id', 'id', 'attivo')` |
| trg_stati_doc_ddt_a10_transizioni_stati_ddt_block_deact_f6a6ee | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'transizioni_stati_ddt', 'stato_da_id', 'id', 'attivo')` |
| trg_stati_doc_ddt_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_stati_doc_ddt_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_stati_doc_ddt_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_stati_doc_ddt_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_stati_doc_ddt_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('stati_doc_ddt_id')` |
| trg_stati_doc_ddt_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('stati_doc_ddt_id')` |

---
{% include-markdown "signature-core.md" %}
