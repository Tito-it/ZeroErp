# ⚙️ Funzione `fn_guard_processo_invio`

```sql
CREATE FUNCTION fn_guard_processo_invio(p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_guard_processo_invio(p_chi text)
 RETURNS integer
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE := script.fn_utente_di_sessione(p_chi);
BEGIN
    -- Scopo: la sessione e' l'identita' viva del processo che manda le mail
    --   del negozio. Rende l'utente.
    IF script.fn_scope_identita_processo(v_utente, 'invia_conferme_negozio') IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', p_chi, 'E_PERMESSO_NEGATO',
            jsonb_build_object('processo', 'invia_conferme_negozio',
                               'auth_user_id', v_utente),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN v_utente;
END
$function$

COMMENT ON FUNCTION shop.fn_guard_processo_invio(p_chi text)
IS 'La porta dei verbi del processo invia_conferme_negozio: la sessione e'' la sua identita'' viva (script.fn_scope_identita_processo), altrimenti E_PERMESSO_NEGATO. Rende l''utente di sessione. Interna: la chiamano la lettura del lavoro e i tre verbi dell''esito.';
```

</div>

---
{% include-markdown "signature-core.md" %}
