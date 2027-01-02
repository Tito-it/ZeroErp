# ⚙️ Funzione `fn_fattura`

```sql
CREATE FUNCTION fn_fattura(p_fattura_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fattura(p_fattura_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_fattura';
    v_out jsonb;
BEGIN
    -- Scopo: una fattura della veste CLIENTE, col dettaglio.
    IF p_fattura_id IS NOT NULL THEN
        SELECT shop.fn_fattura_componi(to_jsonb(d), true)
          INTO v_out
          FROM shop.fn_fatture_del_cliente(c_chi, p_fattura_id) d;
    END IF;

    -- La fattura che non esiste, quella di un altro e quella non ancora
    -- inviata rispondono uguale.
    IF v_out IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_FATTURA_NON_TROVATA',
            jsonb_build_object('campo', 'fattura_id', 'fattura_id', p_fattura_id),
            NULL::uuid,
            COALESCE(p_fattura_id::text, 'NULL'));
    END IF;

    RETURN v_out;
END;
$function$

COMMENT ON FUNCTION shop.fn_fattura(p_fattura_id bigint)
IS 'Lettura dell''area clienti: una fattura della veste CLIENTE della sessione col suo dettaglio, in jsonb, nella forma di shop.fn_fattura_componi: la riga dell''elenco piu'' imponibile, imposta, totale_documento, riepilogo_iva, rate, pagamenti e altri_regolamenti. La fattura di un altro, quella non ancora inviata, quella che non esiste e la chiamata senza una veste CLIENTE rispondono E_FATTURA_NON_TROVATA, uguale in tutti i casi. Non chiede il negozio aperto. SECURITY DEFINER: il cliente non legge i saldi, i movimenti ne'' le stampe.';
```

</div>

---
{% include-markdown "signature-core.md" %}
