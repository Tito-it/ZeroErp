{% include-markdown "it/dbzero/shop/manual/carrelli.md" %}
# 📚 Tabella `carrelli`

> 📝 **Descrizione**
>
> Il carrello del negozio dell'area clienti. E' del cliente, non della persona: uno aperto per cliente (uq_carrelli_cliente_aperto), comune a chi entra per lui. Non e' un documento: non ha numero e non porta l'azienda, che ricava dal conto del cliente. Quando il cliente lo conferma (shop.fn_carrello_conferma) nasce l'ordine, gia' confermato, e il carrello si chiude col suo ordine. Lo scrivono solo i verbi del negozio; l'operatore lo legge per le sue aziende, il cliente dalle funzioni del negozio. Non ha storico: e' un dato di lavoro, il fatto e' l'ordine.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| cliente_id | bigint | NO |  |
| stato | character varying(20) | NO | 'APERTO'::character varying |
| versione | integer | NO | 1 |
| consegna_indirizzo_id | bigint | YES |  |
| consegna_indirizzo_soggetto_id | bigint | YES |  |
| ordine_id | bigint | YES |  |
| confermato_at | timestamp with time zone | YES |  |
| conferma_stato | character varying(20) | YES |  |
| conferma_email_id | bigint | YES |  |
| conferma_tentativi | integer | NO | 0 |
| conferma_ultimo_errore | text | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_carrelli_conferma_stato |  |
| CHECK | chk_carrelli_conferma_tentativi_non_neg |  |
| CHECK | chk_carrelli_confermato_intero |  |
| CHECK | chk_carrelli_consegna_una_sola |  |
| CHECK | chk_carrelli_stato |  |
| CHECK | chk_carrelli_versione_pos |  |
| FOREIGN KEY | fk_carrelli_cliente | cliente_id |
| FOREIGN KEY | fk_carrelli_conferma_email | conferma_email_id |
| FOREIGN KEY | fk_carrelli_consegna_indirizzo | consegna_indirizzo_id |
| FOREIGN KEY | fk_carrelli_consegna_indirizzo_soggetto | consegna_indirizzo_soggetto_id |
| FOREIGN KEY | fk_carrelli_ordine | ordine_id |
| PRIMARY KEY | pk_carrelli | id |
| UNIQUE | uq_carrelli_ordine | ordine_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_carrelli_cliente_id | `CREATE INDEX ix_carrelli_cliente_id ON shop.carrelli USING btree (cliente_id, id)` |
| ix_carrelli_conferma_da_fare | `CREATE INDEX ix_carrelli_conferma_da_fare ON shop.carrelli USING btree (id) WHERE ((conferma_stato)::text = 'DA_FARE'::text)` |
| ix_carrelli_conferma_email_id | `CREATE INDEX ix_carrelli_conferma_email_id ON shop.carrelli USING btree (conferma_email_id) WHERE (conferma_email_id IS NOT NULL)` |
| ix_carrelli_consegna_indirizzo_id | `CREATE INDEX ix_carrelli_consegna_indirizzo_id ON shop.carrelli USING btree (consegna_indirizzo_id) WHERE (consegna_indirizzo_id IS NOT NULL)` |
| ix_carrelli_consegna_indirizzo_soggetto_id | `CREATE INDEX ix_carrelli_consegna_indirizzo_soggetto_id ON shop.carrelli USING btree (consegna_indirizzo_soggetto_id) WHERE (consegna_indirizzo_soggetto_id IS NOT NULL)` |
| pk_carrelli | `CREATE UNIQUE INDEX pk_carrelli ON shop.carrelli USING btree (id)` |
| uq_carrelli_cliente_aperto | `CREATE UNIQUE INDEX uq_carrelli_cliente_aperto ON shop.carrelli USING btree (cliente_id) WHERE ((stato)::text = 'APERTO'::text)` |
| uq_carrelli_ordine | `CREATE UNIQUE INDEX uq_carrelli_ordine ON shop.carrelli USING btree (ordine_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_carrelli_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('cliente_id', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_carrelli_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_carrelli_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_carrelli_a10_sorgente_in_uscita_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_sorgente_in_uscita()` |
| trg_carrelli_a15_versione_upd | BEFORE | UPDATE | `EXECUTE FUNCTION shop.trgfn_carrelli_versione()` |
| trg_carrelli_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_carrelli_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_carrelli_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_carrelli_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
