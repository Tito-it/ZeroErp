{% include-markdown "it/dbzero/anagrafiche/manual/iscrizioni.md" %}
# 📚 Tabella `iscrizioni`

> 📝 **Descrizione**
>
> Le domande d'iscrizione: chi si iscrive da se' su una porta lascia una domanda, e soggetto, cliente, credenziale e veste nascono alla conferma. Una domanda porta la porta e la sua azienda, l'utility gestita da quell'azienda, l'email, la natura, lo stato e l'identificativo dichiarati, gli altri dati coi nomi degli argomenti di anagrafiche.fn_crea_soggetto_pf / _pg, e l'esito. Stati: IN_ATTESA, poi CONFERMATA, RICHIESTA (all'operatore) o RIFIUTATA; RICHIESTA, poi CONFERMATA o RIFIUTATA. Una domanda IN_ATTESA per porta, email e identificativo (uq_iscrizioni_in_attesa). Scade col framework CLEANUP (cleanup_at, regola CLEANUP_AT della tabella con base esito_at): la domanda in attesa col suo token, la confermata e la rifiutata dopo il termine della regola, quella in richiesta mai. La scrivono solo i verbi; l'applicazione legge, e l'operatore vede le domande delle aziende del suo perimetro (row level security). Dato di lavoro: fuori dallo storico.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| porta_id | bigint | NO |  |
| emittente_soggetto_ruolo_id | bigint | NO |  |
| utility_id | integer | NO |  |
| email | character varying(254) | NO |  |
| tipo_soggetto_dettaglio_id | bigint | NO |  |
| stato_id | integer | NO |  |
| codice_fiscale | text | YES |  |
| partita_iva | text | YES |  |
| cognome | text | YES |  |
| nome | text | YES |  |
| sesso | character varying(1) | YES |  |
| data_nascita | date | YES |  |
| comune_nascita_id | integer | YES |  |
| ragione_sociale | text | YES |  |
| referente | text | YES |  |
| forma_giuridica_id | bigint | YES |  |
| provincia_rea_id | integer | YES |  |
| iscrizione_rea | character varying(30) | YES |  |
| capitale_sociale | numeric(15,2) | YES |  |
| socio_unico | anagrafiche.socio_unico_enum | YES |  |
| liquidazione | anagrafiche.liquidazione_enum | YES |  |
| destinatario_fe | character varying(1) | YES |  |
| pec_fatturazione | character varying(100) | YES |  |
| codice_sdi | character varying(7) | YES |  |
| data_costituzione | date | YES |  |
| stato | character varying(20) | NO | 'IN_ATTESA'::character varying |
| soggetto_id | uuid | YES |  |
| cliente_id | bigint | YES |  |
| esito_at | timestamp with time zone | YES |  |
| esito_da_user_id | integer | YES |  |
| motivo | text | YES |  |
| cleanup_at | timestamp with time zone | YES |  |
| tx_id | uuid | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| indirizzi | jsonb | NO | '[]'::jsonb |
| motivo_rifiuto | text | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_iscrizioni_capitale_sociale_finito |  |
| CHECK | chk_iscrizioni_confermata_soggetto |  |
| CHECK | chk_iscrizioni_email_forma |  |
| CHECK | chk_iscrizioni_esito_chi |  |
| CHECK | chk_iscrizioni_esito_decisa |  |
| CHECK | chk_iscrizioni_identificativo_forma |  |
| CHECK | chk_iscrizioni_identificativo_presente |  |
| CHECK | chk_iscrizioni_indirizzi_elenco |  |
| CHECK | chk_iscrizioni_motivo |  |
| CHECK | chk_iscrizioni_motivo_codice |  |
| CHECK | chk_iscrizioni_motivo_rifiuto_testo |  |
| CHECK | chk_iscrizioni_scadenza |  |
| CHECK | chk_iscrizioni_stato |  |
| FOREIGN KEY | fk_iscrizioni_cliente | cliente_id |
| FOREIGN KEY | fk_iscrizioni_comune_nascita | comune_nascita_id |
| FOREIGN KEY | fk_iscrizioni_esito_da_auth_user | esito_da_user_id |
| FOREIGN KEY | fk_iscrizioni_forma_giuridica | forma_giuridica_id |
| FOREIGN KEY | fk_iscrizioni_porta_dell_azienda | porta_id, emittente_soggetto_ruolo_id |
| FOREIGN KEY | fk_iscrizioni_provincia_rea | provincia_rea_id |
| FOREIGN KEY | fk_iscrizioni_soggetto | soggetto_id |
| FOREIGN KEY | fk_iscrizioni_stato | stato_id |
| FOREIGN KEY | fk_iscrizioni_tipo_soggetto_dettaglio | tipo_soggetto_dettaglio_id |
| FOREIGN KEY | fk_iscrizioni_utility_dell_azienda | emittente_soggetto_ruolo_id, utility_id |
| PRIMARY KEY | pk_iscrizioni | id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_iscrizioni_emittente_stato | `CREATE INDEX ix_iscrizioni_emittente_stato ON anagrafiche.iscrizioni USING btree (emittente_soggetto_ruolo_id, stato)` |
| pk_iscrizioni | `CREATE UNIQUE INDEX pk_iscrizioni ON anagrafiche.iscrizioni USING btree (id)` |
| uq_iscrizioni_in_attesa | `CREATE UNIQUE INDEX uq_iscrizioni_in_attesa ON anagrafiche.iscrizioni USING btree (porta_id, email, stato_id, codice_fiscale, partita_iva) NULLS NOT DISTINCT WHERE ((stato)::text = 'IN_ATTESA'::text)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_iscrizioni_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_iscrizioni_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_iscrizioni_a10_forme_giuridiche_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'forme_giuridiche', 'attivo', 'forma_giuridica_id', 'id')` |
| trg_iscrizioni_a10_forme_giuridiche_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('config', 'forme_giuridiche', 'attivo', 'forma_giuridica_id', 'id')` |
| trg_iscrizioni_a10_soggetti_require_attivo_ins_upd | AFTER | UPDATE | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'soggetti', 'attivo', 'soggetto_id', 'id')` |
| trg_iscrizioni_a10_soggetti_require_attivo_ins_upd | AFTER | INSERT | `EXECUTE FUNCTION dbops.trgfn_child_requires_active_parent('anagrafiche', 'soggetti', 'attivo', 'soggetto_id', 'id')` |
| trg_iscrizioni_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_iscrizioni_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_iscrizioni_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_iscrizioni_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
