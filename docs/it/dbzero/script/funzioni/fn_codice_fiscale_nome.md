{% include-markdown "it/dbzero/script/manual/fn_codice_fiscale_nome.md" %}
# ⚙️ Funzione `fn_codice_fiscale_nome`

```sql
CREATE FUNCTION fn_codice_fiscale_nome(p_nome text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_codice_fiscale_nome(p_nome text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'public'
AS $function$
    -- Con quattro consonanti o piu': la prima, la terza e la
    -- quarta. Altrimenti la regola del cognome.
    SELECT CASE WHEN c.lettere = '' THEN NULL
                WHEN length(c.consonanti) >= 4
                    THEN substr(c.consonanti, 1, 1) || substr(c.consonanti, 3, 2)
                ELSE left(c.consonanti || regexp_replace(c.lettere, '[^AEIOU]', '', 'g') || 'XXX', 3)
           END
      FROM (SELECT l.lettere, regexp_replace(l.lettere, '[AEIOU]', '', 'g') AS consonanti
              FROM (SELECT regexp_replace(upper(public.unaccent(coalesce(p_nome, ''))),
                                          '[^A-Z]', '', 'g') AS lettere) l) c;
$function$

COMMENT ON FUNCTION script.fn_codice_fiscale_nome(p_nome text)
IS 'I tre caratteri del nome nel codice fiscale italiano: dalle lettere (tolti accenti, apostrofi, spazi e segni), con quattro consonanti o piu'' la prima, la terza e la quarta; altrimenti le consonanti, poi le vocali, poi X fino a tre. Senza lettere: NULL. La leggono script.fn_check_codice_fiscale_coerente, script.fn_codice_fiscale_calcolato (che rifiuta il NULL col campo) e la fixture dbops.fn_pgtap_cf_libero.';
```

</div>

---
{% include-markdown "signature-core.md" %}
