{% include-markdown "it/dbzero/script/manual/fn_doc_colonna_modificabile.md" %}
# ⚙️ Funzione `fn_doc_colonna_modificabile`

```sql
CREATE FUNCTION fn_doc_colonna_modificabile(p_tabella regclass, p_colonna name, p_stato text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_doc_colonna_modificabile(p_tabella regclass, p_colonna name, p_stato text)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT ((NOT (EXISTS ( SELECT 1
            FROM ((dbops.vw_non_editable_fields f
              JOIN pg_namespace n ON (((n.nspname)::text = f.target_schema)))
              JOIN pg_class c ON (((c.relnamespace = n.oid) AND ((c.relname)::text = f.target_table))))
           WHERE ((c.oid = (fn_doc_colonna_modificabile.p_tabella)::oid) AND (f.column_name = (fn_doc_colonna_modificabile.p_colonna)::text))))) AND (NOT (EXISTS ( SELECT 1
            FROM script.fn_doc_lock_montaggi(fn_doc_colonna_modificabile.p_tabella) m(trigger_nome, regola)
           WHERE (script.fn_doc_lock_colonna_bloccata(m.regola, fn_doc_colonna_modificabile.p_stato, ARRAY[(fn_doc_colonna_modificabile.p_colonna)::text]) IS NOT NULL)))));
END

COMMENT ON FUNCTION script.fn_doc_colonna_modificabile(p_tabella regclass, p_colonna name, p_stato text)
IS 'Check generica: con il documento in p_stato (codice_interno; per un nipote a livello RIGA lo stato della testata), un UPDATE che cambia SOLO p_colonna passa i blocchi di p_tabella? false se la colonna e'' nel lucchetto di colonna vivo della tabella (dbops.vw_non_editable_fields, ferma in ogni stato, codice_interno compreso) o se un montaggio «si tocca solo in bozza» la ferma in p_stato (script.fn_doc_lock_montaggi, decisione di script.fn_doc_lock_colonna_bloccata); true altrimenti, e una tabella senza blocchi risponde true, come il database. Nessuna regola scritta qui: la capability specchia i trigger. La usa script.fn_check_ordine_data_consegna_confermata (la promessa di consegna dopo la conferma).';
```

</div>

---
{% include-markdown "signature-core.md" %}
