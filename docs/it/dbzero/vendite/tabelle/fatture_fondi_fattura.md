{% include-markdown "it/dbzero/vendite/manual/fatture_fondi_fattura.md" %}
# 📚 Tabella `fatture_fondi_fattura`

> 📝 **Descrizione**
>
> I fondi applicati a una fattura: gli importi, col loro segno, che entrano nel suo totale a pagare accanto al totale del documento. Positivo, un addebito portato da un'altra fattura; negativo, un credito del cliente riportato qui. Ogni riga nata da un atto lo nomina in fondo_source_id: la scrivono il giro di fatturazione (vendite.fn_applica_fondi_fattura) e la conferma di un riporto (pagamenti.fn_conferma_sistemazione), la toglie chi cancella o fa cadere l'atto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| fattura_id | bigint | NO |  |
| riferimento_fattura_id | bigint | YES |  |
| tipo_fondo_fattura_id | bigint | NO |  |
| importo | numeric | NO |  |
| meta | jsonb | NO | '{}'::jsonb |
| attivo | boolean | NO | true |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |
| fondo_source_id | bigint | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_fatture_fondi_fattura_importo_finito |  |
| FOREIGN KEY | fk_fatture_fondi_fattura_fattura | fattura_id |
| FOREIGN KEY | fk_fatture_fondi_fattura_fondo_source | fondo_source_id |
| FOREIGN KEY | fk_fatture_fondi_fattura_rif_fattura | riferimento_fattura_id |
| FOREIGN KEY | fk_fatture_fondi_fattura_tipo | tipo_fondo_fattura_id |
| PRIMARY KEY | pk_fatture_fondi_fattura | id |
| UNIQUE | uq_fatture_fondi_fattura_fondo_source | fondo_source_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_fatture_fondi_fattura_fattura | `CREATE INDEX ix_fatture_fondi_fattura_fattura ON vendite.fatture_fondi_fattura USING btree (fattura_id)` |
| ix_fatture_fondi_fattura_tipo | `CREATE INDEX ix_fatture_fondi_fattura_tipo ON vendite.fatture_fondi_fattura USING btree (tipo_fondo_fattura_id)` |
| pk_fatture_fondi_fattura | `CREATE UNIQUE INDEX pk_fatture_fondi_fattura ON vendite.fatture_fondi_fattura USING btree (id)` |
| uq_fatture_fondi_fattura_fondo_source | `CREATE UNIQUE INDEX uq_fatture_fondi_fattura_fondo_source ON vendite.fatture_fondi_fattura USING btree (fondo_source_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_fatture_fondi_fattura_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_fatture_fondi_fattura_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_fatture_fondi_fattura_a10_fatture_fondi_fattura_sour_e403fb | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'fatture_fondi_fattura_source', 'attivo', 'fondo_source_id', 'id')` |
| trg_fatture_fondi_fattura_a10_fatture_fondi_fattura_sour_e403fb | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'fatture_fondi_fattura_source', 'attivo', 'fondo_source_id', 'id')` |
| trg_fatture_fondi_fattura_a10_tipi_fondi_fattura_require_248952 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'tipi_fondi_fattura', 'attivo', 'tipo_fondo_fattura_id', 'id')` |
| trg_fatture_fondi_fattura_a10_tipi_fondi_fattura_require_248952 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'tipi_fondi_fattura', 'attivo', 'tipo_fondo_fattura_id', 'id')` |
| trg_fatture_fondi_fattura_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_fatture_fondi_fattura_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_fatture_fondi_fattura_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_fatture_fondi_fattura_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
