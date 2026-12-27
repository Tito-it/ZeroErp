{% include-markdown "it/dbzero/anagrafiche/manual/fn_stati_cliente_chiusi.md" %}
# ⚙️ Funzione `fn_stati_cliente_chiusi`

```sql
CREATE FUNCTION fn_stati_cliente_chiusi()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_stati_cliente_chiusi()
 RETURNS character varying[]
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    SELECT ARRAY['CH', 'CM', 'CW', 'CF']::varchar[];
$function$

COMMENT ON FUNCTION anagrafiche.fn_stati_cliente_chiusi()
IS 'I codici interni (config.stati_cliente) degli stati chiusi di un cliente: chiuso, chiuso per morosita'', chiuso per switch, chiuso e fatturato. Da uno stato chiuso il cliente non si riapre: va solo a chiuso e fatturato, che e'' chiuso anch''esso. Per codice interno, che il lucchetto ferma, e non per il gruppo (config.stati_cliente.codice), che il pannello scrive. Lo leggono il guard degli stati del cliente (anagrafiche.trgfn_clienti_guard_stato_date: uno stato chiuso pretende la data di chiusura), il guard della data di chiusura ferma (anagrafiche.trgfn_clienti_guard_data_chiusura_ferma), anagrafiche.fn_crea_cliente (le forniture a cui vale un indirizzo dato per tutte) e la fixture pgTAP dbops.fn_pgtap_crea_cliente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
