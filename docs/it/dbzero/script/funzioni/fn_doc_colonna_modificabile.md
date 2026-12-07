{% include-markdown "it/dbzero/script/manual/fn_doc_colonna_modificabile.md" %}
# ⚙️ Funzione `fn_doc_colonna_modificabile`

```sql
CREATE FUNCTION fn_doc_colonna_modificabile(p_tabella regclass, p_colonna name, p_stato text, p_id text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_doc_colonna_modificabile(p_tabella regclass, p_colonna name, p_stato text, p_id text)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT ((NOT ((p_colonna)::text = ANY (dbops.fn_lucchetto_colonne(p_tabella, p_id)))) AND (NOT (EXISTS ( SELECT 1
            FROM script.fn_doc_lock_montaggi(fn_doc_colonna_modificabile.p_tabella) m(trigger_nome, regola)
           WHERE (script.fn_doc_lock_colonna_bloccata(m.regola, fn_doc_colonna_modificabile.p_stato, ARRAY[(fn_doc_colonna_modificabile.p_colonna)::text]) IS NOT NULL)))));
END

COMMENT ON FUNCTION script.fn_doc_colonna_modificabile(p_tabella regclass, p_colonna name, p_stato text, p_id text)
IS 'Check generica: con il documento in p_stato (codice_interno; per un nipote a livello RIGA lo stato della testata), un UPDATE che cambia SOLO p_colonna sulla riga p_id passa i blocchi di p_tabella? false se la colonna e'' nel lucchetto di colonna della riga (dbops.fn_lucchetto_colonne: il lucchetto vivo della tabella, codice_interno compreso, e le regole condizionali attive che valgono per la riga) o se un montaggio «si tocca solo in bozza» la ferma in p_stato (script.fn_doc_lock_montaggi, decisione di script.fn_doc_lock_colonna_bloccata); true altrimenti, e una tabella senza blocchi risponde true, come il database. p_id NULL e'' la domanda sullo stato, senza una riga: una regola condizionale attiva sulla colonna la conta come bloccata. Nessuna regola scritta qui: la capability specchia i trigger. La usa script.fn_check_ordine_data_consegna_confermata (la promessa di consegna dopo la conferma).';
```

</div>

---
{% include-markdown "signature-core.md" %}
