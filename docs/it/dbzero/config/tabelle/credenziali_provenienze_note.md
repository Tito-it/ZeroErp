{% include-markdown "it/dbzero/config/manual/credenziali_provenienze_note.md" %}
# 📚 Tabella `credenziali_provenienze_note`

> 📝 **Descrizione**
>
> Le provenienze da cui una credenziale è già entrata con successo: lì il login non applica l'attesa crescente, e resta il freno sulla coppia (config.credenziali_provenienze). Una riga per coppia, rinnovata a ogni accesso riuscito; scade a cleanup_at. La regola di chi è nota sta in script.fn_provenienza_nota. Il reset della password non la tocca. Scrive solo script.fn_registra_tentativo_login; all'app solo SELECT.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| credenziale_id | bigint | NO |  |
| provenienza | inet | NO |  |
| ultimo_accesso_at | timestamp with time zone | NO |  |
| cleanup_at | timestamp with time zone | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_credenziali_provenienze_note_credenziali | credenziale_id |
| PRIMARY KEY | pk_credenziali_provenienze_note | id |
| UNIQUE | uq_credenziali_provenienze_note_credenziale_provenienza | credenziale_id, provenienza |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_credenziali_provenienze_note | `CREATE UNIQUE INDEX pk_credenziali_provenienze_note ON config.credenziali_provenienze_note USING btree (id)` |
| uq_credenziali_provenienze_note_credenziale_provenienza | `CREATE UNIQUE INDEX uq_credenziali_provenienze_note_credenziale_provenienza ON config.credenziali_provenienze_note USING btree (credenziale_id, provenienza)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_credenziali_provenienze_note_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_credenziali_provenienze_note_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_credenziali_provenienze_note_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_credenziali_provenienze_note_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_credenziali_provenienze_note_m50_cleanup_at_ins | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_cleanup_at_alla_nascita()` |

---
{% include-markdown "signature-core.md" %}
