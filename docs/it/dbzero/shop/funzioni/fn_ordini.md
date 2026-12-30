# ⚙️ Funzione `fn_ordini`

```sql
CREATE FUNCTION fn_ordini(p_limite integer, p_salta integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_ordini(p_limite integer DEFAULT 50, p_salta integer DEFAULT 0)
 RETURNS TABLE(ordine_id bigint, numero character varying, data date, stato character varying, stato_descrizione character varying, cliente_id bigint, utility_descrizione character varying, fornitura_indirizzo text, totale_con_iva numeric, totale_righe bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    SELECT o.ordine_id, o.numero, o.data, o.stato, o.stato_descrizione,
           o.cliente_id, o.utility_descrizione, o.fornitura_indirizzo,
           o.totale_con_iva, count(*) OVER ()
      FROM shop.fn_ordini_del_cliente('shop.fn_ordini') o
     ORDER BY o.anno DESC NULLS LAST, o.serie, o.progressivo DESC NULLS LAST, o.ordine_id DESC
     LIMIT  least(greatest(coalesce(p_limite, 50), 1), 200)
     OFFSET greatest(coalesce(p_salta, 0), 0)
$function$

COMMENT ON FUNCTION shop.fn_ordini(p_limite integer, p_salta integer)
IS 'Lettura del negozio dell''area clienti, «I miei ordini»: una pagina degli ordini di tutti i clienti della veste CLIENTE della sessione (shop.fn_ordini_del_cliente), col cliente accanto: ordine_id, numero, data, stato, stato_descrizione, cliente_id, utility_descrizione, fornitura_indirizzo, totale_con_iva, e totale_righe ripetuto. Dal piu'' recente: anno, serie, progressivo. p_limite da 1 a 200, predefinito 50. Non chiede il negozio aperto. Zero righe senza una veste CLIENTE. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
