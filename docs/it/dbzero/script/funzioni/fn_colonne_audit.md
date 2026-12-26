{% include-markdown "it/dbzero/script/manual/fn_colonne_audit.md" %}
# ⚙️ Funzione `fn_colonne_audit`

```sql
CREATE FUNCTION fn_colonne_audit()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_colonne_audit()
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT (script.fn_colonne_tecniche() || ARRAY['data_insert'::text, 'user_insert'::text]);
END

COMMENT ON FUNCTION script.fn_colonne_audit()
IS 'BB: le colonne di audit, che il database scrive e l''utente mai: le tecniche di script.fn_colonne_tecniche più data_insert e user_insert. Chi elenca le colonne che un''interfaccia, un verbo o un seed possono scrivere le esclude, e vi aggiunge le proprie (id, meta, ...). Non serve a decidere se una riga è cambiata: per quello le colonne sono le tecniche. IMMUTABLE, non legge tabelle, non solleva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
