# ⚙️ Funzione `fn_ordine`

```sql
CREATE FUNCTION fn_ordine(p_ordine_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_ordine(p_ordine_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    SELECT shop.fn_ordine_componi('shop.fn_ordine', p_ordine_id)
$function$

COMMENT ON FUNCTION shop.fn_ordine(p_ordine_id bigint)
IS 'Lettura del negozio dell''area clienti: il dettaglio di un ordine, in sola lettura, nella forma di shop.fn_ordine_componi. Ordine di un altro, in bozza o che non esiste: E_ORD_NOT_FOUND. Non chiede il negozio aperto. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
