{% include-markdown "it/dbzero/magazzino/manual/causali.md" %}
# 📚 Tabella `causali`

> 📝 **Descrizione**
>
> Il catalogo delle causali di movimento: il verso (segno), se la causale è una rettifica (is_rettifica), se ammette la giacenza negativa (consente_stock_negativo). La valorizzazione è una sola per tutte le causali e gli obblighi di lotto e seriale li dice l'articolo: la primitiva magazzino.fn_scrivi_movimento è guidata da due cataloghi, la causale e l'articolo. Uguale per tutti gli emittenti: fuori dal perimetro RLS.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice | character varying(32) | NO |  |
| descrizione | character varying(255) | NO |  |
| segno | smallint | NO |  |
| ordine | smallint | NO | 0 |
| attivo | boolean | NO | true |
| meta | jsonb | YES | '{}'::jsonb |
| tx_id | uuid | YES |  |
| user_insert | text | NO | CURRENT_USER |
| user_update | text | NO | CURRENT_USER |
| data_insert | timestamp with time zone | NO | now() |
| data_update | timestamp with time zone | YES |  |
| is_rettifica | boolean | NO | false |
| consente_stock_negativo | boolean | NO | false |
| codice_interno | character varying(32) | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_mag_causali_codice_interno_nonvuoto |  |
| CHECK | chk_magazzino_causali_segno |  |
| PRIMARY KEY | pk_magazzino_causali | id |
| UNIQUE | uq_mag_causali_codice_interno | codice_interno |
| UNIQUE | uq_magazzino_causali_codice | codice |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_magazzino_causali_attivo | `CREATE INDEX ix_magazzino_causali_attivo ON magazzino.causali USING btree (attivo)` |
| pk_magazzino_causali | `CREATE UNIQUE INDEX pk_magazzino_causali ON magazzino.causali USING btree (id)` |
| uq_mag_causali_codice_interno | `CREATE UNIQUE INDEX uq_mag_causali_codice_interno ON magazzino.causali USING btree (codice_interno)` |
| uq_magazzino_causali_codice | `CREATE UNIQUE INDEX uq_magazzino_causali_codice ON magazzino.causali USING btree (codice)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_causali_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('COLONNA', 'codice,segno,attivo,is_rettifica,consente_stock_negativo,codice_interno', 'descrizione,ordine')` |
| trg_causali_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('COLONNA', 'codice,segno,attivo,is_rettifica,consente_stock_negativo,codice_interno', 'descrizione,ordine')` |
| trg_causali_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('COLONNA', 'codice,segno,attivo,is_rettifica,consente_stock_negativo,codice_interno', 'descrizione,ordine')` |
| trg_causali_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_causali_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_causali_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE')` |
| trg_causali_a10_causali_trasporto_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('config', 'causali_trasporto', 'causale_magazzino', 'codice_interno', 'attivo')` |
| trg_causali_a10_movimenti_attesi_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'movimenti_attesi', 'causale_id', 'id', 'attivo')` |
| trg_causali_a10_movimenti_block_deact_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_prevent_deactivate_if_children('magazzino', 'movimenti', 'causale_id', 'id', 'attivo')` |
| trg_causali_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_causali_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_causali_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_causali_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_causali_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_causali_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_causali_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('causali_id')` |
| trg_causali_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('causali_id')` |

---
{% include-markdown "signature-core.md" %}
