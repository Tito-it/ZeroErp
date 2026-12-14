{% include-markdown "it/dbzero/anagrafiche/manual/emittenti_fiscali_porte.md" %}
# 📚 Tabella `emittenti_fiscali_porte`

> 📝 **Descrizione**
>
> Le porte delle aziende: gli indirizzi (un host, o un host piu' un percorso) da cui entrano i clienti di un'azienda, portale e negozio insieme. Un indirizzo e' di una sola azienda, acceso o spento; un'azienda ne puo' avere piu' d'uno, e uno e' la sua porta principale, da cui partono i link che non nascono da una richiesta (script.fn_url_porta_principale). Ogni porta ha l'indirizzo pubblico (url, quello dei link) e la chiave del confronto (indirizzo, che ne deriva). Il login sceglie le vesti CLIENTE dall'azienda della porta (script.fn_vesti_della_porta); la porta di un indirizzo la trova script.fn_porta_dell_indirizzo. La scrivono solo i verbi del super admin (anagrafiche.fn_crea_porta_emittente, anagrafiche.fn_modifica_porta_emittente); all'applicazione resta la lettura. Non si cancella: si spegne. Nessuna row level security: un indirizzo non e' un dato del cliente.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| emittente_soggetto_ruolo_id | bigint | NO |  |
| indirizzo | character varying(255) | NO |  |
| attivo | boolean | NO | true |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| url | character varying(300) | NO |  |
| principale | boolean | NO | false |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_emittenti_fiscali_porte_indirizzo_dall_url |  |
| CHECK | chk_emittenti_fiscali_porte_principale_accesa |  |
| CHECK | chk_emittenti_fiscali_porte_url_canonico |  |
| FOREIGN KEY | fk_emittenti_fiscali_porte_emittente | emittente_soggetto_ruolo_id |
| PRIMARY KEY | pk_emittenti_fiscali_porte | id |
| UNIQUE | uq_emittenti_fiscali_porte_id_emittente | id, emittente_soggetto_ruolo_id |
| UNIQUE | uq_emittenti_fiscali_porte_indirizzo | indirizzo |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_emittenti_fiscali_porte_emittente | `CREATE INDEX ix_emittenti_fiscali_porte_emittente ON anagrafiche.emittenti_fiscali_porte USING btree (emittente_soggetto_ruolo_id)` |
| ix_emittenti_fiscali_porte_emittente_principale | `CREATE UNIQUE INDEX ix_emittenti_fiscali_porte_emittente_principale ON anagrafiche.emittenti_fiscali_porte USING btree (emittente_soggetto_ruolo_id) WHERE principale` |
| pk_emittenti_fiscali_porte | `CREATE UNIQUE INDEX pk_emittenti_fiscali_porte ON anagrafiche.emittenti_fiscali_porte USING btree (id)` |
| uq_emittenti_fiscali_porte_id_emittente | `CREATE UNIQUE INDEX uq_emittenti_fiscali_porte_id_emittente ON anagrafiche.emittenti_fiscali_porte USING btree (id, emittente_soggetto_ruolo_id)` |
| uq_emittenti_fiscali_porte_indirizzo | `CREATE UNIQUE INDEX uq_emittenti_fiscali_porte_indirizzo ON anagrafiche.emittenti_fiscali_porte USING btree (indirizzo)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_emittenti_fiscali_porte_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('emittente_soggetto_ruolo_id', 'E_PORTA_AZIENDA_IMMUTABILE')` |
| trg_emittenti_fiscali_porte_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_emittenti_fiscali_porte_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_emittenti_fiscali_porte_a10_emittenti_fiscali_requir_a23a5c | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_emittenti_fiscali_porte_a10_emittenti_fiscali_requir_a23a5c | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'emittenti_fiscali', 'attivo', 'emittente_soggetto_ruolo_id', 'soggetto_ruolo_id')` |
| trg_emittenti_fiscali_porte_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_emittenti_fiscali_porte_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_emittenti_fiscali_porte_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_emittenti_fiscali_porte_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_emittenti_fiscali_porte_z90_storico_upd_dlt | AFTER | UPDATE | `EXECUTE FUNCTION script.trgfn_storico_generic('emittenti_fiscali_porte_id')` |
| trg_emittenti_fiscali_porte_z90_storico_upd_dlt | AFTER | DELETE | `EXECUTE FUNCTION script.trgfn_storico_generic('emittenti_fiscali_porte_id')` |

---
{% include-markdown "signature-core.md" %}
