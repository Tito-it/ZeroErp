{% include-markdown "it/dbzero/magazzino/manual/note_trasferimento_riga.md" %}
# 📚 Tabella `note_trasferimento_riga`

> 📝 **Descrizione**
>
> Partizione di magazzino.note per le righe di magazzino.trasferimenti_righe (target_tipo TRASFERIMENTO_RIGA): target_id è la testata (magazzino.trasferimenti), target_riga_id la riga, ognuna con la sua FK. Cancellata la testata o la riga, la nota va con lei.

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
| id_stile | bigint | NO |  |
| id_lingua | bigint | YES |  |
| in_stampa | boolean | NO | true |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_note_anchor_tipo |  |
| CHECK | chk_note_posizione |  |
| CHECK | chk_note_seq_pos |  |
| CHECK | chk_note_trasf_riga_anchor |  |
| FOREIGN KEY | fk_mag_note_id_lingua | id_lingua |
| FOREIGN KEY | fk_mag_note_id_stile | id_stile |
| FOREIGN KEY | fk_mag_note_target_tipo | target_tipo |
| FOREIGN KEY | fk_note_trasf_riga_riga | target_riga_id |
| FOREIGN KEY | fk_note_trasf_riga_testata | target_id |
| PRIMARY KEY | note_trasferimento_riga_pkey | target_tipo, id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_note_trasf_riga_render | `CREATE INDEX ix_note_trasf_riga_render ON magazzino.note_trasferimento_riga USING btree (target_id, anchor_tipo, target_riga_id, posizione, seq) WITH (fillfactor='100', deduplicate_items='true')` |
| note_trasferimento_riga_pkey | `CREATE UNIQUE INDEX note_trasferimento_riga_pkey ON magazzino.note_trasferimento_riga USING btree (target_tipo, id)` |
| note_trasferimento_riga_target_tipo_target_id_anchor_tipo_p_idx | `CREATE INDEX note_trasferimento_riga_target_tipo_target_id_anchor_tipo_p_idx ON magazzino.note_trasferimento_riga USING btree (target_tipo, target_id, anchor_tipo, posizione, seq) WITH (fillfactor='100', deduplicate_items='true')` |
| note_trasferimento_riga_target_tipo_target_id_target_riga_i_idx | `CREATE INDEX note_trasferimento_riga_target_tipo_target_id_target_riga_i_idx ON magazzino.note_trasferimento_riga USING btree (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq) WHERE (target_riga_id IS NOT NULL)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_note_trasferimento_riga_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_note_trasferimento_riga_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |

---
{% include-markdown "signature-core.md" %}
