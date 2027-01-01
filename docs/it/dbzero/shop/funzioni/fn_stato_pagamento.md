# ⚙️ Funzione `fn_stato_pagamento`

```sql
CREATE FUNCTION fn_stato_pagamento(p_residuo numeric, p_scaduto numeric)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_stato_pagamento(p_residuo numeric, p_scaduto numeric)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: la parola che lo schermo del cliente mostra per un importo.
    --   L'ordine e' la regola: lo scaduto vince sul «da pagare».
    SELECT CASE WHEN COALESCE(p_scaduto, 0) > 0 THEN 'SCADUTA'
                WHEN COALESCE(p_residuo, 0) > 0 THEN 'DA_PAGARE'
                WHEN COALESCE(p_residuo, 0) < 0 THEN 'A_CREDITO'
                ELSE 'PAGATA'
           END
$function$

COMMENT ON FUNCTION shop.fn_stato_pagamento(p_residuo numeric, p_scaduto numeric)
IS 'Lo stato di pagamento che l''area clienti mostra per una fattura o per una rata, dal residuo e dalla sua parte scaduta: SCADUTA se c''e'' dello scaduto, DA_PAGARE se resta un importo da pagare, A_CREDITO se il residuo e'' negativo, PAGATA se e'' zero. L''ordine e'' la regola: una fattura in parte scaduta e'' SCADUTA. Valori vuoti contano zero. La leggono shop.fn_fatture_rate e shop.fn_fatture_del_cliente: la parola si decide in una sede sola. Interna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
