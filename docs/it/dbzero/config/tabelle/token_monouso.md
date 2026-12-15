{% include-markdown "it/dbzero/config/manual/token_monouso.md" %}
# 📚 Tabella `token_monouso`

> 📝 **Descrizione**
>
> Il token monouso, in una sede sola: l'invito di una veste, il reset della password, la conferma di una domanda d'iscrizione. Si conserva solo l'hash (token_hash): il token in chiaro lo genera il backend e non passa per il database. Un token e' di una credenziale (auth_user_id) o di una domanda d'iscrizione (iscrizione_id), mai di tutte e due (chk_token_monouso_di_chi), e cade con chi lo possiede. Lo scrivono i verbi: anagrafiche.fn_emetti_invito_veste, anagrafiche.fn_emetti_reset_password, anagrafiche.fn_registra_iscrizione. Si legge senza consumarlo con config.fn_leggi_token e si consuma con config.fn_consuma_token (non usato, non scaduto, una volta sola), che chiamano i verbi del link: anagrafiche.fn_accetta_invito_veste, anagrafiche.fn_conferma_reset_password, anagrafiche.fn_conferma_iscrizione. Scade con cleanup_at, col framework CLEANUP. L'app non ha nessun privilegio sulla tabella, nemmeno la lettura: ci arriva solo dai verbi e da config.fn_invito_pendente_della_veste, SECURITY DEFINER.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| token_hash | character varying(128) | NO |  |
| tipo | character varying(50) | NO |  |
| auth_user_id | integer | YES |  |
| scadenza | timestamp with time zone | NO |  |
| utilizzato | boolean | NO | false |
| utilizzato_at | timestamp with time zone | YES |  |
| ip_utilizzo | inet | YES |  |
| meta | jsonb | NO | '{}'::jsonb |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| iscrizione_id | bigint | YES |  |
| identita_id | bigint | YES |  |
| cleanup_at | timestamp with time zone | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_token_monouso_di_chi |  |
| CHECK | chk_token_monouso_veste_con_credenziale |  |
| FOREIGN KEY | fk_config_token_monouso_auth_user | auth_user_id |
| FOREIGN KEY | fk_token_monouso_iscrizione | iscrizione_id |
| FOREIGN KEY | fk_token_monouso_tipi_token_monouso | tipo |
| FOREIGN KEY | fk_token_monouso_veste_della_credenziale | identita_id, auth_user_id |
| PRIMARY KEY | token_monouso_pkey | id |
| UNIQUE | uq_token_monouso_token_hash | token_hash |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| ix_token_monouso_identita_id | `CREATE INDEX ix_token_monouso_identita_id ON config.token_monouso USING btree (identita_id, auth_user_id) WHERE (identita_id IS NOT NULL)` |
| ix_token_monouso_iscrizione_id | `CREATE INDEX ix_token_monouso_iscrizione_id ON config.token_monouso USING btree (iscrizione_id) WHERE (iscrizione_id IS NOT NULL)` |
| ix_token_monouso_scadenza | `CREATE INDEX ix_token_monouso_scadenza ON config.token_monouso USING btree (scadenza)` |
| ix_token_monouso_tipo_user_utilizzato | `CREATE INDEX ix_token_monouso_tipo_user_utilizzato ON config.token_monouso USING btree (tipo, auth_user_id, utilizzato)` |
| token_monouso_pkey | `CREATE UNIQUE INDEX token_monouso_pkey ON config.token_monouso USING btree (id)` |
| uq_token_monouso_token_hash | `CREATE UNIQUE INDEX uq_token_monouso_token_hash ON config.token_monouso USING btree (token_hash)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_token_monouso_a09_padri_esistenti_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_token_monouso_a09_padri_esistenti_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_padri_esistenti()` |
| trg_token_monouso_m50_cleanup_at_ins | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_cleanup_at_alla_nascita()` |

---
{% include-markdown "signature-core.md" %}
