{% include-markdown "it/dbzero/script/manual/fn_scope_ba_perimetro.md" %}
# ⚙️ Funzione `fn_scope_ba_perimetro`

```sql
CREATE FUNCTION fn_scope_ba_perimetro(p_perimetro bigint[], p_billing_account_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_ba_perimetro(p_perimetro bigint[], p_billing_account_id bigint)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Il conto della riga sta fra i conti della veste? COALESCE:
    --   perimetro NULL o conto NULL -> false, non NULL.
    SELECT coalesce(p_billing_account_id = ANY (p_perimetro), false)
$function$

COMMENT ON FUNCTION script.fn_scope_ba_perimetro(p_perimetro bigint[], p_billing_account_id bigint)
IS 'Funzione di scope delle policy della veste CLIENTE: il conto della riga sta nel perimetro della veste? Il perimetro lo passa la policy, calcolato una volta per istruzione da script.fn_get_identita_ba_perimetro in una sottoquery non correlata. Pura e incorporata dal pianificatore: per riga resta COALESCE(conto = ANY(perimetro), false). Perimetro NULL o vuoto (nessun conto) o conto NULL -> false. Il conto della riga e'' una sua colonna, o lo dice script.fn_resolve_controparte_ba_id.';
```

</div>

---
{% include-markdown "signature-core.md" %}
