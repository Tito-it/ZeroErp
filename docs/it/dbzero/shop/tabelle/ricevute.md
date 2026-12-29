{% include-markdown "it/dbzero/shop/manual/ricevute.md" %}
# 📚 Tabella `ricevute`

> 📝 **Descrizione**
>
> Le ricevute: il documento fiscale del cliente privato che non chiede la fattura. Non passa dallo SDI, non ha righe, bozza né stato: una riga è una ricevuta già emessa. L'azienda che emette e la visibilità si ricavano dal conto (billing_account_id). Predisposta: nessuna funzione la scrive, e la row level security non ha policy di scrittura; la sola policy, in lettura, è della veste CLIENTE. Alla nascita il conto deve essere del canale SHOP (shop.trgfn_ricevute_guard_ba_canale) e il suo soggetto non da verificare (shop.trgfn_ricevute_guard_soggetto_da_verificare).

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| uid | uuid | NO | uuidv7() |
| numero | character varying(40) | NO |  |
| data_emissione | date | NO | script.fn_data_operativa() |
| soggetto_ruolo_id | bigint | NO |  |
| billing_account_id | bigint | NO |  |
| ordine_shop_id | bigint | YES |  |
| totale_lordo | numeric(15,2) | NO |  |
| totale_iva | numeric(15,2) | NO | 0 |
| pagamento_metodo | character varying(40) | NO |  |
| pagamento_esito | character varying(20) | NO | 'PENDING'::character varying |
| canale_origine | config.canale_origine | NO | 'SHOP'::config.canale_origine |
| meta | jsonb | NO | '{}'::jsonb |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| id | bigint | NO |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_ricevute_totale_iva_finito |  |
| CHECK | chk_ricevute_totale_lordo_finito |  |
| CHECK | chk_shop_ricevute_canale_shop |  |
| CHECK | chk_shop_ricevute_pagamento_esito |  |
| CHECK | chk_shop_ricevute_totali_non_neg |  |
| CHECK | ricevute_id_not_null1 |  |
| FOREIGN KEY | fk_shop_ricevute_billing_account | billing_account_id |
| FOREIGN KEY | fk_shop_ricevute_ordini | ordine_shop_id |
| FOREIGN KEY | fk_shop_ricevute_soggetti_ruoli | soggetto_ruolo_id |
| PRIMARY KEY | pk_shop_ricevute | id |
| UNIQUE | uq_shop_ricevute_numero | numero |
| UNIQUE | uq_shop_ricevute_uid | uid |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_shop_ricevute | `CREATE UNIQUE INDEX pk_shop_ricevute ON shop.ricevute USING btree (id)` |
| uq_shop_ricevute_numero | `CREATE UNIQUE INDEX uq_shop_ricevute_numero ON shop.ricevute USING btree (numero)` |
| uq_shop_ricevute_uid | `CREATE UNIQUE INDEX uq_shop_ricevute_uid ON shop.ricevute USING btree (uid)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_ricevute_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_ricevute_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_ricevute_a10_guard_ba_canale_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION shop.trgfn_ricevute_guard_ba_canale()` |
| trg_ricevute_a10_guard_ba_canale_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION shop.trgfn_ricevute_guard_ba_canale()` |
| trg_ricevute_a10_guard_soggetto_da_verificare_ins | BEFORE | INSERT | `EXECUTE FUNCTION shop.trgfn_ricevute_guard_soggetto_da_verificare()` |
| trg_ricevute_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_ricevute_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_ricevute_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_ricevute_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_ricevute_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('ricevute_id')` |
| trg_ricevute_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('ricevute_id')` |
| trg_shop_ricevute_a10_sorgente_in_uscita_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_sorgente_in_uscita()` |

---
{% include-markdown "signature-core.md" %}
