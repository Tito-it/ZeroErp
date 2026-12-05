{% include-markdown "it/dbzero/config/manual/stati_doc_reso.md" %}
# 📚 Tabella `stati_doc_reso`

> 📝 **Descrizione**
>
> Vocabolario degli stati di vendite.resi: DRAFT (iniziale), CONFERMATO (emissione: li' nasce il numero e la merce e' rientrata) e ANNULLATO (is_abortito, terminale). Dichiara fase, esito e terminale come gli altri vocabolari dei documenti di vendita; non ha le colonne della stampa, perche' il reso e' fuori dal motore di stampa. I passaggi ammessi sono la matrice config.transizioni_stati_reso.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice_interno | character varying(32) | NO |  |
| codice | character varying(32) | NO |  |
| descrizione | character varying(120) | YES |  |
| attivo | boolean | NO | true |
| ordine | smallint | NO | 0 |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| fase | character varying(20) | NO |  |
| is_abortito | boolean | NO | false |
| iniziale | boolean | NO | false |
| esito | character varying(50) | YES |  |
| terminale | boolean | NO | false |
| emissione | boolean | NO | false |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_stati_doc_reso_abortito_attivo |  |
| CHECK | chk_stati_doc_reso_emissione_attivo |  |
| CHECK | chk_stati_doc_reso_fase |  |
| CHECK | chk_stati_doc_reso_iniziale_attivo |  |
| CHECK | chk_stati_doc_reso_terminale_chiuso |  |
| FOREIGN KEY | fk_stati_doc_reso_esito | esito |
| PRIMARY KEY | pk_stati_doc_reso | id |
| UNIQUE | uq_stati_doc_reso_codice | codice |
| UNIQUE | uq_stati_doc_reso_codice_interno | codice_interno |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_stati_doc_reso_attivo | `CREATE INDEX ix_stati_doc_reso_attivo ON config.stati_doc_reso USING btree (attivo)` |
| ix_stati_doc_reso_ordine | `CREATE INDEX ix_stati_doc_reso_ordine ON config.stati_doc_reso USING btree (ordine)` |
| pk_stati_doc_reso | `CREATE UNIQUE INDEX pk_stati_doc_reso ON config.stati_doc_reso USING btree (id)` |
| uq_stati_doc_reso_abortito | `CREATE UNIQUE INDEX uq_stati_doc_reso_abortito ON config.stati_doc_reso USING btree (is_abortito) WHERE is_abortito` |
| uq_stati_doc_reso_codice | `CREATE UNIQUE INDEX uq_stati_doc_reso_codice ON config.stati_doc_reso USING btree (codice)` |
| uq_stati_doc_reso_codice_interno | `CREATE UNIQUE INDEX uq_stati_doc_reso_codice_interno ON config.stati_doc_reso USING btree (codice_interno)` |
| uq_stati_doc_reso_emissione | `CREATE UNIQUE INDEX uq_stati_doc_reso_emissione ON config.stati_doc_reso USING btree (emissione) WHERE emissione` |
| uq_stati_doc_reso_iniziale | `CREATE UNIQUE INDEX uq_stati_doc_reso_iniziale ON config.stati_doc_reso USING btree (iniziale) WHERE iniziale` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_stati_doc_reso_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_stati_doc_reso_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_stati_doc_reso_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE')` |
| trg_stati_doc_reso_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_stati_doc_reso_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_stati_doc_reso_a10_esiti_flussi_pratiche_require_att_5036e1 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'esiti_flussi_pratiche', 'attivo', 'esito', 'codice_interno')` |
| trg_stati_doc_reso_a10_esiti_flussi_pratiche_require_att_5036e1 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'esiti_flussi_pratiche', 'attivo', 'esito', 'codice_interno')` |
| trg_stati_doc_reso_a10_guard_esito_verdetto_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION config.trgfn_stati_doc_guard_esito_verdetto()` |
| trg_stati_doc_reso_a10_guard_esito_verdetto_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION config.trgfn_stati_doc_guard_esito_verdetto()` |
| trg_stati_doc_reso_a10_resi_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('vendite', 'resi', 'stato_doc_reso_id', 'id', 'attivo')` |
| trg_stati_doc_reso_a10_terminale_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_doc_terminale_senza_uscita_manuale('vendite.resi')` |
| trg_stati_doc_reso_a10_terminale_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION script.trgfn_doc_terminale_senza_uscita_manuale('vendite.resi')` |
| trg_stati_doc_reso_a10_transizioni_stati_reso_block_deac_d6dd87 | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'transizioni_stati_reso', 'stato_a_id', 'id', 'attivo')` |
| trg_stati_doc_reso_a10_transizioni_stati_reso_block_deac_f3932b | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'transizioni_stati_reso', 'stato_da_id', 'id', 'attivo')` |
| trg_stati_doc_reso_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_stati_doc_reso_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_stati_doc_reso_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_stati_doc_reso_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_stati_doc_reso_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('stati_doc_reso_id')` |
| trg_stati_doc_reso_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('stati_doc_reso_id')` |

---
{% include-markdown "signature-core.md" %}
