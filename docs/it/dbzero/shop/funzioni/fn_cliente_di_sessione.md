# ⚙️ Funzione `fn_cliente_di_sessione`

```sql
CREATE FUNCTION fn_cliente_di_sessione(p_cliente_id bigint, p_chi text, p_negozio_aperto boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_cliente_di_sessione(p_cliente_id bigint, p_chi text, p_negozio_aperto boolean DEFAULT true)
 RETURNS TABLE(cliente_id bigint, billing_account_id bigint, utility_id integer, emittente_soggetto_ruolo_id bigint, emittente_fiscale_id bigint, soggetto_ruolo_id bigint, soggetto_id uuid, istanza_utility_id bigint)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    v_identita anagrafiche.identita_digitali.id%TYPE;
BEGIN
    -- Scopo: il cliente p_cliente_id, se la sessione e' una veste CLIENTE
    --   che lo ha nel suo perimetro; e, se chiesto, col negozio aperto.
    v_identita := script.fn_identita_di_sessione(p_chi);

    IF v_identita IS NOT NULL
       AND script.fn_ruolo_applicativo_di_sessione(p_chi) = 'CLIENTE'::config.ruolo_applicativo THEN
        SELECT x.cliente_id, x.billing_account_id, x.utility_id,
               x.emittente_soggetto_ruolo_id, x.emittente_fiscale_id,
               x.soggetto_ruolo_id, x.soggetto_id, x.istanza_utility_id
          INTO cliente_id, billing_account_id, utility_id,
               emittente_soggetto_ruolo_id, emittente_fiscale_id,
               soggetto_ruolo_id, soggetto_id, istanza_utility_id
          FROM shop.fn_cliente_contesto(p_cliente_id) x
         WHERE script.fn_scope_ba_perimetro(
                   script.fn_get_identita_ba_perimetro(v_identita),
                   x.billing_account_id);
    END IF;

    -- Il cliente che non esiste e quello di un altro rispondono uguale.
    IF cliente_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', p_chi, 'E_CLIENTE_NON_TROVATO',
            jsonb_build_object('campo', 'cliente_id', 'cliente_id', p_cliente_id),
            NULL::uuid,
            coalesce(p_cliente_id::text, 'NULL'));
    END IF;

    IF p_negozio_aperto AND NOT shop.fn_negozio_aperto(p_cliente_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', p_chi, 'E_SHOP_NEGOZIO_CHIUSO',
            jsonb_build_object('cliente_id', p_cliente_id,
                               'utility_id', utility_id,
                               'emittente_soggetto_ruolo_id', emittente_soggetto_ruolo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION shop.fn_cliente_di_sessione(p_cliente_id bigint, p_chi text, p_negozio_aperto boolean)
IS 'Il cliente per cui la sessione chiede, col suo contesto: conto, utility, azienda (soggetto-ruolo ed emittente fiscale), soggetto, istanza. Una riga, o un errore. La sessione deve essere una veste CLIENTE (script.fn_identita_di_sessione, script.fn_ruolo_applicativo_di_sessione) col conto del cliente nel suo perimetro (script.fn_get_identita_ba_perimetro, che chiede anche che la veste sia utilizzabile oggi): altrimenti E_CLIENTE_NON_TROVATO, uguale per il cliente che non esiste e per quello di un altro. Con p_negozio_aperto (il default) chiede anche shop.fn_negozio_aperto: altrimenti E_SHOP_NEGOZIO_CHIUSO; «I miei ordini» passa false. p_chi e'' la funzione che chiama, per il log. E'' il primo passo di ogni lettura e di ogni verbo del cliente. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio, e l''applicazione non la esegue.';
```

</div>

---
{% include-markdown "signature-core.md" %}
