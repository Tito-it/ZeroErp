# ⚙️ Funzione `fn_fattura_pdf`

```sql
CREATE FUNCTION fn_fattura_pdf(p_fattura_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fattura_pdf(p_fattura_id bigint)
 RETURNS TABLE(storage_key text, file_name text, mime_type character varying, sha256 character varying)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    c_chi CONSTANT text := 'shop.fn_fattura_pdf';
    v_identita  anagrafiche.identita_digitali.id%TYPE := script.fn_identita_di_sessione(c_chi);
    v_trovata   boolean := false;  -- un esito, non una colonna
BEGIN
    -- Scopo: dove sta il PDF di una fattura della veste CLIENTE della
    --   sessione: di un conto del suo perimetro, e fra quelle che il
    --   cliente legge (script.fn_scope_fattura_letta_dal_cliente).
    IF v_identita IS NOT NULL
       AND script.fn_ruolo_applicativo_di_sessione(c_chi) = 'CLIENTE'::config.ruolo_applicativo THEN
        SELECT EXISTS (
                   SELECT 1
                     FROM vendite.fatture f
                    WHERE f.id = p_fattura_id
                      AND script.fn_scope_ba_perimetro(
                              script.fn_get_identita_ba_perimetro(v_identita), f.billing_account_id)
                      AND script.fn_scope_fattura_letta_dal_cliente(f.id))
          INTO v_trovata;
    END IF;

    -- La fattura che non esiste, quella di un altro e quella non ancora
    -- inviata rispondono uguale.
    IF NOT v_trovata THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_FATTURA_NON_TROVATA',
            jsonb_build_object('campo', 'fattura_id', 'fattura_id', p_fattura_id),
            NULL::uuid,
            coalesce(p_fattura_id::text, 'NULL'));
    END IF;

    RETURN QUERY
    SELECT s.storage_key, s.file_name, s.mime_type, s.sha256
      FROM shop.fn_stampa_scaricabile('FATTURA', p_fattura_id, 'FATTURA_VENDITA') s;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_PDF_NON_DISPONIBILE',
            jsonb_build_object('documento', 'FATTURA', 'fattura_id', p_fattura_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;
END;
$function$

COMMENT ON FUNCTION shop.fn_fattura_pdf(p_fattura_id bigint)
IS 'Lettura dell''area clienti: dove sta il PDF di una fattura (storage_key), col nome del file (file_name), il tipo (mime_type) e l''impronta (sha256), per servirlo al cliente. Una riga, o un errore. La fattura e'' di un conto del perimetro della veste CLIENTE della sessione (script.fn_get_identita_ba_perimetro) ed e'' fra quelle che il cliente legge (script.fn_scope_fattura_letta_dal_cliente, la fattura inviata): di un altro, non ancora inviata, inesistente o senza una veste CLIENTE, E_FATTURA_NON_TROVATA, uguale in tutti i casi. Il file e'' quello di shop.fn_stampa_scaricabile, per il tipo FATTURA_VENDITA: una fattura che il cliente legge ma senza una stampa valida risponde E_SHOP_PDF_NON_DISPONIBILE. Non produce la stampa. Non chiede il negozio aperto: le fatture le legge anche il cliente senza negozio. SECURITY DEFINER: il cliente non legge le stampe.';
```

</div>

---
{% include-markdown "signature-core.md" %}
