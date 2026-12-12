{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_pdp_in_servizio.md" %}
# ⚙️ Funzione `fn_guard_pdp_in_servizio`

```sql
CREATE FUNCTION fn_guard_pdp_in_servizio(p_pdp_id bigint, p_campo text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_pdp_in_servizio(p_pdp_id bigint, p_campo text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_pdp      anagrafiche.pdp.pdp%TYPE;
    v_stato    config.stati_pdp.codice_interno%TYPE;
    v_descr    config.stati_pdp.descrizione%TYPE;
BEGIN
    IF p_pdp_id IS NULL THEN
        RETURN;
    END IF;

    SELECT p.pdp, sp.codice_interno, sp.descrizione
      INTO v_pdp, v_stato, v_descr
      FROM anagrafiche.pdp p
      JOIN config.stati_pdp sp ON sp.id = p.stato_pdp_id
     WHERE p.id = p_pdp_id;

    IF v_stato IN ('DTEC', 'DISM') THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.fn_guard_pdp_in_servizio',
            'E_PDP_FUORI_SERVIZIO',
            jsonb_build_object(
                'campo',  p_campo,
                'pdp_id', p_pdp_id,
                'stato',  v_stato),
            NULL::uuid,
            v_pdp::text, lower(v_descr::text));
    END IF;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_pdp_in_servizio(p_pdp_id bigint, p_campo text)
IS 'Guard: il punto di prelievo e'' in esercizio. Su un PDP staccato (DTEC) o dismesso (DISM)
risponde E_PDP_FUORI_SERVIZIO, con p_campo come campo del contesto; senza PDP tace. La
chiamano i trigger di anagrafiche.clienti e anagrafiche.istanze_utilities.';
```

</div>

---
{% include-markdown "signature-core.md" %}
