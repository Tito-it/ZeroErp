{% include-markdown "it/dbzero/config/manual/area_model_relations.md" %}
# 📚 Tabella `area_model_relations`

> 📝 **Descrizione**
>
> Relazioni padre/figlio fra gli oggetti del catalogo dei permessi (config.area_model_overrides). Servono a mostrare il figlio accanto ai suoi padri nella matrice dei permessi: NON cambiano nessun livello, e il figlio segue solo il proprio override e il tetto della sua area. Un figlio puo' avere piu' padri; i livelli sono due soli, quindi un figlio non e' mai padre. Padre e figlio sono a catalogo, non riservati e della stessa area. La scrive solo il seed: per l'applicazione e' in sola lettura.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | integer | NO |  |
| padre_app_label | character varying(100) | NO |  |
| padre_model_name | character varying(100) | NO |  |
| figlio_app_label | character varying(100) | NO |  |
| figlio_model_name | character varying(100) | NO |  |
| area_id | integer | NO |  |
| riservato | boolean | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_area_model_relations_padre_diverso_da_figlio |  |
| FOREIGN KEY | fk_area_model_relations_figlio | figlio_app_label, figlio_model_name, riservato, area_id |
| FOREIGN KEY | fk_area_model_relations_padre | padre_app_label, padre_model_name, riservato, area_id |
| PRIMARY KEY | pk_area_model_relations | id |
| UNIQUE | uq_area_model_relations_padre_figlio | padre_app_label, padre_model_name, figlio_app_label, figlio_model_name |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_area_model_relations | `CREATE UNIQUE INDEX pk_area_model_relations ON config.area_model_relations USING btree (id)` |
| uq_area_model_relations_padre_figlio | `CREATE UNIQUE INDEX uq_area_model_relations_padre_figlio ON config.area_model_relations USING btree (padre_app_label, padre_model_name, figlio_app_label, figlio_model_name)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_area_model_relations_a10_guard_un_livello_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION config.trgfn_area_model_relations_guard_un_livello()` |
| trg_area_model_relations_a10_guard_un_livello_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION config.trgfn_area_model_relations_guard_un_livello()` |
| trg_area_model_relations_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_area_model_relations_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |

---
{% include-markdown "signature-core.md" %}
