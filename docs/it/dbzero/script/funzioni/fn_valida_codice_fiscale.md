{% include-markdown "it/dbzero/script/manual/fn_valida_codice_fiscale.md" %}
# ⚙️ Funzione `fn_valida_codice_fiscale`

```sql
CREATE FUNCTION fn_valida_codice_fiscale(cf text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_valida_codice_fiscale(cf text)
 RETURNS boolean
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
DECLARE
    cf_up anagrafiche.soggetti.codice_fiscale%TYPE := upper(cf);
BEGIN
    -- ----------------------------------------------------------------
    -- La validazione formale: la forma e il carattere di controllo.
    -- Vale anche per un codice omocodico. La congruenza coi dati della
    -- persona la giudica script.fn_check_codice_fiscale_coerente.
    -- ----------------------------------------------------------------

    -- 1) la forma
    IF cf_up IS NULL OR length(cf_up) <> 16 OR cf_up ~ '[^A-Z0-9]' THEN
        RETURN false;
    END IF;

    -- 2) il sedicesimo carattere e' il controllo dei primi quindici
    RETURN script.fn_codice_fiscale_controllo(left(cf_up, 15)) = substr(cf_up, 16, 1);
END;
$function$

COMMENT ON FUNCTION script.fn_valida_codice_fiscale(cf text)
IS 'La validita'' formale del codice fiscale italiano: sedici caratteri A-Z o 0-9 (minuscole ammesse) e il sedicesimo uguale al carattere di controllo dei primi quindici (script.fn_codice_fiscale_controllo). Vale anche per un codice omocodico. Non giudica la congruenza coi dati della persona: la giudica script.fn_check_codice_fiscale_coerente. NULL: false. IMMUTABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
