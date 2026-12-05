{% include-markdown "it/dbzero/ui/manual/widget.md" %}
# 📚 Tabella `widget`

> 📝 **Descrizione**
>
> Il catalogo globale dei widget delle dashboard: ogni widget è una card con un'etichetta, un contatore, una soglia di attenzione e un collegamento a una schermata già filtrata. Il legame con le dashboard è il pool (ui.dashboard_widget). deep_link, contatore_key e soglia sono opachi per il database; chi vede il widget lo dicono area e azione. La scrive il seed; l'applicazione la legge.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | integer | NO |  |
| codice | character varying(80) | NO |  |
| etichetta | character varying(120) | NO |  |
| etichetta_i18n_key | character varying(120) | YES |  |
| tipo_widget | ui.tipo_widget | NO | 'kpi'::ui.tipo_widget |
| deep_link | jsonb | YES |  |
| contatore_key | character varying(120) | YES |  |
| soglia | jsonb | YES |  |
| area_id | integer | YES |  |
| azione_id | integer | YES |  |
| attivo | boolean | NO | true |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | character varying(80) | NO |  |
| data_update | timestamp with time zone | NO | now() |
| user_update | character varying(80) | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_widget_codice_non_vuoto |  |
| CHECK | chk_widget_contatore_key_non_vuota |  |
| CHECK | chk_widget_etichetta_i18n_key_non_vuota |  |
| CHECK | chk_widget_etichetta_non_vuota |  |
| FOREIGN KEY | fk_ui_widget_aree_funzionali | area_id |
| FOREIGN KEY | fk_ui_widget_azione_della_sua_area | azione_id, area_id |
| FOREIGN KEY | fk_ui_widget_azioni_processo | azione_id |
| PRIMARY KEY | widget_pkey | id |
| UNIQUE | uq_ui_widget_codice | codice |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_ui_widget_area_id | `CREATE INDEX ix_ui_widget_area_id ON ui.widget USING btree (area_id) WHERE (area_id IS NOT NULL)` |
| ix_ui_widget_azione_id | `CREATE INDEX ix_ui_widget_azione_id ON ui.widget USING btree (azione_id) WHERE (azione_id IS NOT NULL)` |
| uq_ui_widget_codice | `CREATE UNIQUE INDEX uq_ui_widget_codice ON ui.widget USING btree (codice)` |
| widget_pkey | `CREATE UNIQUE INDEX widget_pkey ON ui.widget USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_widget_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice', 'E_UI_WIDGET_IMMUTABILE')` |
| trg_widget_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_widget_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_widget_a10_aree_funzionali_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'aree_funzionali', 'attivo', 'area_id', 'id')` |
| trg_widget_a10_aree_funzionali_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'aree_funzionali', 'attivo', 'area_id', 'id')` |
| trg_widget_a10_azioni_processo_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'azioni_processo', 'attivo', 'azione_id', 'id')` |
| trg_widget_a10_azioni_processo_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'azioni_processo', 'attivo', 'azione_id', 'id')` |
| trg_widget_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_widget_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |

---
{% include-markdown "signature-core.md" %}
