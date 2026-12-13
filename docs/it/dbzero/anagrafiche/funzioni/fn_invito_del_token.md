{% include-markdown "it/dbzero/anagrafiche/manual/fn_invito_del_token.md" %}
# ⚙️ Funzione `fn_invito_del_token`

```sql
CREATE FUNCTION fn_invito_del_token(p_token_hash character varying, p_tipi text[])
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_invito_del_token(p_token_hash character varying, p_tipi text[])
 RETURNS TABLE(auth_user_id integer, identita_id bigint, tipo character varying)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Rendere credenziale, veste e tipo del link d'invito
    --   p_token_hash, se e' di uno dei tipi p_tipi, senza
    --   consumarlo.
    --
    -- Regole:
    --   - token che non vale, o senza veste: zero righe;
    --   - tipi mancanti: E_SCRIPT_CHIAMATA_NON_VALIDA, da
    --     config.fn_leggi_token.
    -- =========================================================
    RETURN QUERY
    SELECT t.auth_user_id, t.identita_id, t.tipo
      FROM config.fn_leggi_token(p_token_hash, p_tipi) t
     WHERE t.identita_id IS NOT NULL;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_invito_del_token(p_token_hash character varying, p_tipi text[])
IS 'Lettura del link dell''invito di una veste, senza consumarlo: la credenziale, la veste e il tipo del token, se e'' di uno dei tipi della porta (p_tipi) e porta una veste. Il token che non vale (scaduto, usato, inesistente, di un altro tipo, senza veste) rende zero righe. E'' un suggerimento alla pagina: l''accettazione (anagrafiche.fn_accetta_invito_veste) rilegge tutto sotto il suo lucchetto. Tipi mancanti: E_SCRIPT_CHIAMATA_NON_VALIDA. SECURITY DEFINER, search_path fissato, senza guard di permesso: la richiesta e'' anonima e il permesso e'' il token. Riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
