{% include-markdown "it/dbzero/script/manual/fn_colonne_fuori_confronto.md" %}
# ⚙️ Funzione `fn_colonne_fuori_confronto`

```sql
CREATE FUNCTION fn_colonne_fuori_confronto(p_tabella oid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_colonne_fuori_confronto(p_tabella oid)
 RETURNS text[]
 LANGUAGE sql
 STABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT (script.fn_colonne_tecniche() || ARRAY( SELECT (a.attname)::text AS attname
            FROM pg_attribute a
           WHERE ((a.attrelid = fn_colonne_fuori_confronto.p_tabella) AND (a.attnum > 0) AND (NOT a.attisdropped) AND (a.attgenerated <> ''::"char"))
           ORDER BY a.attnum));
END

COMMENT ON FUNCTION script.fn_colonne_fuori_confronto(p_tabella oid)
IS 'BB: le colonne di una tabella che restano fuori quando si confronta la riga di prima con quella nuova per decidere se è cambiata: le tecniche (script.fn_colonne_tecniche), che il database riscrive a ogni salvataggio, più le colonne generate della tabella. In un trigger BEFORE la riga nuova porta le generate ancora vuote, e sembrerebbero cambiare sempre; sono funzione delle altre colonne della riga, quindi lasciarle fuori non nasconde nessun cambio vero. La leggono i guard che confrontano la riga (si passa TG_RELID) e la sezione BEFORE dello storico. Una tabella che non esiste dà le sole tecniche. STABLE (legge il catalogo), SECURITY INVOKER, non solleva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
