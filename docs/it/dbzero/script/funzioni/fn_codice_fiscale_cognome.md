{% include-markdown "it/dbzero/script/manual/fn_codice_fiscale_cognome.md" %}
# ⚙️ Funzione `fn_codice_fiscale_cognome`

```sql
CREATE FUNCTION fn_codice_fiscale_cognome(p_cognome text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_codice_fiscale_cognome(p_cognome text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'public'
AS $function$
    -- Le lettere, maiuscole e senza accenti; poi consonanti,
    -- vocali e X di riempimento.
    SELECT CASE WHEN l.lettere = '' THEN NULL
                ELSE left(regexp_replace(l.lettere, '[AEIOU]', '', 'g')
                          || regexp_replace(l.lettere, '[^AEIOU]', '', 'g')
                          || 'XXX', 3)
           END
      FROM (SELECT regexp_replace(upper(public.unaccent(coalesce(p_cognome, ''))),
                                  '[^A-Z]', '', 'g') AS lettere) l;
$function$

COMMENT ON FUNCTION script.fn_codice_fiscale_cognome(p_cognome text)
IS 'I tre caratteri del cognome nel codice fiscale italiano: dalle lettere (tolti accenti, apostrofi, spazi e segni), le consonanti nell''ordine, poi le vocali, poi X fino a tre. Senza lettere: NULL. La leggono script.fn_check_codice_fiscale_coerente, script.fn_codice_fiscale_calcolato (che rifiuta il NULL col campo) e la fixture dbops.fn_pgtap_cf_libero.';
```

</div>

---
{% include-markdown "signature-core.md" %}
