{% include-markdown "it/dbzero/catalogo/manual/note.md" %}
# 📚 Tabella `note`

> 📝 **Descrizione**
>
> Note testuali di catalogo, ancorate a un articolo o a un legame di distinta. Tabella padre partizionata per target_tipo, col codice di config.tipi_entita: ARTICOLO nella partizione catalogo.note_articoli, ARTICOLO_COMPONENTE in catalogo.note_articoli_componenti. Ha la forma delle note degli altri schemi: un testo non vuoto (chk_note_testo_non_vuoto), user_insert e user_update text, tx_id. Annota l'anagrafica intera, mai una riga (chk_note_catalogo_ancora_documento). La nota non tiene acceso il suo bersaglio e non chiede che sia acceso: e' un'eccezione dell'automazione ATTIVO (dbops.automazione_attivo_eccezioni). Si scrive sulla partizione; si legge da catalogo.vw_note.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| target_tipo | character varying(50) | NO |  |
| target_id | uuid | NO |  |
| target_riga_id | uuid | YES |  |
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
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_note_anchor_tipo |  |
| CHECK | chk_note_catalogo_ancora_documento |  |
| CHECK | chk_note_posizione |  |
| CHECK | chk_note_seq_pos |  |
| CHECK | chk_note_testo_non_vuoto |  |
| FOREIGN KEY | fk_cat_note_id_lingua | id_lingua |
| FOREIGN KEY | fk_cat_note_id_stile | id_stile |
| FOREIGN KEY | fk_cat_note_target_tipo | target_tipo |
| PRIMARY KEY | pk_note | target_tipo, id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_note_render_order | `CREATE INDEX ix_note_render_order ON ONLY catalogo.note USING btree (target_tipo, target_id, anchor_tipo, posizione, seq)` |
| pk_note | `CREATE UNIQUE INDEX pk_note ON ONLY catalogo.note USING btree (target_tipo, id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_note_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |

---
{% include-markdown "signature-core.md" %}
