{% include-markdown "it/dbzero/shop/manual/consegne_abituali.md" %}
# 📚 Tabella `consegne_abituali`

> 📝 **Descrizione**
>
> La consegna abituale che un cliente ha scelto per una sua fornitura, nel negozio dell'area clienti: un riferimento a un indirizzo che ha gia' in anagrafica, al piu' uno per cliente (uq_consegne_abituali_cliente). Non e' un indirizzo e non cambia l'anagrafica: vale per i soli carrelli del negozio, che nascono con questa consegna gia' scelta (shop.fn_carrello_aperto_blocca). Un ordine scritto da un operatore continua a risolvere la consegna dall'anagrafica. Senza una riga, o se l'indirizzo scelto non e' piu' fra quelli ammessi, la consegna abituale e' quella dell'anagrafica (shop.fn_consegna_abituale). La scrive solo shop.fn_consegna_abituale_scegli; l'operatore la legge per i clienti che vede, il cliente da shop.fn_forniture. Non ha storico: e' una preferenza, il fatto e' l'indirizzo sull'ordine.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| cliente_id | bigint | NO |  |
| indirizzo_id | bigint | YES |  |
| indirizzo_soggetto_id | bigint | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_consegne_abituali_un_indirizzo |  |
| FOREIGN KEY | fk_consegne_abituali_cliente | cliente_id |
| FOREIGN KEY | fk_consegne_abituali_indirizzo | indirizzo_id |
| FOREIGN KEY | fk_consegne_abituali_indirizzo_soggetto | indirizzo_soggetto_id |
| PRIMARY KEY | pk_consegne_abituali | id |
| UNIQUE | uq_consegne_abituali_cliente | cliente_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_consegne_abituali_indirizzo_id | `CREATE INDEX ix_consegne_abituali_indirizzo_id ON shop.consegne_abituali USING btree (indirizzo_id) WHERE (indirizzo_id IS NOT NULL)` |
| ix_consegne_abituali_indirizzo_soggetto_id | `CREATE INDEX ix_consegne_abituali_indirizzo_soggetto_id ON shop.consegne_abituali USING btree (indirizzo_soggetto_id) WHERE (indirizzo_soggetto_id IS NOT NULL)` |
| pk_consegne_abituali | `CREATE UNIQUE INDEX pk_consegne_abituali ON shop.consegne_abituali USING btree (id)` |
| uq_consegne_abituali_cliente | `CREATE UNIQUE INDEX uq_consegne_abituali_cliente ON shop.consegne_abituali USING btree (cliente_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_consegne_abituali_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_consegne_abituali_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_consegne_abituali_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_consegne_abituali_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_consegne_abituali_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_consegne_abituali_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
