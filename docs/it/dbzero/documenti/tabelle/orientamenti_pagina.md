{% include-markdown "it/dbzero/documenti/manual/orientamenti_pagina.md" %}
# 📚 Tabella `orientamenti_pagina`

> 📝 **Descrizione**
>
> Gli orientamenti di pagina del PDF (verticale, orizzontale): i valori ammessi di documenti.template_documenti_versioni.page_orientation, legata per FK a codice_interno. Il codice e' la parola CSS che il render passa a @page. L'applicazione li legge soltanto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice_interno | character varying(40) | NO |  |
| codice | character varying(40) | NO |  |
| descrizione | character varying(255) | NO |  |
| etichetta_key | character varying(120) | NO |  |
| ordine | smallint | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_orientamenti_pagina_codice_interno_non_vuoto |  |
| CHECK | chk_orientamenti_pagina_codice_non_vuoto |  |
| CHECK | chk_orientamenti_pagina_descrizione_non_vuota |  |
| PRIMARY KEY | pk_orientamenti_pagina | id |
| UNIQUE | uq_orientamenti_pagina_codice | codice |
| UNIQUE | uq_orientamenti_pagina_codice_interno | codice_interno |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_orientamenti_pagina | `CREATE UNIQUE INDEX pk_orientamenti_pagina ON documenti.orientamenti_pagina USING btree (id)` |
| uq_orientamenti_pagina_codice | `CREATE UNIQUE INDEX uq_orientamenti_pagina_codice ON documenti.orientamenti_pagina USING btree (codice)` |
| uq_orientamenti_pagina_codice_interno | `CREATE UNIQUE INDEX uq_orientamenti_pagina_codice_interno ON documenti.orientamenti_pagina USING btree (codice_interno)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_orientamenti_pagina_a01_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_orientamenti_pagina_a01_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('forma')` |
| trg_orientamenti_pagina_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE')` |
| trg_orientamenti_pagina_a15_codice_maiuscolo_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_orientamenti_pagina_a15_codice_maiuscolo_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_codice_maiuscolo('giudizio')` |
| trg_orientamenti_pagina_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_orientamenti_pagina_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_orientamenti_pagina_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_orientamenti_pagina_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
