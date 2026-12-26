{% include-markdown "it/dbzero/config/manual/email_formati_ammessi.md" %}
# 📚 Tabella `email_formati_ammessi`

> 📝 **Descrizione**
>
> I formati di file che una mail ammette come allegato, qualunque sia l'origine dell'allegato: un allegato nasce solo se il suo tipo MIME e' quello di un formato elencato qui. Il backend legge da qui la lista da controllare sui byte. Un formato entra o esce con un changeSet; l'applicazione legge soltanto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| formato_file_id | bigint | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_email_formati_ammessi_formato | formato_file_id |
| PRIMARY KEY | pk_email_formati_ammessi | id |
| UNIQUE | uq_email_formati_ammessi_formato | formato_file_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_email_formati_ammessi | `CREATE UNIQUE INDEX pk_email_formati_ammessi ON config.email_formati_ammessi USING btree (id)` |
| uq_email_formati_ammessi_formato | `CREATE UNIQUE INDEX uq_email_formati_ammessi_formato ON config.email_formati_ammessi USING btree (formato_file_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_email_formati_ammessi_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_email_formati_ammessi_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_email_formati_ammessi_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_email_formati_ammessi_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_email_formati_ammessi_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_email_formati_ammessi_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
