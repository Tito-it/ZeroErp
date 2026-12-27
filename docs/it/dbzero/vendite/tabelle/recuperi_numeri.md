{% include-markdown "it/dbzero/vendite/manual/recuperi_numeri.md" %}
# 📚 Tabella `recuperi_numeri`

> 📝 **Descrizione**
>
> La traccia dei recuperi di numeri di fattura: una riga per ogni atto con cui la procedura di recupero ha liberato la coda di uno o piu' contatori. Dice da quale punto si e' partiti, chi l'ha fatto, perche', e com'erano i contatori prima e dopo. Sola aggiunta e senza scadenza: una riga non si modifica e non si cancella (E_RECUPERO_TRACCIA_IMMUTABILE). Le fatture liberate stanno in vendite.recuperi_numeri_fatture.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| emittente_soggetto_ruolo_id | bigint | NO |  |
| registro_id | bigint | NO |  |
| contatore_anno | smallint | NO |  |
| serie | character varying(8) | NO | ''::character varying |
| numero_da | bigint | NO |  |
| motivo | text | NO |  |
| auth_user_id | bigint | NO |  |
| contatori | jsonb | NO |  |
| avvisi | jsonb | NO | '[]'::jsonb |
| plafond_movimenti | jsonb | NO | '[]'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |
| dichiarata_nessuna_copia | boolean | NO | false |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_recuperi_numeri_avvisi_elenco |  |
| CHECK | chk_recuperi_numeri_contatore_anno |  |
| CHECK | chk_recuperi_numeri_contatori_elenco |  |
| CHECK | chk_recuperi_numeri_motivo_non_vuoto |  |
| CHECK | chk_recuperi_numeri_numero_da |  |
| CHECK | chk_recuperi_numeri_plafond_movimenti_elenco |  |
| FOREIGN KEY | fk_recuperi_numeri_auth_user | auth_user_id |
| FOREIGN KEY | fk_recuperi_numeri_emittente_sr | emittente_soggetto_ruolo_id |
| FOREIGN KEY | fk_recuperi_numeri_registro | registro_id |
| PRIMARY KEY | pk_recuperi_numeri | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_recuperi_numeri_registro | `CREATE INDEX ix_recuperi_numeri_registro ON vendite.recuperi_numeri USING btree (registro_id, contatore_anno, serie)` |
| pk_recuperi_numeri | `CREATE UNIQUE INDEX pk_recuperi_numeri ON vendite.recuperi_numeri USING btree (id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_recuperi_numeri_a03_append_only_upd_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_RECUPERO_TRACCIA_IMMUTABILE', 'id')` |
| trg_recuperi_numeri_a03_append_only_upd_dlt | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_RECUPERO_TRACCIA_IMMUTABILE', 'id')` |
| trg_recuperi_numeri_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_recuperi_numeri_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_recuperi_numeri_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_recuperi_numeri_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_recuperi_numeri_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_recuperi_numeri_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
