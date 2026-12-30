# ⚙️ Funzione `fn_articolo_in_vista`

```sql
CREATE FUNCTION fn_articolo_in_vista(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer, p_articolo_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_articolo_in_vista(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer, p_articolo_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: questo articolo si vede? La regola e' di shop.fn_articoli_in_vista.
    SELECT p_articolo_id IS NOT NULL
       AND EXISTS (SELECT 1
                     FROM shop.fn_articoli_in_vista(
                              p_emittente_soggetto_ruolo_id, p_utility_id, p_articolo_id))
$function$

COMMENT ON FUNCTION shop.fn_articolo_in_vista(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer, p_articolo_id uuid)
IS 'Questo articolo si vede nel negozio dell''azienda per l''utility? La regola e'' di shop.fn_articoli_in_vista, chiesta per un articolo. Mai NULL: articolo vuoto, falso.';
```

</div>

---
{% include-markdown "signature-core.md" %}
