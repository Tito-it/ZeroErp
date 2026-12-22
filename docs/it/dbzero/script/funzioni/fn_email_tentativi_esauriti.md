{% include-markdown "it/dbzero/script/manual/fn_email_tentativi_esauriti.md" %}
# ⚙️ Funzione `fn_email_tentativi_esauriti`

```sql
CREATE FUNCTION fn_email_tentativi_esauriti(p_tentativi integer, p_max_tentativi integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_email_tentativi_esauriti(p_tentativi integer, p_max_tentativi integer)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
RETURN (p_tentativi >= p_max_tentativi)

COMMENT ON FUNCTION script.fn_email_tentativi_esauriti(p_tentativi integer, p_max_tentativi integer)
IS 'Predicato puro: i tentativi di invio fatti hanno raggiunto il massimo della riga del registro (config.email_log.tentativi >= max_tentativi). Sede unica di «tentativi esauriti»: la compone script.fn_email_esito_finale. IMMUTABLE, nessuna lettura; NULL in ingresso -> NULL.';
```

</div>

---
{% include-markdown "signature-core.md" %}
