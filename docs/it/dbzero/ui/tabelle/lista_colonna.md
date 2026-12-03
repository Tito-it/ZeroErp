{% include-markdown "it/dbzero/ui/manual/lista_colonna.md" %}
# 📚 Tabella `lista_colonna`

> 📝 **Descrizione**
>
> Il catalogo delle colonne che ogni lista configurabile può mostrare: per ciascuna l'etichetta, il campo da cui legge (nella relazione della lista o nella sintesi della lineage), il tipo e il formato, la posizione e la larghezza di partenza, e che cosa se ne può fare (filtrare, ordinare, esportare, cercarci). Il livello di ogni colonna per un utente è ui.fn_lista_colonne_livello.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | integer | NO |  |
| lista_id | integer | NO |  |
| codice | character varying(80) | NO |  |
| etichetta | character varying(120) | NO |  |
| etichetta_estesa | character varying(200) | YES |  |
| campo_sorgente | character varying(120) | YES |  |
| tipo_colonna | ui.tipo_colonna | NO | 'informazione'::ui.tipo_colonna |
| tipo_dato | ui.tipo_dato | NO |  |
| formato | character varying(40) | YES |  |
| larghezza_default | integer | YES |  |
| ordine_default | integer | NO |  |
| allineamento | ui.allineamento_colonna | NO | 'left'::ui.allineamento_colonna |
| gruppo | character varying(60) | YES |  |
| gruppo_ordine | integer | YES |  |
| filtrabile | boolean | NO | true |
| ordinabile | boolean | NO | true |
| esportabile | boolean | NO | true |
| ricercabile_full | boolean | NO | false |
| sensibile | boolean | NO | false |
| attivo | boolean | NO | true |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | character varying(80) | NO |  |
| data_update | timestamp with time zone | NO | now() |
| user_update | character varying(80) | NO | CURRENT_USER |
| etichetta_i18n_key | character varying(120) | YES |  |
| priorita | smallint | NO | 50 |
| origine_campo | ui.origine_campo_lista | NO | 'VISTA'::ui.origine_campo_lista |
| vuoto_ordinato_come_massimo | boolean | NO | false |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_lista_colonna_campo_sorgente_non_vuoto |  |
| CHECK | chk_lista_colonna_etichetta_estesa_non_vuota |  |
| CHECK | chk_lista_colonna_etichetta_i18n_key_non_vuota |  |
| CHECK | chk_lista_colonna_formato_non_vuoto |  |
| CHECK | chk_lista_colonna_gruppo_non_vuoto |  |
| CHECK | chk_ui_lista_colonna_azione_senza_campo |  |
| CHECK | chk_ui_lista_colonna_lineage_solo_mostrata |  |
| CHECK | chk_ui_lista_colonna_priorita_non_negativa |  |
| CHECK | chk_ui_lista_colonna_senza_campo_non_esportabile |  |
| CHECK | chk_ui_lista_colonna_vuoto_massimo_con_campo |  |
| FOREIGN KEY | fk_lista_colonna_lista_definizione | lista_id |
| PRIMARY KEY | lista_colonna_pkey | id |
| UNIQUE | uq_ui_lista_colonna_id_lista | id, lista_id |
| UNIQUE | uq_ui_lista_colonna_lista_codice | lista_id, codice |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| lista_colonna_pkey | `CREATE UNIQUE INDEX lista_colonna_pkey ON ui.lista_colonna USING btree (id)` |
| uq_ui_lista_colonna_id_lista | `CREATE UNIQUE INDEX uq_ui_lista_colonna_id_lista ON ui.lista_colonna USING btree (id, lista_id)` |
| uq_ui_lista_colonna_lista_codice | `CREATE UNIQUE INDEX uq_ui_lista_colonna_lista_codice ON ui.lista_colonna USING btree (lista_id, codice)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_lista_colonna_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('COLONNA', 'lista_id,codice,campo_sorgente,origine_campo,tipo_colonna,tipo_dato,formato,filtrabile,ordinabile,ricercabile_full,sensibile,etichetta_i18n_key,vuoto_ordinato_come_massimo', 'etichetta,etichetta_estesa,larghezza_default,ordine_default,allineamento,gruppo,gruppo_ordine,esportabile,priorita,attivo')` |
| trg_lista_colonna_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('COLONNA', 'lista_id,codice,campo_sorgente,origine_campo,tipo_colonna,tipo_dato,formato,filtrabile,ordinabile,ricercabile_full,sensibile,etichetta_i18n_key,vuoto_ordinato_come_massimo', 'etichetta,etichetta_estesa,larghezza_default,ordine_default,allineamento,gruppo,gruppo_ordine,esportabile,priorita,attivo')` |
| trg_lista_colonna_a00_seed_primo_impianto_ins_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_seed_primo_impianto('COLONNA', 'lista_id,codice,campo_sorgente,origine_campo,tipo_colonna,tipo_dato,formato,filtrabile,ordinabile,ricercabile_full,sensibile,etichetta_i18n_key,vuoto_ordinato_come_massimo', 'etichetta,etichetta_estesa,larghezza_default,ordine_default,allineamento,gruppo,gruppo_ordine,esportabile,priorita,attivo')` |
| trg_lista_colonna_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_lista_colonna_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_lista_colonna_a10_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice', 'E_UI_COLONNA_CODICE_IMMUTABILE', 'lista_id', 'E_UI_COLONNA_CODICE_IMMUTABILE')` |
| trg_lista_colonna_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_lista_colonna_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_ui_lista_colonna_a10_valida_campo_sorgente_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION ui.trgfn_ui_lista_colonna_a10_valida_campo_sorgente()` |
| trg_ui_lista_colonna_a10_valida_campo_sorgente_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION ui.trgfn_ui_lista_colonna_a10_valida_campo_sorgente()` |
| trg_ui_lista_colonna_z10_ritira_dalle_preferenze_dlt | AFTER | DELETE | `EXECUTE FUNCTION ui.trgfn_voce_ritira_dalle_preferenze()` |

---
{% include-markdown "signature-core.md" %}
