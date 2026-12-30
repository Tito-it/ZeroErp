# ⚙️ Funzione `fn_ddt_vendita_confermata`

```sql
CREATE FUNCTION fn_ddt_vendita_confermata(p_ddt_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_ddt_vendita_confermata(p_ddt_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: la vendita di questa bolla e' confermata. La bolla nata da un
    --   ordine legge il segno dei suoi ordini, tutti; quella senza ordine, il suo.
    WITH ordini_bolla AS (
        SELECT DISTINCT o.id, o.vendita_confermata_at
          FROM vendite.ddt_righe dr
          JOIN vendite.ordini_righe_fulfillment f ON f.ddt_riga_id = dr.id
          JOIN vendite.ordini_righe r             ON r.id = f.ordine_riga_id
          JOIN vendite.ordini o                   ON o.id = r.ordine_id
         WHERE dr.ddt_id = p_ddt_id
    )
    SELECT CASE
               WHEN EXISTS (SELECT 1 FROM ordini_bolla)
                   THEN NOT EXISTS (SELECT 1 FROM ordini_bolla b WHERE b.vendita_confermata_at IS NULL)
               ELSE coalesce((SELECT d.vendita_confermata_at IS NOT NULL
                                FROM vendite.ddt d
                               WHERE d.id = p_ddt_id), false)
           END
$function$

COMMENT ON FUNCTION vendite.fn_ddt_vendita_confermata(p_ddt_id bigint)
IS 'Vero se la vendita di una bolla e'' confermata da un operatore. La bolla nata da ordini (le sue righe evadono righe d''ordine: vendite.ordini_righe_fulfillment) legge il segno degli ordini, e sono confermati tutti (vendite.ordini.vendita_confermata_at); la bolla senza ordine legge il suo (vendite.ddt.vendita_confermata_at). Mai NULL. La legge script.fn_check_ddt_emittibile per il freno del cliente sospeso. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
