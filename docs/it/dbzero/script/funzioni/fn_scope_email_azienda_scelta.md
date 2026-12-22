{% include-markdown "it/dbzero/script/manual/fn_scope_email_azienda_scelta.md" %}
# ⚙️ Funzione `fn_scope_email_azienda_scelta`

```sql
CREATE FUNCTION fn_scope_email_azienda_scelta(p_perimetro bigint[], p_emittente_fiscale_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_email_azienda_scelta(p_perimetro bigint[], p_emittente_fiscale_id bigint)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Scopo: l'azienda della mail e' l'azienda in cui chi guarda sta
    --   lavorando? Vero solo con un perimetro di UNA azienda, che e' quella
    --   della mail. Perimetro NULL (tutte, nessuna scelta), vuoto, o di piu'
    --   aziende: falso. Azienda della mail NULL: falso.
    SELECT COALESCE(
        cardinality(p_perimetro) = 1
        AND p_emittente_fiscale_id = ALL (p_perimetro),
        false)
$function$

COMMENT ON FUNCTION script.fn_scope_email_azienda_scelta(p_perimetro bigint[], p_emittente_fiscale_id bigint)
IS 'La posta si guarda dentro un''azienda scelta: vero quando il perimetro di chi guarda (script.fn_get_emittenti_scope_pk_ids) e'' di una sola azienda ed e'' quella della mail. Un perimetro senza limiti (il super admin che non ha scelto un''azienda), vuoto o di piu'' aziende risponde falso, come una mail senza azienda. Sede unica della regola: la compongono script.fn_scope_email_ambito_perimetro e script.fn_scope_email_consulta_perimetro. Pura, non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
