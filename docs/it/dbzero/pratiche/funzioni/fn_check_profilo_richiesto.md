{% include-markdown "it/dbzero/pratiche/manual/fn_check_profilo_richiesto.md" %}
# ⚙️ Funzione `fn_check_profilo_richiesto`

```sql
CREATE FUNCTION fn_check_profilo_richiesto(p_profilo_richiesto config.tipo_profilo_accesso, p_risorsa_umana_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_check_profilo_richiesto(p_profilo_richiesto config.tipo_profilo_accesso, p_risorsa_umana_id bigint)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
BEGIN
    -- Scopo: la risorsa umana ha il profilo che lo step chiede? Senza un
    --   profilo chiesto, si'. Mai NULL.
    IF p_profilo_richiesto IS NULL THEN
        RETURN true;
    END IF;
    -- L'unico profilo ammesso (chk_template_flussi_profilo_richiesto).
    RETURN p_profilo_richiesto = 'SUPER_ADMIN'::config.tipo_profilo_accesso
       AND coalesce(script.fn_is_super_admin_account(
               script.fn_get_auth_user_id_for_risorsa_umana(p_risorsa_umana_id)), false);
END;
$function$

COMMENT ON FUNCTION pratiche.fn_check_profilo_richiesto(p_profilo_richiesto config.tipo_profilo_accesso, p_risorsa_umana_id bigint)
IS 'Check: la risorsa umana ha il profilo che lo step chiede (pratiche.template_flussi.profilo_richiesto)? Senza un profilo chiesto risponde vero; con SUPER_ADMIN lo chiede a script.fn_is_super_admin_account sulla credenziale della risorsa. Non risponde mai NULL e non solleva. La leggono il guard pratiche.trgfn_flussi_guard_profilo_richiesto, che rifiuta l''assegnazione, e pratiche.fn_coda_lavoro_operatore, che non propone lo step: una regola sola. SECURITY DEFINER: la veste e i suoi profili sono sotto la row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
