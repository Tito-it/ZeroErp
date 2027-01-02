{% include-markdown "it/dbzero/vendite/manual/fn_fattura_precede.md" %}
# ⚙️ Funzione `fn_fattura_precede`

```sql
CREATE FUNCTION fn_fattura_precede(p_data date, p_serie character varying, p_numero bigint, p_altra_data date, p_altra_serie character varying, p_altro_numero bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_fattura_precede(p_data date, p_serie character varying, p_numero bigint, p_altra_data date, p_altra_serie character varying, p_altro_numero bigint)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- La data prima del numero: dentro una sequenza le date non scendono mai.
    -- Nello stesso giorno decide il numero, che si confronta solo dentro la
    -- stessa serie. Dove non si puo' dire, la risposta e' «no».
    SELECT COALESCE(
               p_data < p_altra_data
               OR (p_data = p_altra_data
                   AND COALESCE(p_serie, '') = COALESCE(p_altra_serie, '')
                   AND p_numero < p_altro_numero),
               false)
$function$

COMMENT ON FUNCTION vendite.fn_fattura_precede(p_data date, p_serie character varying, p_numero bigint, p_altra_data date, p_altra_serie character varying, p_altro_numero bigint)
IS 'Vero se la prima fattura viene certamente prima della seconda: data minore, oppure stessa data, stessa serie e numero piu'' basso. Serie nulla e serie vuota sono la stessa. Falso anche quando non si puo'' dire: stessa data e serie diverse, o un valore che manca. Le due fatture sono dello stesso registro, e lo garantisce chi chiama. La leggono vendite.fn_applica_fondi_fattura e script.fn_check_fattura_correggibile. IMMUTABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
