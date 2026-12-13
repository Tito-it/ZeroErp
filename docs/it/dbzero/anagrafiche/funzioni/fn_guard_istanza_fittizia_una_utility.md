{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_istanza_fittizia_una_utility.md" %}
# ⚙️ Funzione `fn_guard_istanza_fittizia_una_utility`

```sql
CREATE FUNCTION fn_guard_istanza_fittizia_una_utility(p_istanza_utility_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_istanza_fittizia_una_utility(p_istanza_utility_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_codice   anagrafiche.istanze_utilities.codice%TYPE;
    v_fittizia anagrafiche.istanze_utilities.fittizia%TYPE;
BEGIN
    IF p_istanza_utility_id IS NULL THEN
        RETURN;
    END IF;

    SELECT iu.codice, iu.fittizia
      INTO v_codice, v_fittizia
      FROM anagrafiche.istanze_utilities iu
     WHERE iu.id = p_istanza_utility_id;

    -- Istanza vera, o che non c'e': niente da presidiare.
    IF NOT COALESCE(v_fittizia, false) THEN
        RETURN;
    END IF;

    -- ⚠️ SECURITY DEFINER: un billing account di un'altra
    --   azienda, invisibile sotto la RLS, conta lo stesso.
    IF (SELECT count(DISTINCT ba.utility_id)
          FROM anagrafiche.billing_account ba
         WHERE ba.istanza_utility_id = p_istanza_utility_id) > 1 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.fn_guard_istanza_fittizia_una_utility',
            'E_ISTANZA_FITTIZIA_PIU_UTILITY',
            jsonb_build_object(
                'istanza_utility_id', p_istanza_utility_id),
            NULL::uuid,
            v_codice::text);
    END IF;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_istanza_fittizia_una_utility(p_istanza_utility_id bigint)
IS 'Guard: un''istanza fittizia ha billing account di una sola utility
(E_ISTANZA_FITTIZIA_PIU_UTILITY, col codice dell''istanza). La catena delle istanze fittizie si tiene
per chiave soggetto + utility + azienda, e un''istanza ha un solo padre. Un''istanza vera, o che non
esiste, non si giudica. SECURITY DEFINER: legge anagrafiche.billing_account, che ha la RLS. Lo
chiamano i trigger di anagrafiche.billing_account (alla nascita) e di anagrafiche.istanze_utilities
(quando diventa fittizia).';
```

</div>

---
{% include-markdown "signature-core.md" %}
