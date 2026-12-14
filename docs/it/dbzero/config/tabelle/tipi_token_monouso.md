{% include-markdown "it/dbzero/config/manual/tipi_token_monouso.md" %}
# 📚 Tabella `tipi_token_monouso`

> 📝 **Descrizione**
>
> I tipi di token monouso (config.token_monouso.tipo): ogni token ha un tipo di questo elenco. Per ogni tipo, le due domande che i verbi gli fanno: se e' il link dell'invito di una veste (invito) e se la richiesta di reset della password lo spegne (spento_dal_reset). Un tipo nasce con un changeSet; l'applicazione lo legge soltanto.

## 🗂️ Campi principali
| Colonna | Tipo | Nullable | Default |
|---------|------|----------|---------|
| id | bigint | NO |  |
| codice_interno | character varying(50) | NO |  |
| descrizione | character varying(255) | NO |  |
| invito | boolean | NO |  |
| spento_dal_reset | boolean | NO |  |
| data_insert | timestamp with time zone | NO | now() |
| user_insert | text | NO | CURRENT_USER |
| data_update | timestamp with time zone | NO | now() |
| user_update | text | NO | CURRENT_USER |
| tx_id | uuid | YES |  |

## 🔒 Vincoli
| Tipo | Nome | Colonne |
|------|------|---------|
| CHECK | chk_tipi_token_monouso_codice_interno_forma |  |
| CHECK | chk_tipi_token_monouso_descrizione_non_vuota |  |
| PRIMARY KEY | pk_tipi_token_monouso | id |
| UNIQUE | uq_tipi_token_monouso_codice_interno | codice_interno |

## 📑 Indici
| Nome | Definizione |
|------|-------------|
| pk_tipi_token_monouso | `CREATE UNIQUE INDEX pk_tipi_token_monouso ON config.tipi_token_monouso USING btree (id)` |
| uq_tipi_token_monouso_codice_interno | `CREATE UNIQUE INDEX uq_tipi_token_monouso_codice_interno ON config.tipi_token_monouso USING btree (codice_interno)` |

## 🚨 Trigger
| Nome | Timing | Evento | Azione |
|------|--------|--------|--------|
| trg_tipi_token_monouso_a03_lock_columns_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_lock_columns('codice_interno', 'E_CODICE_NON_MODIFICABILE')` |
| trg_tipi_token_monouso_audit_data_user_upd | BEFORE | INSERT | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_tipi_token_monouso_audit_data_user_upd | BEFORE | UPDATE | `EXECUTE FUNCTION script.trgfn_audit_data_user_generic()` |
| trg_tipi_token_monouso_gen_tx_id_ins_upd | BEFORE | INSERT | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |
| trg_tipi_token_monouso_gen_tx_id_ins_upd | BEFORE | UPDATE | `EXECUTE FUNCTION dbops.trgfn_tx_id_managed()` |

---
{% include-markdown "signature-core.md" %}
