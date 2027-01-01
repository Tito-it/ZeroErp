# ⚙️ Funzione `fn_fatture_totali`

```sql
CREATE FUNCTION fn_fatture_totali()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fatture_totali()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: quanto il cliente deve, quanto e' scaduto e quanto ha a
    --   credito, per valuta, su TUTTE le sue fatture. Un credito non scala
    --   il dovuto: sono due numeri.
    SELECT jsonb_build_object(
               'alla_data', script.fn_data_operativa(),
               'valute',    COALESCE((
                   SELECT jsonb_agg(jsonb_build_object(
                              'valuta_codice',  t.valuta_codice,
                              'valuta_simbolo', t.valuta_simbolo,
                              'da_pagare',      t.da_pagare,
                              'scaduto',        t.scaduto,
                              'a_credito',      t.a_credito)
                          ORDER BY t.valuta_codice)
                     FROM (SELECT d.valuta_codice, d.valuta_simbolo,
                                  round(sum(GREATEST(d.residuo, 0)), 2)   AS da_pagare,
                                  round(sum(d.scaduto), 2)                AS scaduto,
                                  round(sum(GREATEST(- d.residuo, 0)), 2) AS a_credito
                             FROM shop.fn_fatture_del_cliente('shop.fn_fatture_totali') d
                            GROUP BY d.valuta_codice, d.valuta_simbolo
                           HAVING sum(GREATEST(d.residuo, 0)) > 0
                               OR sum(GREATEST(- d.residuo, 0)) > 0) t),
                   jsonb_build_array()))
$function$

COMMENT ON FUNCTION shop.fn_fatture_totali()
IS 'Lettura dell''area clienti: i totali delle fatture della veste CLIENTE della sessione, in jsonb. alla_data e'' la data operativa a cui valgono i numeri (script.fn_data_operativa). valute ha una voce per valuta, in ordine di codice: valuta_codice, valuta_simbolo, da_pagare (la somma dei residui da pagare), scaduto (la parte di da_pagare con la scadenza passata) e a_credito (la somma dei residui a credito, in positivo). Un credito non scala il dovuto: una nota di credito non usata resta in a_credito e da_pagare non cala. Le valute non si sommano fra loro. Una valuta esce se ha qualcosa da pagare o un credito: valute vuoto vuol dire «niente da pagare». Conta tutte le fatture che la veste legge (shop.fn_fatture_del_cliente), senza filtri. Senza una veste CLIENTE: valute vuoto. Non chiede il negozio aperto. SECURITY DEFINER: il cliente non legge i movimenti ne'' i saldi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
