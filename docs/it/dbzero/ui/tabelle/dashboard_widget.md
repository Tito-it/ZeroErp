{% include-markdown "it/dbzero/ui/manual/dashboard_widget.md" %}
# 📚 Tabella `dashboard_widget`

> 📝 **Descrizione**
>
> Il pool di una dashboard: i widget del catalogo globale (ui.widget) che può mostrare, e in che ordine quando nessuno ha scelto. Una riga per dashboard e widget. Un widget fuori dal pool non compare, anche se una preferenza o un preset lo nominano. È una parte della dashboard, senza attivo né audit. La scrive il seed; l'applicazione la legge.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| dashboard_id | integer | NO |  |
| widget_id | integer | NO |  |
| ordine_default | integer | NO |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_ui_dashboard_widget_dashboard_definizione | dashboard_id |
| FOREIGN KEY | fk_ui_dashboard_widget_widget | widget_id |
| PRIMARY KEY | pk_ui_dashboard_widget | dashboard_id, widget_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_ui_dashboard_widget_widget_id | `CREATE INDEX ix_ui_dashboard_widget_widget_id ON ui.dashboard_widget USING btree (widget_id)` |
| pk_ui_dashboard_widget | `CREATE UNIQUE INDEX pk_ui_dashboard_widget ON ui.dashboard_widget USING btree (dashboard_id, widget_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_dashboard_widget_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_dashboard_widget_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_dashboard_widget_a10_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('dashboard_id', 'E_UI_WIDGET_IMMUTABILE', 'widget_id', 'E_UI_WIDGET_IMMUTABILE')` |
| trg_ui_dashboard_widget_a10_guard_in_uso_dlt | BEFORE | DELETE | `EXECUTE FUNCTION ui.trgfn_ui_dashboard_widget_guard_in_uso()` |
| trg_ui_dashboard_widget_z10_ritira_dalle_preferenze_dlt | AFTER | DELETE | `EXECUTE FUNCTION ui.trgfn_voce_ritira_dalle_preferenze()` |

---
{% include-markdown "signature-core.md" %}
