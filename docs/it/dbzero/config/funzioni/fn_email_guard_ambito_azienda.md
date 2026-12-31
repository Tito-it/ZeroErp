{% include-markdown "it/dbzero/config/manual/fn_email_guard_ambito_azienda.md" %}
# ⚙️ Funzione `fn_email_guard_ambito_azienda`

```sql
CREATE FUNCTION fn_email_guard_ambito_azienda(p_auth_user_id integer, p_chi text, p_dettagli jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_guard_ambito_azienda(p_auth_user_id integer, p_chi text, p_dettagli jsonb DEFAULT '{}'::jsonb)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- Scopo: la mail d'azienda (ambito AZIENDA) la prepara il processo che
    --   manda le mail del negozio, mai una persona: una persona scrive a nome
    --   del suo reparto o suo.
    IF script.fn_scope_identita_processo(p_auth_user_id, 'invia_conferme_negozio') IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_EMAIL_BOZZA_AMBITO_NON_AMMESSO',
            COALESCE(p_dettagli, '{}'::jsonb) || jsonb_build_object('ambito', 'AZIENDA'),
            NULL::uuid,
            'AZIENDA');
    END IF;
END
$function$

COMMENT ON FUNCTION config.fn_email_guard_ambito_azienda(p_auth_user_id integer, p_chi text, p_dettagli jsonb)
IS 'La porta dell''ambito AZIENDA di una bozza di mail: passa l''identita'' viva del processo invia_conferme_negozio (script.fn_scope_identita_processo), che manda al cliente le mail del negozio a nome dell''azienda. Ogni altro, anche con l''azione invia_email e anche il super admin: E_EMAIL_BOZZA_AMBITO_NON_AMMESSO, perche'' una persona scrive a nome del suo reparto o suo. La chiamano config.fn_email_bozza_crea, dove la bozza nasce, e config.fn_email_ambito_bozza, dove l''ambito si chiede o si cambia. p_chi e p_dettagli sono il verbo che chiama e il contesto dell''errore. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
