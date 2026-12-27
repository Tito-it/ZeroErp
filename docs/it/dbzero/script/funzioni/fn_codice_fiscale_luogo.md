{% include-markdown "it/dbzero/script/manual/fn_codice_fiscale_luogo.md" %}
# ⚙️ Funzione `fn_codice_fiscale_luogo`

```sql
CREATE FUNCTION fn_codice_fiscale_luogo(p_comune_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_codice_fiscale_luogo(p_comune_id integer)
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
    -- Il comune italiano col suo codice; il comune di un
    -- altro stato col codice dello stato (Q-CF-1).
    SELECT CASE WHEN st.codice_iso2 = 'IT' THEN c.extra_country ->> 'codice_catastale'
                ELSE st.extra_country ->> 'codice_catastale'
           END
      FROM config.comuni c
      JOIN config.province pr ON pr.id = c.provincia_id
      JOIN config.regioni r   ON r.id  = pr.regione_id
      JOIN config.stati st    ON st.id = r.stato_id
     WHERE c.id = p_comune_id;
$function$

COMMENT ON FUNCTION script.fn_codice_fiscale_luogo(p_comune_id integer)
IS 'I quattro caratteri del luogo di nascita nel codice fiscale italiano, dal comune di nascita: il codice catastale del comune se il suo stato (provincia, regione, stato) ha ISO2 IT, altrimenti quello dello stato (il codice Z… di chi e'' nato all''estero), dal JSON extra_country di config.comuni e config.stati. Comune NULL o inesistente, catena interrotta, codice mancante: NULL, il luogo non si confronta. La leggono script.fn_check_codice_fiscale_coerente, script.fn_codice_fiscale_calcolato (che rifiuta il NULL col campo) e la fixture dbops.fn_pgtap_cf_libero.';
```

</div>

---
{% include-markdown "signature-core.md" %}
