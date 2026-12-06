{% include-markdown "it/dbzero/anagrafiche/manual/soggetti_titoli_iva_movimenti.md" %}
# 📚 Tabella `soggetti_titoli_iva_movimenti`

> 📝 **Descrizione**
>
> Il registro del consumo di plafond di un titolo IVA: ogni riga di fattura consumata, ogni restituzione di una nota di credito e ogni forzatura manuale e' una riga. Un movimento FATTURA porta il segno della sua riga: il plafond si consuma sul netto della fattura, e una riga negativa (uno sconto, un componente di kit negativo) restituisce capienza; resta FATTURA perche' il tipo dice quale documento l'ha prodotto, non il verso. anagrafiche.soggetti_titoli_iva.imponibile_utilizzato e' la somma del registro, mantenuta dal trigger dell'accumulatore. Un registro e non una colonna forzabile, perche' un numero memorizzato e corretto a mano diverge in silenzio da cio' che rappresenta: qui la forzatura ha un motivo, un autore e una data, il consumo e' algebrico anche per la nota di credito, e la riconciliazione col fatturato e' una query. Una FORZATURA non nomina fatture: registra cio' che il sistema non ha fatturato (chk_stiva_movimenti_documento). I movimenti di documento li scrivono anagrafiche.fn_consuma_plafond_titolo_iva_righe (FATTURA) e anagrafiche.fn_restituisci_plafond_nota_credito (NOTA_CREDITO), una volta per titolo, documento e riga (uq_stiva_movimenti_documento); per ogni strada vale il guard trg_soggetti_titoli_iva_movimenti_a10_guard_documento_ins. Il registro e' append-only (E_TITOLO_IVA_MOVIMENTO_IMMUTABILE): un errore si corregge con l'annullo, anagrafiche.fn_annulla_movimento_titolo_iva. Nessun ON DELETE CASCADE verso il titolo: un movimento e' un fatto contabile.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| titolo_iva_id | bigint | NO |  |
| tipo_movimento | character varying(24) | NO |  |
| imponibile | numeric(15,2) | NO |  |
| data_movimento | date | NO |  |
| fattura_id | bigint | YES |  |
| fattura_riga_id | bigint | YES |  |
| motivo | character varying(255) | YES |  |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| annulla_movimento_id | bigint | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_soggetti_titoli_iva_movimenti_imponibile_finito |  |
| CHECK | chk_stiva_movimenti_auto_annullo |  |
| CHECK | chk_stiva_movimenti_documento |  |
| CHECK | chk_stiva_movimenti_motivo_forzatura |  |
| CHECK | chk_stiva_movimenti_riga_con_fattura |  |
| CHECK | chk_stiva_movimenti_segno |  |
| CHECK | chk_stiva_movimenti_tipo |  |
| FOREIGN KEY | fk_soggetti_titoli_iva_movimenti_annulla | annulla_movimento_id |
| FOREIGN KEY | fk_soggetti_titoli_iva_movimenti_fattura | fattura_id |
| FOREIGN KEY | fk_soggetti_titoli_iva_movimenti_fattura_riga | fattura_riga_id |
| FOREIGN KEY | fk_soggetti_titoli_iva_movimenti_titolo | titolo_iva_id |
| PRIMARY KEY | pk_soggetti_titoli_iva_movimenti | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_stiva_movimenti_fattura_id | `CREATE INDEX ix_stiva_movimenti_fattura_id ON anagrafiche.soggetti_titoli_iva_movimenti USING btree (fattura_id) WHERE (fattura_id IS NOT NULL)` |
| ix_stiva_movimenti_titolo | `CREATE INDEX ix_stiva_movimenti_titolo ON anagrafiche.soggetti_titoli_iva_movimenti USING btree (titolo_iva_id, data_movimento)` |
| pk_soggetti_titoli_iva_movimenti | `CREATE UNIQUE INDEX pk_soggetti_titoli_iva_movimenti ON anagrafiche.soggetti_titoli_iva_movimenti USING btree (id)` |
| uq_stiva_movimenti_annulla | `CREATE UNIQUE INDEX uq_stiva_movimenti_annulla ON anagrafiche.soggetti_titoli_iva_movimenti USING btree (annulla_movimento_id) WHERE (annulla_movimento_id IS NOT NULL)` |
| uq_stiva_movimenti_documento | `CREATE UNIQUE INDEX uq_stiva_movimenti_documento ON anagrafiche.soggetti_titoli_iva_movimenti USING btree (titolo_iva_id, tipo_movimento, fattura_id, fattura_riga_id) NULLS NOT DISTINCT WHERE (fattura_id IS NOT NULL)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_soggetti_titoli_iva_movimenti_a03_append_only_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_TITOLO_IVA_MOVIMENTO_IMMUTABILE', 'tipo_movimento', 'data_movimento')` |
| trg_soggetti_titoli_iva_movimenti_a03_append_only_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_TITOLO_IVA_MOVIMENTO_IMMUTABILE', 'tipo_movimento', 'data_movimento')` |
| trg_soggetti_titoli_iva_movimenti_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_soggetti_titoli_iva_movimenti_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_soggetti_titoli_iva_movimenti_a10_guard_documento_ins | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento()` |
| trg_soggetti_titoli_iva_movimenti_a10_soggetti_titoli_iv_39df48 | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'soggetti_titoli_iva', 'attivo', 'titolo_iva_id', 'id')` |
| trg_soggetti_titoli_iva_movimenti_a10_soggetti_titoli_iv_39df48 | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'soggetti_titoli_iva', 'attivo', 'titolo_iva_id', 'id')` |
| trg_soggetti_titoli_iva_movimenti_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_soggetti_titoli_iva_movimenti_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_soggetti_titoli_iva_movimenti_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_soggetti_titoli_iva_movimenti_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_stiva_movimenti_a10_guard_annullo_ins | BEFORE | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_stiva_movimenti_guard_annullo()` |
| trg_stiva_movimenti_z90_accumulatore_ins_upd_dlt | AFTER | INSERT | `EXECUTE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore()` |
| trg_stiva_movimenti_z90_accumulatore_ins_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore()` |
| trg_stiva_movimenti_z90_accumulatore_ins_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore()` |

---
{% include-markdown "signature-core.md" %}
