{% include-markdown "it/dbzero/anagrafiche/manual/fn_stati_cliente_fornitura.md" %}
# ⚙️ Funzione `fn_stati_cliente_fornitura`

```sql
CREATE FUNCTION fn_stati_cliente_fornitura()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_stati_cliente_fornitura()
 RETURNS character varying[]
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    SELECT ARRAY['AT', 'RS', 'SF', 'SC', 'CH', 'CM', 'CW', 'CF']::varchar[];
$function$

COMMENT ON FUNCTION anagrafiche.fn_stati_cliente_fornitura()
IS 'I codici interni (config.stati_cliente) degli stati in cui un cliente e'' o e'' stato
una fornitura: attivo, in richiesta di sospensione, sospeso, chiuso in ogni sua forma. Fuori
l''annullato (AN), che non e'' mai stato una fornitura, il pre-contrattuale (PR), che si sta
preparando, e l''aggregante (AG). Lo leggono la chiave del cliente manuale
(anagrafiche.fn_clienti_stessa_chiave), la catena delle istanze
(anagrafiche.fn_ricalcola_catena_istanze_pdp, anagrafiche.fn_ricalcola_catena_istanze_chiave)
e il guard degli stati del cliente (anagrafiche.trgfn_clienti_guard_stato_date: ogni stato di
fornitura pretende la data di attivazione).';
```

</div>

---
{% include-markdown "signature-core.md" %}
