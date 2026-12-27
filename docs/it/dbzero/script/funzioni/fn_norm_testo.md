{% include-markdown "it/dbzero/script/manual/fn_norm_testo.md" %}
# ⚙️ Funzione `fn_norm_testo`

```sql
CREATE FUNCTION fn_norm_testo(p_txt text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_norm_testo(p_txt text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$

  
  SELECT
    trim(
      regexp_replace(
        regexp_replace(
          lower(unaccent(coalesce(p_txt,''))),
          '[^\w\s]', ' ', 'g'           
        ),
        '\s+', ' ', 'g'               
      )
    )

$function$

COMMENT ON FUNCTION script.fn_norm_testo(p_txt text)
IS 'La forma di un testo per cercarlo: minuscole, accenti tolti (unaccent), ogni segno di punteggiatura in spazio, spazi ripetuti in uno, niente spazi ai lati. NULL vale vuoto: rende ''''. La usano script.fn_norm_via, che scrive la forma normalizzata delle vie, e le ricerche script.fn_search_stradario e script.fn_search_stradario_generale, che devono passare il testo digitato dalla stessa forma. ⚠️ Cambiarla vuol dire riscrivere i valori gia'' normalizzati. IMMUTABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
