{% include-markdown "it/dbzero/shop/manual/carrelli_righe.md" %}
# 📚 Tabella `carrelli_righe`

> 📝 **Descrizione**
>
> Le righe di un carrello: una per articolo, con l'unita' e la quantita' scelte dal cliente. La riga non fotografa il prezzo, che si ricalcola a ogni lettura. Porta la richiesta del prezzo per l'articolo che non ne ha uno: chiesta dal cliente, poi risposta da un operatore (un prezzo con una scadenza) oppure rifiutata (con un motivo). Dalla richiesta in poi quantita' e unita' sono ferme, perche' l'operatore risponde per quelle: la riga si toglie e si richiede. Lo stato della riga non e' una colonna: lo calcola shop.fn_carrello_righe_calcolate a ogni lettura. La scrivono solo i verbi del negozio.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| carrello_id | bigint | NO |  |
| articolo_id | uuid | NO |  |
| uom_id | bigint | NO |  |
| quantita | numeric(18,6) | NO |  |
| prezzo_chiesto_at | timestamp with time zone | YES |  |
| risposta_prezzo | numeric(18,6) | YES |  |
| risposta_valida_fino | date | YES |  |
| risposta_at | timestamp with time zone | YES |  |
| rifiuto_motivo | text | YES |  |
| rifiuto_at | timestamp with time zone | YES |  |
| risposta_da_auth_user_id | integer | YES |  |
| avviso_stato | character varying(20) | YES |  |
| avviso_email_id | bigint | YES |  |
| avviso_tentativi | integer | NO | 0 |
| avviso_ultimo_errore | text | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_carrelli_righe_avviso_con_esito |  |
| CHECK | chk_carrelli_righe_avviso_stato |  |
| CHECK | chk_carrelli_righe_avviso_tentativi_non_neg |  |
| CHECK | chk_carrelli_righe_esito_con_autore |  |
| CHECK | chk_carrelli_righe_esito_dopo_richiesta |  |
| CHECK | chk_carrelli_righe_quantita_finito |  |
| CHECK | chk_carrelli_righe_quantita_pos |  |
| CHECK | chk_carrelli_righe_rifiuto_intero |  |
| CHECK | chk_carrelli_righe_rifiuto_motivo_non_vuoto |  |
| CHECK | chk_carrelli_righe_risposta_intera |  |
| CHECK | chk_carrelli_righe_risposta_o_rifiuto |  |
| CHECK | chk_carrelli_righe_risposta_prezzo_finito |  |
| CHECK | chk_carrelli_righe_risposta_prezzo_pos |  |
| FOREIGN KEY | fk_carrelli_righe_articolo | articolo_id |
| FOREIGN KEY | fk_carrelli_righe_avviso_email | avviso_email_id |
| FOREIGN KEY | fk_carrelli_righe_carrello | carrello_id |
| FOREIGN KEY | fk_carrelli_righe_risposta_da_auth_user | risposta_da_auth_user_id |
| FOREIGN KEY | fk_carrelli_righe_uom | uom_id |
| PRIMARY KEY | pk_carrelli_righe | id |
| UNIQUE | uq_carrelli_righe_carrello_articolo | carrello_id, articolo_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_carrelli_righe_articolo_id | `CREATE INDEX ix_carrelli_righe_articolo_id ON shop.carrelli_righe USING btree (articolo_id)` |
| ix_carrelli_righe_avviso_da_fare | `CREATE INDEX ix_carrelli_righe_avviso_da_fare ON shop.carrelli_righe USING btree (id) WHERE ((avviso_stato)::text = 'DA_FARE'::text)` |
| ix_carrelli_righe_avviso_email_id | `CREATE INDEX ix_carrelli_righe_avviso_email_id ON shop.carrelli_righe USING btree (avviso_email_id) WHERE (avviso_email_id IS NOT NULL)` |
| ix_carrelli_righe_richiesta_aperta | `CREATE INDEX ix_carrelli_righe_richiesta_aperta ON shop.carrelli_righe USING btree (prezzo_chiesto_at) WHERE ((prezzo_chiesto_at IS NOT NULL) AND (risposta_at IS NULL) AND (rifiuto_at IS NULL))` |
| pk_carrelli_righe | `CREATE UNIQUE INDEX pk_carrelli_righe ON shop.carrelli_righe USING btree (id)` |
| uq_carrelli_righe_carrello_articolo | `CREATE UNIQUE INDEX uq_carrelli_righe_carrello_articolo ON shop.carrelli_righe USING btree (carrello_id, articolo_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_carrelli_righe_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('articolo_id', 'E_COLONNA_NON_MODIFICABILE', 'carrello_id', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_carrelli_righe_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_carrelli_righe_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_carrelli_righe_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_carrelli_righe_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_carrelli_righe_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_carrelli_righe_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_carrelli_righe_z10_versione_ins_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION shop.trgfn_carrelli_righe_versione()` |
| trg_carrelli_righe_z10_versione_ins_upd_dlt | AFTER | INSERT | `EXECUTE FUNCTION shop.trgfn_carrelli_righe_versione()` |
| trg_carrelli_righe_z10_versione_ins_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION shop.trgfn_carrelli_righe_versione()` |

---
{% include-markdown "signature-core.md" %}
