{% include-markdown "it/dbzero/pratiche/manual/eventi_agenda.md" %}
# 📚 Tabella `eventi_agenda`

> 📝 **Descrizione**
>
> Gli eventi descrittivi dell'agenda di un operatore: un appuntamento, un promemoria, un'assenza. Una riga per evento, anche se si ripete: le occorrenze le calcola pratiche.fn_evento_occorrenze e le rende pratiche.fn_agenda_eventi. Non e' un'attivita': non ha una scadenza ne' uno stato. Lo legge chi l'ha creato e, se la visibilita' e' REPARTO, chi sta nel suo reparto o in un sotto-reparto, nella stessa azienda; un evento PERSONALE non lo legge nessun altro, nemmeno il SUPER_ADMIN. Lo scrivono solo pratiche.fn_salva_evento_agenda, pratiche.fn_salta_data_evento_agenda e pratiche.fn_elimina_evento_agenda, a nome di chi l'ha creato. Non ha storico.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| uid | uuid | NO | gen_random_uuid() |
| proprietario_auth_user_id | integer | NO |  |
| titolo | text | NO |  |
| note | text | YES |  |
| visibilita | text | NO |  |
| emittente_soggetto_ruolo_id | bigint | YES |  |
| unita_organizzativa_id | integer | YES |  |
| inizio | timestamp with time zone | YES |  |
| fine | timestamp with time zone | YES |  |
| fuso | text | YES |  |
| giorno_dal | date | YES |  |
| giorno_al | date | YES |  |
| ripeti_unita | text | YES |  |
| ripeti_ogni | integer | YES |  |
| ripeti_giorni | integer[] | YES |  |
| ripeti_fino_al | date | YES |  |
| date_saltate | date[] | NO | '{}'::date[] |
| billing_account_id | bigint | YES |  |
| pratica_id | bigint | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_eventi_agenda_azienda |  |
| CHECK | chk_eventi_agenda_collegato |  |
| CHECK | chk_eventi_agenda_date_rappresentabili |  |
| CHECK | chk_eventi_agenda_durata |  |
| CHECK | chk_eventi_agenda_ordine |  |
| CHECK | chk_eventi_agenda_reparto |  |
| CHECK | chk_eventi_agenda_ricorrenza |  |
| CHECK | chk_eventi_agenda_ricorrenza_durata |  |
| CHECK | chk_eventi_agenda_titolo |  |
| CHECK | chk_eventi_agenda_visibilita |  |
| FOREIGN KEY | fk_eventi_agenda_billing_account | billing_account_id |
| FOREIGN KEY | fk_eventi_agenda_emittente_sr | emittente_soggetto_ruolo_id |
| FOREIGN KEY | fk_eventi_agenda_pratica | pratica_id |
| FOREIGN KEY | fk_eventi_agenda_proprietario_auth_user | proprietario_auth_user_id |
| FOREIGN KEY | fk_eventi_agenda_unita_organizzativa | unita_organizzativa_id |
| PRIMARY KEY | pk_eventi_agenda | id |
| UNIQUE | uq_eventi_agenda_uid | uid |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_eventi_agenda_pratica_id | `CREATE INDEX ix_eventi_agenda_pratica_id ON pratiche.eventi_agenda USING btree (pratica_id) WHERE (pratica_id IS NOT NULL)` |
| ix_eventi_agenda_proprietario | `CREATE INDEX ix_eventi_agenda_proprietario ON pratiche.eventi_agenda USING btree (proprietario_auth_user_id)` |
| ix_eventi_agenda_unita_organizzativa_id | `CREATE INDEX ix_eventi_agenda_unita_organizzativa_id ON pratiche.eventi_agenda USING btree (unita_organizzativa_id) WHERE (unita_organizzativa_id IS NOT NULL)` |
| pk_eventi_agenda | `CREATE UNIQUE INDEX pk_eventi_agenda ON pratiche.eventi_agenda USING btree (id)` |
| uq_eventi_agenda_uid | `CREATE UNIQUE INDEX uq_eventi_agenda_uid ON pratiche.eventi_agenda USING btree (uid)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_eventi_agenda_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('proprietario_auth_user_id', 'E_COLONNA_NON_MODIFICABILE', 'uid', 'E_COLONNA_NON_MODIFICABILE')` |
| trg_eventi_agenda_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_eventi_agenda_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_eventi_agenda_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_eventi_agenda_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_eventi_agenda_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_eventi_agenda_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
