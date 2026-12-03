{% include-markdown "it/dbzero/ui/manual/lista_preset_colonna.md" %}
# 📚 Tabella `lista_preset_colonna`

> 📝 **Descrizione**
>
> La composizione di un preset di lista: una riga per ogni colonna del catalogo che il preset include, con la posizione, la larghezza, se si vede subito e se è fissata. Una riga per preset e colonna. È una parte del preset, senza attivo né audit. Una composizione cambiata sposta la chiave colonne della data del contenuto del preset, a fine transazione (ui.trgfn_preset_riga_tocca_preset).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| preset_id | integer | NO |  |
| colonna_id | integer | NO |  |
| ordine | integer | NO |  |
| larghezza | integer | YES |  |
| visibile | boolean | NO | true |
| fissata | boolean | NO | false |
| lista_id | integer | NO |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_lista_preset_colonna_lista_colonna | colonna_id |
| FOREIGN KEY | fk_lista_preset_colonna_lista_preset | preset_id |
| FOREIGN KEY | fk_ui_lista_preset_colonna_colonna_della_lista | colonna_id, lista_id |
| FOREIGN KEY | fk_ui_lista_preset_colonna_preset_della_lista | preset_id, lista_id |
| PRIMARY KEY | pk_ui_lista_preset_colonna | preset_id, colonna_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_ui_lista_preset_colonna_colonna_id | `CREATE INDEX ix_ui_lista_preset_colonna_colonna_id ON ui.lista_preset_colonna USING btree (colonna_id)` |
| pk_ui_lista_preset_colonna | `CREATE UNIQUE INDEX pk_ui_lista_preset_colonna ON ui.lista_preset_colonna USING btree (preset_id, colonna_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_lista_preset_colonna_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('FIGLIA', 'preset_id', 'ui.lista_preset')` |
| trg_lista_preset_colonna_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('FIGLIA', 'preset_id', 'ui.lista_preset')` |
| trg_lista_preset_colonna_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('FIGLIA', 'preset_id', 'ui.lista_preset')` |
| trg_lista_preset_colonna_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_lista_preset_colonna_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_ui_lista_preset_colonna_a20_contenitore_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION ui.trgfn_preset_riga_contenitore()` |
| trg_ui_lista_preset_colonna_a20_contenitore_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION ui.trgfn_preset_riga_contenitore()` |
| trg_ui_lista_preset_colonna_z10_tocca_preset_ins_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION ui.trgfn_preset_riga_tocca_preset('ui.lista_preset')` |
| trg_ui_lista_preset_colonna_z10_tocca_preset_ins_upd_dlt | AFTER | INSERT | `EXECUTE FUNCTION ui.trgfn_preset_riga_tocca_preset('ui.lista_preset')` |
| trg_ui_lista_preset_colonna_z10_tocca_preset_ins_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION ui.trgfn_preset_riga_tocca_preset('ui.lista_preset')` |

---
{% include-markdown "signature-core.md" %}
