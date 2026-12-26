{% include-markdown "it/dbzero/vendite/manual/tipi_legami_fattura.md" %}
# 📚 Tabella `tipi_legami_fattura`

> 📝 **Descrizione**
>
> I tipi di legame della fattura: una riga per ogni cosa che puo' stare attaccata a una fattura (un suo pezzo, cio' che un passo della pipeline le ha fatto, un legame con altro), con la sede, il passo che la crea, chi la disfa e come. Non contiene i legami, che restano nelle loro tabelle: li descrive. Seed di catalogo, chiave codice_interno.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice_interno | character varying(50) | NO |  |
| descrizione | character varying(255) | NO |  |
| famiglia | character varying(20) | NO |  |
| tabella | text | NO |  |
| colonna | text | NO |  |
| tramite | text | YES |  |
| nasce_nel_passo | character varying(50) | YES |  |
| chi_disfa | character varying(20) | NO |  |
| come_si_disfa | text | NO |  |
| ordine | integer | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_tipi_legami_fattura_chi_disfa |  |
| CHECK | chk_tipi_legami_fattura_codice_interno_forma |  |
| CHECK | chk_tipi_legami_fattura_colonna_forma |  |
| CHECK | chk_tipi_legami_fattura_come_si_disfa_non_vuota |  |
| CHECK | chk_tipi_legami_fattura_descrizione_non_vuota |  |
| CHECK | chk_tipi_legami_fattura_famiglia |  |
| CHECK | chk_tipi_legami_fattura_tabella_forma |  |
| CHECK | chk_tipi_legami_fattura_tramite_forma |  |
| FOREIGN KEY | fk_tipi_legami_fattura_nasce_nel_passo | nasce_nel_passo |
| PRIMARY KEY | pk_tipi_legami_fattura | id |
| UNIQUE | uq_tipi_legami_fattura_codice_interno | codice_interno |
| UNIQUE | uq_tipi_legami_fattura_sede | tabella, colonna |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_tipi_legami_fattura | `CREATE UNIQUE INDEX pk_tipi_legami_fattura ON vendite.tipi_legami_fattura USING btree (id)` |
| uq_tipi_legami_fattura_codice_interno | `CREATE UNIQUE INDEX uq_tipi_legami_fattura_codice_interno ON vendite.tipi_legami_fattura USING btree (codice_interno)` |
| uq_tipi_legami_fattura_sede | `CREATE UNIQUE INDEX uq_tipi_legami_fattura_sede ON vendite.tipi_legami_fattura USING btree (tabella, colonna)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_tipi_legami_fattura_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE')` |
| trg_tipi_legami_fattura_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_tipi_legami_fattura_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_tipi_legami_fattura_a10_stati_doc_fiscale_require_at_60b0c4 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'stati_doc_fiscale', 'attivo', 'nasce_nel_passo', 'codice_interno')` |
| trg_tipi_legami_fattura_a10_stati_doc_fiscale_require_at_60b0c4 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'stati_doc_fiscale', 'attivo', 'nasce_nel_passo', 'codice_interno')` |
| trg_tipi_legami_fattura_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_tipi_legami_fattura_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_tipi_legami_fattura_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_tipi_legami_fattura_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
