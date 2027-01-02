{% include-markdown "it/dbzero/vendite/manual/note_resi.md" %}
# 📚 Tabella `note_resi`

> 📝 **Descrizione**
>
> Le note del reso di vendita: partizione di vendite.note per RESO_VENDITA. Ancora DOCUMENTO (testata: HEADER, FOOTER, SEZIONE) o RIGA (prima o dopo una riga del reso: BEFORE, AFTER), con FK forti verso vendite.resi e vendite.resi_righe. Le legge e le scrive solo l'operatore, nel perimetro dell'emittente del reso.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| target_tipo | character varying(50) | NO |  |
| target_id | bigint | NO |  |
| target_riga_id | bigint | YES |  |
| anchor_tipo | character varying(12) | NO |  |
| posizione | character varying(12) | NO |  |
| seq | integer | NO | 10 |
| testo | text | YES |  |
| testo_md | text | YES |  |
| in_stampa | boolean | NO | true |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| id_stile | bigint | NO |  |
| id_lingua | bigint | YES |  |
| tx_id | uuid | YES |  |
| target_kit_key | text | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_note_anchor_tipo |  |
| CHECK | chk_note_kit_key |  |
| CHECK | chk_note_posizione |  |
| CHECK | chk_note_seq_pos |  |
| CHECK | chk_note_testo_non_vuoto |  |
| CHECK | chk_resi_note_anchor |  |
| FOREIGN KEY | fk_resi_note_riga | target_riga_id |
| FOREIGN KEY | fk_resi_note_testata | target_id |
| FOREIGN KEY | fk_vendite_note_id_lingua | id_lingua |
| FOREIGN KEY | fk_vendite_note_id_stile | id_stile |
| FOREIGN KEY | fk_vendite_note_target_tipo | target_tipo |
| PRIMARY KEY | note_resi_pkey | target_tipo, id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_resi_note_render | `CREATE INDEX ix_resi_note_render ON vendite.note_resi USING btree (target_id, anchor_tipo, target_riga_id, posizione, seq)` |
| note_resi_pkey | `CREATE UNIQUE INDEX note_resi_pkey ON vendite.note_resi USING btree (target_tipo, id)` |
| note_resi_target_tipo_target_id_anchor_tipo_posizione_seq_idx | `CREATE INDEX note_resi_target_tipo_target_id_anchor_tipo_posizione_seq_idx ON vendite.note_resi USING btree (target_tipo, target_id, anchor_tipo, posizione, seq)` |
| note_resi_target_tipo_target_id_target_riga_id_anchor_tipo__idx | `CREATE INDEX note_resi_target_tipo_target_id_target_riga_id_anchor_tipo__idx ON vendite.note_resi USING btree (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq) WHERE (target_riga_id IS NOT NULL)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_note_resi_a05_doc_bozza_ins_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION vendite.trgfn_doc_righe_lock_fuori_bozza('RESO_VENDITA', 'target_id', 'DRAFT', 'TESTATA', '', '', 'E_NOTA_DOC_NON_BOZZA', 'in_stampa')` |
| trg_note_resi_a05_doc_bozza_ins_upd_dlt | BEFORE | INSERT | `EXECUTE FUNCTION vendite.trgfn_doc_righe_lock_fuori_bozza('RESO_VENDITA', 'target_id', 'DRAFT', 'TESTATA', '', '', 'E_NOTA_DOC_NON_BOZZA', 'in_stampa')` |
| trg_note_resi_a05_doc_bozza_ins_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION vendite.trgfn_doc_righe_lock_fuori_bozza('RESO_VENDITA', 'target_id', 'DRAFT', 'TESTATA', '', '', 'E_NOTA_DOC_NON_BOZZA', 'in_stampa')` |
| trg_note_resi_a10_resi_righe_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'resi_righe', 'attivo', 'target_riga_id', 'id')` |
| trg_note_resi_a10_resi_righe_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('vendite', 'resi_righe', 'attivo', 'target_riga_id', 'id')` |
| trg_note_resi_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_note_resi_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_note_resi_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_note_resi_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_note_resi_validate_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_note_validate_generic('vendite.resi_righe', 'reso_id')` |
| trg_note_resi_validate_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_note_validate_generic('vendite.resi_righe', 'reso_id')` |

---
{% include-markdown "signature-core.md" %}
