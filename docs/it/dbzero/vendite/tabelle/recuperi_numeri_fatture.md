{% include-markdown "it/dbzero/vendite/manual/recuperi_numeri_fatture.md" %}
# 📚 Tabella `recuperi_numeri_fatture`

> 📝 **Descrizione**
>
> Le fatture liberate da un atto di recupero: una riga per fattura, col numero e la data che aveva. La fattura e il lotto sono nominati per id senza chiave esterna, di proposito: il lotto liberato torna in bozza e si rigenera, e la fattura puo' non esistere piu'; i valori copiati qui restano leggibili. Sola aggiunta e senza scadenza (E_RECUPERO_TRACCIA_IMMUTABILE).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| recupero_id | bigint | NO |  |
| fattura_id | bigint | NO |  |
| lotto_id | bigint | NO |  |
| registro_id | bigint | NO |  |
| contatore_anno | smallint | NO |  |
| anno | smallint | NO |  |
| serie | character varying(8) | NO | ''::character varying |
| numero | bigint | NO |  |
| data | date | NO |  |
| billing_account_id | bigint | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_recuperi_numeri_fatture_contatore_anno |  |
| CHECK | chk_recuperi_numeri_fatture_numero |  |
| FOREIGN KEY | fk_recuperi_numeri_fatture_ba | billing_account_id |
| FOREIGN KEY | fk_recuperi_numeri_fatture_recupero | recupero_id |
| FOREIGN KEY | fk_recuperi_numeri_fatture_registro | registro_id |
| PRIMARY KEY | pk_recuperi_numeri_fatture | id |
| UNIQUE | uq_recuperi_numeri_fatture_recupero_fattura | recupero_id, fattura_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_recuperi_numeri_fatture_fattura | `CREATE INDEX ix_recuperi_numeri_fatture_fattura ON vendite.recuperi_numeri_fatture USING btree (fattura_id)` |
| pk_recuperi_numeri_fatture | `CREATE UNIQUE INDEX pk_recuperi_numeri_fatture ON vendite.recuperi_numeri_fatture USING btree (id)` |
| uq_recuperi_numeri_fatture_recupero_fattura | `CREATE UNIQUE INDEX uq_recuperi_numeri_fatture_recupero_fattura ON vendite.recuperi_numeri_fatture USING btree (recupero_id, fattura_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_recuperi_numeri_fatture_a03_append_only_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_RECUPERO_TRACCIA_IMMUTABILE', 'recupero_id')` |
| trg_recuperi_numeri_fatture_a03_append_only_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_RECUPERO_TRACCIA_IMMUTABILE', 'recupero_id')` |
| trg_recuperi_numeri_fatture_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_recuperi_numeri_fatture_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_recuperi_numeri_fatture_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_recuperi_numeri_fatture_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_recuperi_numeri_fatture_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_recuperi_numeri_fatture_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
