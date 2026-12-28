{% include-markdown "it/dbzero/script/manual/fn_scope_soggetto_perimetro.md" %}
# ⚙️ Funzione `fn_scope_soggetto_perimetro`

```sql
CREATE FUNCTION fn_scope_soggetto_perimetro(p_perimetro uuid[], p_soggetto_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_soggetto_perimetro(p_perimetro uuid[], p_soggetto_id uuid)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Il soggetto della riga sta fra quelli della veste? COALESCE:
    --   perimetro NULL o soggetto NULL -> false, non NULL.
    SELECT coalesce(p_soggetto_id = ANY (p_perimetro), false)
$function$

COMMENT ON FUNCTION script.fn_scope_soggetto_perimetro(p_perimetro uuid[], p_soggetto_id uuid)
IS 'Funzione di scope delle policy della veste CLIENTE sulle righe che portano un soggetto: il soggetto della riga sta nel perimetro della veste? Il perimetro lo passa la policy, calcolato una volta per istruzione da script.fn_get_identita_soggetti_perimetro in una sottoquery non correlata. Pura, incorporata dal pianificatore. Perimetro NULL o vuoto (nessun soggetto) o soggetto NULL: false.';
```

</div>

---
{% include-markdown "signature-core.md" %}
