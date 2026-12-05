{% include-markdown "it/dbzero/config/manual/tipi_garanzia.md" %}
# 📚 Tabella `tipi_garanzia`

> 📝 **Descrizione**
>
> I tipi di garanzia che un cliente presta (deposito cauzionale, fidejussione, ...). Li punta anagrafiche.clienti.garanzia_tipo per codice_interno. Un tipo nuovo e' una riga, dal pannello di configurazione; un tipo che non si usa piu' si ritira con obsoleto_dal e resta sui clienti che lo hanno. Il tipo proposto alla nascita del cliente e' il parametro GARANZIA_TIPO_PROPOSTO, non una colonna di questa tabella.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice_interno | character varying(40) | NO |  |
| codice | character varying(40) | NO |  |
| descrizione | character varying(160) | NO |  |
| ordine | smallint | NO | 0 |
| attivo | boolean | NO | true |
| obsoleto_dal | date | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_tipi_garanzia_codice_interno_non_vuoto |  |
| CHECK | chk_tipi_garanzia_codice_non_vuoto |  |
| CHECK | chk_tipi_garanzia_descrizione_non_vuota |  |
| PRIMARY KEY | pk_tipi_garanzia | id |
| UNIQUE | uq_tipi_garanzia_codice | codice |
| UNIQUE | uq_tipi_garanzia_codice_interno | codice_interno |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_tipi_garanzia | `CREATE UNIQUE INDEX pk_tipi_garanzia ON config.tipi_garanzia USING btree (id)` |
| uq_tipi_garanzia_codice | `CREATE UNIQUE INDEX uq_tipi_garanzia_codice ON config.tipi_garanzia USING btree (codice)` |
| uq_tipi_garanzia_codice_interno | `CREATE UNIQUE INDEX uq_tipi_garanzia_codice_interno ON config.tipi_garanzia USING btree (codice_interno)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_tipi_garanzia_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('RIGA')` |
| trg_tipi_garanzia_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('RIGA')` |
| trg_tipi_garanzia_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('RIGA')` |
| trg_tipi_garanzia_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_tipi_garanzia_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_tipi_garanzia_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE')` |
| trg_tipi_garanzia_a10_clienti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('anagrafiche', 'clienti', 'garanzia_tipo', 'codice_interno', 'attivo')` |
| trg_tipi_garanzia_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_tipi_garanzia_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_tipi_garanzia_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_tipi_garanzia_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_tipi_garanzia_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_tipi_garanzia_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_tipi_garanzia_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('tipi_garanzia_id')` |
| trg_tipi_garanzia_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('tipi_garanzia_id')` |

---
{% include-markdown "signature-core.md" %}
