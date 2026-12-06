{% include-markdown "it/dbzero/anagrafiche/manual/fn_update_cliente.md" %}
# ⚙️ Funzione `fn_update_cliente`

```sql
CREATE FUNCTION fn_update_cliente(p_cliente_id bigint, p_ba_categoria_cliente_id smallint, p_cliente_fields jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_update_cliente(p_cliente_id bigint, p_ba_categoria_cliente_id smallint DEFAULT NULL::smallint, p_cliente_fields jsonb DEFAULT '{}'::jsonb)
 RETURNS TABLE(cliente_id bigint, categoria_aggiornata boolean, campi_aggiornati boolean)
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_ba_id           anagrafiche.clienti.billing_account_id%TYPE;
    v_fields          jsonb   := COALESCE(p_cliente_fields, '{}'::jsonb);
    v_has_fields      boolean;
    v_ba_changed      boolean := false;
    v_cliente_changed boolean := false;
    -- I campi del cliente che il verbo scrive: una chiave fuori da
    -- questa lista la rifiuta script.fn_guard_campi_ammessi. La lista
    -- sta qui sola.
    c_ammesse         CONSTANT text[] := ARRAY[
        'modalita_pagamento_id', 'termine_pagamento_id',
        'servizio_da_fatturare',
        'garanzia_tipo', 'garanzia_importo'];
BEGIN
    -- 0) Il delta: un oggetto, con le sole chiavi ammesse.
    PERFORM script.fn_guard_campi_ammessi(
        v_fields, c_ammesse,
        'anagrafiche', 'anagrafiche.fn_update_cliente',
        jsonb_build_object('cliente_id', p_cliente_id));

    -- 1) Esistenza cliente + risoluzione del suo BA.
    SELECT c.billing_account_id
      INTO v_ba_id
      FROM anagrafiche.clienti c
     WHERE c.id = p_cliente_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'anagrafiche.fn_update_cliente',
            'E_CLIENTE_NON_TROVATO',
            jsonb_build_object('cliente_id', p_cliente_id),
            NULL::uuid,
            VARIADIC ARRAY[p_cliente_id::text]
        );
    END IF;

    -- 2) Categoria sul BA: solo se fornita (mai a NULL), e
    --    aggiornata solo se cambia.
    IF p_ba_categoria_cliente_id IS NOT NULL THEN
        UPDATE anagrafiche.billing_account ba
           SET categoria_cliente_id = p_ba_categoria_cliente_id
         WHERE ba.id = v_ba_id
           AND ba.categoria_cliente_id IS DISTINCT FROM p_ba_categoria_cliente_id;
        v_ba_changed := FOUND;
    END IF;

    -- 3) Campi editabili del cliente: si scrive solo se il delta
    --    ne porta almeno uno, per non generare UPDATE e storico a
    --    vuoto.
    v_has_fields := v_fields <> '{}'::jsonb;

    IF v_has_fields THEN
        UPDATE anagrafiche.clienti c
           SET modalita_pagamento_id = CASE WHEN jsonb_exists(v_fields, 'modalita_pagamento_id')
                             THEN (v_fields->>'modalita_pagamento_id')::integer
                             ELSE c.modalita_pagamento_id END,
               termine_pagamento_id = CASE WHEN jsonb_exists(v_fields, 'termine_pagamento_id')
                             THEN (v_fields->>'termine_pagamento_id')::bigint
                             ELSE c.termine_pagamento_id END,
               servizio_da_fatturare = CASE WHEN jsonb_exists(v_fields, 'servizio_da_fatturare')
                             THEN (v_fields->>'servizio_da_fatturare')::boolean
                             ELSE c.servizio_da_fatturare END,
               garanzia_tipo = CASE WHEN jsonb_exists(v_fields, 'garanzia_tipo')
                             THEN (v_fields->>'garanzia_tipo')
                             ELSE c.garanzia_tipo END,
               garanzia_importo = CASE WHEN jsonb_exists(v_fields, 'garanzia_importo')
                             THEN (v_fields->>'garanzia_importo')::numeric
                             ELSE c.garanzia_importo END
         WHERE c.id = p_cliente_id;

        v_cliente_changed := true;
    END IF;

    RETURN QUERY
    SELECT p_cliente_id, v_ba_changed, v_cliente_changed;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_update_cliente(p_cliente_id bigint, p_ba_categoria_cliente_id smallint, p_cliente_fields jsonb)
IS 'Funzione madre atomica: aggiorna la categoria cliente sul billing account e i campi
editabili del cliente in un''unica statement (o tutto o rollback). Il delta e'' un oggetto con le
sole chiavi modalita_pagamento_id, termine_pagamento_id, servizio_da_fatturare, garanzia_tipo,
garanzia_importo: un delta che non e'' un oggetto risponde E_SCRIPT_CHIAMATA_NON_VALIDA, una
chiave diversa E_CAMPO_NON_AMMESSO (script.fn_guard_campi_ammessi, come fn_crea_cliente).
Ritorna (cliente_id, categoria_aggiornata, campi_aggiornati): la categoria risulta aggiornata solo
se cambia, i campi se il delta ne porta almeno uno. Cliente inesistente: E_CLIENTE_NON_TROVATO.
SECURITY INVOKER: RLS e scope emittente restano applicati.';
```

</div>

---
{% include-markdown "signature-core.md" %}
