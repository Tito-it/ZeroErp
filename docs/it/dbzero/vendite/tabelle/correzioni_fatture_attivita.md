{% include-markdown "it/dbzero/vendite/manual/correzioni_fatture_attivita.md" %}
# 📚 Tabella `correzioni_fatture_attivita`

> 📝 **Descrizione**
>
> Le attivita' di commessa di una correzione: quelle che stavano sulla fattura quando e' stata aperta, e quelle che ci entrano alla chiusura (vendite.fn_correzione_riprendi_attivita). Finche' e' aperta restano riservate a quella fattura, con le altre dello stesso documento entro la competenza: vendite.vw_commesse_attivita_emittibilita le dice TRATTENUTA, e nessun altro lotto le prende.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| correzione_id | bigint | NO |  |
| commessa_attivita_id | bigint | NO |  |
| gruppo_key | text | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| FOREIGN KEY | fk_correzioni_fatture_attivita_commessa_attivita | commessa_attivita_id |
| FOREIGN KEY | fk_correzioni_fatture_attivita_correzione | correzione_id |
| PRIMARY KEY | pk_correzioni_fatture_attivita | id |
| UNIQUE | uq_correzioni_fatture_attivita_correzione_attivita | correzione_id, commessa_attivita_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_correzioni_fatture_attivita_commessa_attivita_id | `CREATE INDEX ix_correzioni_fatture_attivita_commessa_attivita_id ON vendite.correzioni_fatture_attivita USING btree (commessa_attivita_id)` |
| pk_correzioni_fatture_attivita | `CREATE UNIQUE INDEX pk_correzioni_fatture_attivita ON vendite.correzioni_fatture_attivita USING btree (id)` |
| uq_correzioni_fatture_attivita_correzione_attivita | `CREATE UNIQUE INDEX uq_correzioni_fatture_attivita_correzione_attivita ON vendite.correzioni_fatture_attivita USING btree (correzione_id, commessa_attivita_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_correzioni_fatture_attivita_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_correzioni_fatture_attivita_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_correzioni_fatture_attivita_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_correzioni_fatture_attivita_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_correzioni_fatture_attivita_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_correzioni_fatture_attivita_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
