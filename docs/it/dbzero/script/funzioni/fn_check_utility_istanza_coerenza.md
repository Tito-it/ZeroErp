{% include-markdown "it/dbzero/script/manual/fn_check_utility_istanza_coerenza.md" %}
# ⚙️ Funzione `fn_check_utility_istanza_coerenza`

```sql
CREATE FUNCTION fn_check_utility_istanza_coerenza(p_istanza_utility_id bigint, p_utility_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_utility_istanza_coerenza(p_istanza_utility_id bigint, p_utility_id integer)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- Guard input: un valore mancante e' incoerente.
    IF p_istanza_utility_id IS NULL OR p_utility_id IS NULL THEN
        RETURN false;
    END IF;

    -- Una sola fonte: il billing account della coppia
    -- (uq_billing_instance_utility). Dati precontrattuali e
    -- cliente lo implicano per FK (regola per coppia, D-2).
    RETURN EXISTS (
        SELECT 1
          FROM anagrafiche.billing_account ba
         WHERE ba.istanza_utility_id = p_istanza_utility_id
           AND ba.utility_id         = p_utility_id
    );
END
$function$

COMMENT ON FUNCTION script.fn_check_utility_istanza_coerenza(p_istanza_utility_id bigint, p_utility_id integer)
IS 'true se la coppia (istanza_utility_id, utility_id) ha il suo billing account: istanza e billing account nascono insieme, per coppia. false con un argomento NULL. Guarda la coppia; che l''istanza abbia almeno un billing account e'' la regola di un altro trigger. La leggono vendite.trgfn_preventivi_guard_utility_istanza_coerenza e il backend, per proporre le istanze di una utility e per controllare il cliente di un documento prima di scriverlo. Non solleva. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
