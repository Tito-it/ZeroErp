{% include-markdown "it/dbzero/anagrafiche/manual/fn_cliente_del_pdp.md" %}
# ⚙️ Funzione `fn_cliente_del_pdp`

```sql
CREATE FUNCTION fn_cliente_del_pdp(p_pdp_id bigint, p_data date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_cliente_del_pdp(p_pdp_id bigint, p_data date DEFAULT NULL::date)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_data      anagrafiche.clienti.data_attivazione%TYPE;
    v_cliente   anagrafiche.clienti.id%TYPE;
BEGIN
    IF p_pdp_id IS NULL OR p_pdp_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_cliente_del_pdp',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('pdp_id', p_pdp_id),
            NULL::uuid,
            'anagrafiche.fn_cliente_del_pdp',
            'il punto di prelievo manca');
    END IF;

    v_data := COALESCE(p_data, script.fn_data_operativa());

    -- Al piu' una riga: ex_clienti_no_overlap_stesso_pdp.
    SELECT c.id
      INTO v_cliente
      FROM anagrafiche.clienti c
     WHERE c.pdp_id = p_pdp_id
       AND c.periodo @> v_data;

    RETURN v_cliente;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_cliente_del_pdp(p_pdp_id bigint, p_data date)
IS 'Il cliente del punto di prelievo nel giorno dato (senza giorno, la data operativa): quello
il cui periodo contiene il giorno. Al piu'' uno, per ex_clienti_no_overlap_stesso_pdp.
SECURITY INVOKER: risponde sotto la RLS di chi chiede, e NULL vuol dire nessun cliente
visibile. Se il PDP e'' libero o occupato da chiunque lo dice anagrafiche.fn_check_pdp_occupato.
Il punto di prelievo mancante risponde E_SCRIPT_CHIAMATA_NON_VALIDA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
