{% include-markdown "it/dbzero/shop/manual/fatture_mail_richieste.md" %}
# 📚 Tabella `fatture_mail_richieste`

> 📝 **Descrizione**
>
> Le richieste con cui un cliente, dall'area clienti, chiede di ricevere per mail una sua fattura: una riga per richiesta. La scrive il verbo del cliente shop.fn_fattura_chiedi_mail; la lavora il processo invia_conferme_negozio, che la legge da shop.fn_invio_lavoro (tipo FATTURA) e ne scrive l'esito coi verbi shop.fn_invio_bozza, shop.fn_invio_partito e shop.fn_invio_fallito. La mail allega la stampa che il cliente scaricherebbe (shop.fn_stampa_scaricabile): il processo non ne produce una. Le colonne dell'invio hanno i nomi e gli stati della conferma d'ordine sul carrello. Una fattura ha al piu' una richiesta da fare (uq_fatture_mail_richieste_da_fare); dopo un esito, anche fallito, il cliente ne puo' aprire un'altra. L'operatore la legge per le fatture che vede; il cliente legge lo stato dell'ultima richiesta da shop.fn_fatture e shop.fn_fattura, mai l'indirizzo a cui e' andata. Non ha storico: il fatto e' la mail nel registro della posta.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| fattura_id | bigint | NO |  |
| identita_digitale_id | bigint | YES |  |
| chiesta_at | timestamp with time zone | NO | now() |
| stato | character varying(20) | NO | 'DA_FARE'::character varying |
| email_id | bigint | YES |  |
| tentativi | integer | NO | 0 |
| ultimo_errore | text | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_fatture_mail_richieste_stato |  |
| CHECK | chk_fatture_mail_richieste_tentativi_non_neg |  |
| FOREIGN KEY | fk_fatture_mail_richieste_email | email_id |
| FOREIGN KEY | fk_fatture_mail_richieste_fattura | fattura_id |
| FOREIGN KEY | fk_fatture_mail_richieste_identita | identita_digitale_id |
| PRIMARY KEY | pk_fatture_mail_richieste | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_fatture_mail_richieste_email_id | `CREATE INDEX ix_fatture_mail_richieste_email_id ON shop.fatture_mail_richieste USING btree (email_id) WHERE (email_id IS NOT NULL)` |
| ix_fatture_mail_richieste_fattura_chiesta | `CREATE INDEX ix_fatture_mail_richieste_fattura_chiesta ON shop.fatture_mail_richieste USING btree (fattura_id, chiesta_at DESC, id DESC)` |
| ix_fatture_mail_richieste_identita_digitale_id | `CREATE INDEX ix_fatture_mail_richieste_identita_digitale_id ON shop.fatture_mail_richieste USING btree (identita_digitale_id) WHERE (identita_digitale_id IS NOT NULL)` |
| pk_fatture_mail_richieste | `CREATE UNIQUE INDEX pk_fatture_mail_richieste ON shop.fatture_mail_richieste USING btree (id)` |
| uq_fatture_mail_richieste_da_fare | `CREATE UNIQUE INDEX uq_fatture_mail_richieste_da_fare ON shop.fatture_mail_richieste USING btree (fattura_id) WHERE ((stato)::text = 'DA_FARE'::text)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_fatture_mail_richieste_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('fattura_id', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_fatture_mail_richieste_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_fatture_mail_richieste_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_fatture_mail_richieste_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_fatture_mail_richieste_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_fatture_mail_richieste_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_fatture_mail_richieste_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
