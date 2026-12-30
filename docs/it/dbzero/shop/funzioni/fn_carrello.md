{% include-markdown "it/dbzero/shop/manual/fn_carrello.md" %}
# ⚙️ Funzione `fn_carrello`

```sql
CREATE FUNCTION fn_carrello(p_cliente_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_carrello(p_cliente_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    SELECT shop.fn_carrello_componi(p_cliente_id, 'shop.fn_carrello')
$function$

COMMENT ON FUNCTION shop.fn_carrello(p_cliente_id bigint)
IS 'Lettura del negozio dell''area clienti: il carrello aperto del cliente, nella forma di shop.fn_carrello_componi. totale_con_iva e versione sono i valori da rimandare a shop.fn_carrello_conferma. Senza carrello rende la stessa forma, vuota: non e'' un errore. E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO. SECURITY DEFINER: il cliente non legge carrelli, listini ne'' articoli in vendita.';
```

</div>

---
{% include-markdown "signature-core.md" %}
