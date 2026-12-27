{% include-markdown "it/dbzero/pratiche/manual/richieste_amministratore.md" %}
# 📚 Tabella `richieste_amministratore`

> 📝 **Descrizione**
>
> La richiesta di un operatore fermato da un rifiuto che rimanda a un amministratore: una riga per pratica, con l'oggetto, il rifiuto e la modifica voluta. Chi ha chiesto, l'azienda e lo stato sono della pratica; la risposta e' l'esito e la nota del suo step. La legge chi ha chiesto e il SUPER_ADMIN; la scrivono solo i verbi pratiche.fn_invia_richiesta_amministratore e pratiche.fn_segna_letta_risposta_amministratore.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| pratica_id | bigint | NO |  |
| target_tipo | text | NO |  |
| target_chiave | text | NO |  |
| codice_rifiuto | text | NO |  |
| campo | text | YES |  |
| modifica_voluta | jsonb | NO | '{}'::jsonb |
| nota | text | YES |  |
| risposta_letta_il | timestamp with time zone | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_richieste_amministratore_codice_rifiuto |  |
| CHECK | chk_richieste_amministratore_modifica_voluta |  |
| CHECK | chk_richieste_amministratore_target_chiave |  |
| FOREIGN KEY | fk_richieste_amministratore_pratica | pratica_id |
| FOREIGN KEY | fk_richieste_amministratore_target_tipo | target_tipo |
| PRIMARY KEY | pk_richieste_amministratore | id |
| UNIQUE | uq_richieste_amministratore_pratica | pratica_id |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_richieste_amministratore | `CREATE UNIQUE INDEX pk_richieste_amministratore ON pratiche.richieste_amministratore USING btree (id)` |
| uq_richieste_amministratore_pratica | `CREATE UNIQUE INDEX uq_richieste_amministratore_pratica ON pratiche.richieste_amministratore USING btree (pratica_id)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_richieste_amministratore_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_richieste_amministratore_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_richieste_amministratore_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_richieste_amministratore_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_richieste_amministratore_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_richieste_amministratore_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
