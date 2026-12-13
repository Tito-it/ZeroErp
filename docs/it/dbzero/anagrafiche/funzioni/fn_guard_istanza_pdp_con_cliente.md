{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_istanza_pdp_con_cliente.md" %}
# ⚙️ Funzione `fn_guard_istanza_pdp_con_cliente`

```sql
CREATE FUNCTION fn_guard_istanza_pdp_con_cliente(p_istanza_utility_id bigint, p_pdp_id_prima bigint, p_pdp_id_dopo bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_istanza_pdp_con_cliente(p_istanza_utility_id bigint, p_pdp_id_prima bigint, p_pdp_id_dopo bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_codice anagrafiche.istanze_utilities.codice%TYPE;
BEGIN
    -- Nessun cambio, o il primo PDP: niente da giudicare.
    IF p_pdp_id_prima IS NULL
       OR p_pdp_id_prima IS NOT DISTINCT FROM p_pdp_id_dopo THEN
        RETURN;
    END IF;

    -- ⚠️ SECURITY DEFINER: un cliente di un'altra azienda,
    --   invisibile sotto la RLS, tiene l'istanza sul suo PDP
    --   come uno visibile.
    IF NOT EXISTS (
           SELECT 1
             FROM anagrafiche.clienti c
            WHERE c.istanza_utility_id = p_istanza_utility_id) THEN
        RETURN;
    END IF;

    SELECT iu.codice
      INTO v_codice
      FROM anagrafiche.istanze_utilities iu
     WHERE iu.id = p_istanza_utility_id;

    PERFORM script.fn_log_and_raise_error(
        'anagrafiche',
        'anagrafiche.fn_guard_istanza_pdp_con_cliente',
        'E_ISTANZA_PDP_CON_CLIENTE',
        jsonb_build_object(
            'campo',              'pdp_id',
            'istanza_utility_id', p_istanza_utility_id,
            'pdp_id_prima',       p_pdp_id_prima,
            'pdp_id_dopo',        p_pdp_id_dopo),
        NULL::uuid,
        COALESCE(v_codice::text, '#' || p_istanza_utility_id::text));
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_istanza_pdp_con_cliente(p_istanza_utility_id bigint, p_pdp_id_prima bigint, p_pdp_id_dopo bigint)
IS 'Guard: un''istanza che ha almeno un cliente non cambia punto di prelievo e non lo perde
(E_ISTANZA_PDP_CON_CLIENTE, campo pdp_id). Il primo PDP di un''istanza che non ne aveva passa,
come ogni cambio su un''istanza senza clienti. I due valori del PDP entrano come parametri.
SECURITY DEFINER: il cliente di un''altra azienda conta anche se chi scrive non lo vede. Lo
chiama il trigger a05 di anagrafiche.istanze_utilities.';
```

</div>

---
{% include-markdown "signature-core.md" %}
