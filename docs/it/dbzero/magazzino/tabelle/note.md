{% include-markdown "it/dbzero/magazzino/manual/note.md" %}
# 📚 Tabella `note`

> 📝 **Descrizione**
>
> Note testuali di magazzino, ancorate a un documento interno, a una sua riga, a un movimento, a un seriale o a un suo evento. Tabella padre partizionata per target_tipo, col codice di config.tipi_entita: una partizione per tipo, ognuna con la FK verso la sua tabella. Ha la forma delle note di vendite, acquisti e catalogo: stile e lingua sono riferimenti ai vocabolari (id_stile, id_lingua). Si legge da magazzino.vw_note. Perimetro: l'emittente della cosa annotata (script.fn_scope_note_magazzino_ef_perimetro).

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
| FOREIGN KEY | fk_mag_note_id_lingua | id_lingua |
| FOREIGN KEY | fk_mag_note_id_stile | id_stile |
| FOREIGN KEY | fk_mag_note_target_tipo | target_tipo |
| PRIMARY KEY | pk_magazzino_note | target_tipo, id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_mag_note_by_riga | `CREATE INDEX ix_mag_note_by_riga ON ONLY magazzino.note USING btree (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq) WHERE (target_riga_id IS NOT NULL)` |
| ix_mag_note_render_order | `CREATE INDEX ix_mag_note_render_order ON ONLY magazzino.note USING btree (target_tipo, target_id, anchor_tipo, posizione, seq) WITH (fillfactor='100', deduplicate_items='true')` |
| pk_magazzino_note | `CREATE UNIQUE INDEX pk_magazzino_note ON ONLY magazzino.note USING btree (target_tipo, id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |

---
{% include-markdown "signature-core.md" %}
