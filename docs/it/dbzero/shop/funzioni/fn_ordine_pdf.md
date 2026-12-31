# ⚙️ Funzione `fn_ordine_pdf`

```sql
CREATE FUNCTION fn_ordine_pdf(p_ordine_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_ordine_pdf(p_ordine_id bigint)
 RETURNS TABLE(storage_key text, file_name text, mime_type character varying, sha256 character varying)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    c_chi CONSTANT text := 'shop.fn_ordine_pdf';
BEGIN
    -- Scopo: dove sta il PDF di un ordine che la veste legge.
    PERFORM 1 FROM shop.fn_ordini_del_cliente(c_chi, p_ordine_id);
    IF NOT FOUND OR p_ordine_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_ORD_NOT_FOUND',
            jsonb_build_object('campo', 'ordine_id', 'ordine_id', p_ordine_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN QUERY
    SELECT s.storage_key, s.file_name, s.mime_type, s.sha256
      FROM shop.fn_stampa_scaricabile('ORDINE_VENDITA', p_ordine_id, 'ORDINE_VENDITA') s;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_PDF_NON_DISPONIBILE',
            jsonb_build_object('documento', 'ORDINE_VENDITA', 'ordine_id', p_ordine_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;
END;
$function$

COMMENT ON FUNCTION shop.fn_ordine_pdf(p_ordine_id bigint)
IS 'Lettura dell''area clienti: dove sta il PDF di un ordine (storage_key), col nome del file (file_name), il tipo (mime_type) e l''impronta (sha256), per servirlo al cliente. Una riga, o un errore. L''ordine e'' uno di quelli che la veste CLIENTE della sessione legge (shop.fn_ordini_del_cliente): di un altro, in bozza o inesistente, E_ORD_NOT_FOUND, uguale nei tre casi. Il file e'' quello di shop.fn_stampa_scaricabile, per il tipo ORDINE_VENDITA; se l''ordine non ha ancora una stampa, E_SHOP_PDF_NON_DISPONIBILE: l''ordine nato dal negozio la riceve dal processo delle mail. Non produce la stampa. Non chiede il negozio aperto. SECURITY DEFINER: il cliente non legge le stampe.';
```

</div>

---
{% include-markdown "signature-core.md" %}
