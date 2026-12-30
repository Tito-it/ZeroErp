# ⚙️ Funzione `fn_immagine`

```sql
CREATE FUNCTION fn_immagine(p_cliente_id bigint, p_immagine_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_immagine(p_cliente_id bigint, p_immagine_id bigint)
 RETURNS TABLE(storage_key text, mime_type character varying, sha256 character varying)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    v_cli record;
BEGIN
    -- Scopo: dove sta il file di un'immagine, se il cliente ne vede
    --   l'articolo nel negozio.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, 'shop.fn_immagine');

    RETURN QUERY
    SELECT i.storage_key, i.mime_type, i.sha256
      FROM catalogo.articoli_immagini i
     WHERE i.id = p_immagine_id
       AND shop.fn_articolo_in_vista(
               v_cli.emittente_soggetto_ruolo_id, v_cli.utility_id, i.articolo_id);

    -- L'immagine che non c'e' e quella di un articolo che non si vede
    -- rispondono uguale.
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', 'shop.fn_immagine', 'E_ARTICOLO_IMMAGINE_NON_TROVATA',
            jsonb_build_object('campo', 'immagine_id',
                               'cliente_id', p_cliente_id,
                               'immagine_id', p_immagine_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;
END;
$function$

COMMENT ON FUNCTION shop.fn_immagine(p_cliente_id bigint, p_immagine_id bigint)
IS 'Lettura del negozio dell''area clienti: dove sta il file di un''immagine (storage_key), col suo tipo (mime_type) e la sua impronta (sha256), per servirlo al cliente. Una riga, o un errore. L''immagine deve essere di un articolo che il cliente vede (shop.fn_articolo_in_vista): altrimenti E_ARTICOLO_IMMAGINE_NON_TROVATA, uguale per quella che non esiste. Non calcola prezzi. Parte da shop.fn_cliente_di_sessione: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO. SECURITY DEFINER: il cliente non legge le immagini del catalogo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
