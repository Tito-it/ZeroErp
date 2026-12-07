# 📚 Tabella `iscrizioni_provenienze`

> 📝 **Descrizione**
>
> Il freno delle domande d'iscrizione per provenienza: quante domande accettate sono arrivate da un indirizzo IP dentro la finestra (iscrizione_freno_finestra_minuti) e fino a quando quell'IP e' frenato. Il passo del freno e' quello del login (script.fn_login_freno_passo); i parametri sono dell'iscrizione (script.fn_iscrizione_parametri). Conta solo le domande che restano scritte: una domanda rifiutata annulla anche il conteggio, e i tentativi rifiutati li frena il backend. Scrive solo anagrafiche.fn_registra_iscrizione; all'app solo SELECT. Scade col framework CLEANUP.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| provenienza | inet | NO |  |
| domande | integer | NO | 0 |
| bloccato_fino_a | timestamp with time zone | YES |  |
| ultima_domanda_at | timestamp with time zone | NO |  |
| cleanup_at | timestamp with time zone | YES |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_iscrizioni_provenienze_domande |  |
| PRIMARY KEY | pk_iscrizioni_provenienze | id |
| UNIQUE | uq_iscrizioni_provenienze_provenienza | provenienza |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_iscrizioni_provenienze | `CREATE UNIQUE INDEX pk_iscrizioni_provenienze ON config.iscrizioni_provenienze USING btree (id)` |
| uq_iscrizioni_provenienze_provenienza | `CREATE UNIQUE INDEX uq_iscrizioni_provenienze_provenienza ON config.iscrizioni_provenienze USING btree (provenienza)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_iscrizioni_provenienze_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_iscrizioni_provenienze_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_iscrizioni_provenienze_m50_cleanup_at_ins | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_cleanup_at_alla_nascita()` |

---
{% include-markdown "signature-core.md" %}
