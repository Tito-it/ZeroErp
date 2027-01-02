{% include-markdown "it/dbzero/vendite/manual/correzioni_fatture.md" %}
# 📚 Tabella `correzioni_fatture`

> 📝 **Descrizione**
>
> Le correzioni di fatture numerate, che tengono numero e data: una riga per atto. Si apre con vendite.fn_apri_correzione_fattura, che svuota la fattura e la porta in bozza col suo numero, e si chiude con vendite.fn_chiudi_correzione_fattura. Finche' chiusa_il e' vuoto la correzione e' aperta, e una fattura ne ha al piu' una. Una riga cambia una volta sola, alla chiusura, e non si cancella (E_CORREZIONE_TRACCIA_IMMUTABILE).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| emittente_soggetto_ruolo_id | bigint | NO |  |
| fattura_id | bigint | NO |  |
| lotto_id | bigint | NO |  |
| competenza_mese | date | NO |  |
| anno | smallint | NO |  |
| serie | character varying(8) | NO | ''::character varying |
| numero | bigint | NO |  |
| motivo | text | NO |  |
| auth_user_id | bigint | NO |  |
| contenuto_prima | jsonb | NO |  |
| plafond_movimenti | jsonb | NO | '[]'::jsonb |
| aperta_il | timestamp with time zone | NO | now() |
| chiusa_il | timestamp with time zone | YES |  |
| chiusa_da_auth_user_id | bigint | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_correzioni_fatture_chiusura_intera |  |
| CHECK | chk_correzioni_fatture_contenuto_oggetto |  |
| CHECK | chk_correzioni_fatture_motivo_non_vuoto |  |
| CHECK | chk_correzioni_fatture_numero |  |
| CHECK | chk_correzioni_fatture_plafond_elenco |  |
| FOREIGN KEY | fk_correzioni_fatture_auth_user | auth_user_id |
| FOREIGN KEY | fk_correzioni_fatture_chiusa_da_auth_user | chiusa_da_auth_user_id |
| FOREIGN KEY | fk_correzioni_fatture_emittente_sr | emittente_soggetto_ruolo_id |
| PRIMARY KEY | pk_correzioni_fatture | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_correzioni_fatture_fattura | `CREATE INDEX ix_correzioni_fatture_fattura ON vendite.correzioni_fatture USING btree (fattura_id, id)` |
| pk_correzioni_fatture | `CREATE UNIQUE INDEX pk_correzioni_fatture ON vendite.correzioni_fatture USING btree (id)` |
| uq_correzioni_fatture_aperta | `CREATE UNIQUE INDEX uq_correzioni_fatture_aperta ON vendite.correzioni_fatture USING btree (fattura_id) WHERE (chiusa_il IS NULL)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_correzioni_fatture_a03_append_only_dlt | BEFORE | DELETE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_CORREZIONE_TRACCIA_IMMUTABILE', 'id')` |
| trg_correzioni_fatture_a03_sola_chiusura_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_prevent_modification_generic('E_CORREZIONE_TRACCIA_IMMUTABILE', 'id')` |
| trg_correzioni_fatture_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_correzioni_fatture_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_correzioni_fatture_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_correzioni_fatture_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_correzioni_fatture_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_correzioni_fatture_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
