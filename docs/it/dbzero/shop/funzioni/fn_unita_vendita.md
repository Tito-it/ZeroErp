# ⚙️ Funzione `fn_unita_vendita`

```sql
CREATE FUNCTION fn_unita_vendita(p_articolo_id uuid, p_data date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_unita_vendita(p_articolo_id uuid, p_data date)
 RETURNS TABLE(uom_id bigint, uom_codice character varying, fattore numeric, passo numeric, decimali integer, solo_interi boolean, predefinita boolean)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: le unita' in cui l'articolo si vende alla data. La base,
    --   sempre e per prima; poi le mappature di vendita in vigore.
    --   Un kit si vende nella sola unita' base.
    SELECT a.uom_id, um.codice, 1::numeric(18,6),
           o.qty_step, o.max_decimals, coalesce(o.forbid_fraction, false), true
      FROM catalogo.articoli a
      JOIN catalogo.unita_misura um ON um.id = a.uom_id
      LEFT JOIN LATERAL catalogo.fn_uom_operativa_alla_data(a.id, a.uom_id, p_data) o ON true
     WHERE a.id = p_articolo_id
    UNION ALL
    SELECT m.uom_id, um.codice, m.factor_to_base,
           m.qty_step, m.max_decimals, coalesce(m.forbid_fraction, false), false
      FROM catalogo.articoli a
      JOIN catalogo.articoli_uom_operativa m
        ON m.articolo_id = a.id
       AND m.uom_id <> a.uom_id
       AND m.attivo
       AND m.is_sell_uom
       AND m.validita @> p_data
      JOIN catalogo.unita_misura um ON um.id = m.uom_id
     WHERE a.id = p_articolo_id
       AND NOT a.is_composito
     ORDER BY 7 DESC, 2, 1
$function$

COMMENT ON FUNCTION shop.fn_unita_vendita(p_articolo_id uuid, p_data date)
IS 'Le unita'' in cui un articolo si vende nel negozio a una data: l''unita'' base, sempre e per prima (predefinita), poi le mappature dell''articolo attive, di vendita (catalogo.articoli_uom_operativa.is_sell_uom) e in vigore quel giorno. Per ognuna il fattore verso la base e le regole della quantita'': passo, decimali, solo interi. Un kit si vende nella sola unita'' base: i suoi componenti si contano sulla quantita'' del padre. Il prezzo di ogni unita'' lo da'' shop.fn_prezzo: un''unita'' senza una riga di listino esce senza prezzo. La leggono shop.fn_articolo, shop.fn_catalogo (il passo), shop.fn_carrello_componi (il passo), shop.fn_carrello_righe_calcolate (il fattore) e shop.fn_carrello_metti (E_SHOP_UOM_NON_AMMESSA).';
```

</div>

---
{% include-markdown "signature-core.md" %}
