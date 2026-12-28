{% include-markdown "it/dbzero/script/manual/fn_codice_fiscale_data.md" %}
# ⚙️ Funzione `fn_codice_fiscale_data`

```sql
CREATE FUNCTION fn_codice_fiscale_data(p_data_nascita date, p_sesso character)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_codice_fiscale_data(p_data_nascita date, p_sesso character)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Anno a due cifre, lettera del mese, giorno (+40 per F).
    SELECT CASE WHEN p_data_nascita IS NULL THEN NULL
                ELSE lpad((extract(year FROM p_data_nascita)::int % 100)::text, 2, '0')
                     || substr('ABCDEHLMPRST', extract(month FROM p_data_nascita)::int, 1)
                     || lpad((extract(day FROM p_data_nascita)::int
                              + CASE WHEN p_sesso = 'F' THEN 40 ELSE 0 END)::text, 2, '0')
           END;
$function$

COMMENT ON FUNCTION script.fn_codice_fiscale_data(p_data_nascita date, p_sesso character)
IS 'I cinque caratteri della data di nascita e del sesso nel codice fiscale italiano: le ultime due cifre dell''anno, la lettera del mese (A B C D E H L M P R S T), il giorno, piu'' 40 se il sesso e'' F (M, X e NULL: il giorno com''e''). Data NULL: NULL. La leggono script.fn_check_codice_fiscale_coerente (col sesso M, per la sola data), script.fn_codice_fiscale_calcolato (che rifiuta il NULL col campo) e la fixture dbops.fn_pgtap_cf_libero.';
```

</div>

---
{% include-markdown "signature-core.md" %}
