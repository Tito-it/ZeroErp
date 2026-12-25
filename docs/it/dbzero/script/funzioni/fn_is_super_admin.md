{% include-markdown "it/dbzero/script/manual/fn_is_super_admin.md" %}
# ⚙️ Funzione `fn_is_super_admin`

```sql
CREATE FUNCTION fn_is_super_admin(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_is_super_admin(p_auth_user_id integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: la credenziale e' super admin, nel contesto della sessione.
    --   In una sessione di un'altra veste (portale, area clienti) no: il
    --   bypass del super admin non vale li'.
    --   In una sessione di operatore, o senza sessione (processi, pgTAP,
    --   psql), risponde la credenziale: script.fn_is_super_admin_account.
    SELECT CASE
        WHEN script.fn_sessione_di_altra_veste(
                 'OPERATORE'::config.ruolo_applicativo,
                 'script.fn_is_super_admin')
            THEN false
        ELSE script.fn_is_super_admin_account(p_auth_user_id)
    END;
$function$

COMMENT ON FUNCTION script.fn_is_super_admin(p_auth_user_id integer)
IS 'La credenziale è super admin, nel contesto della sessione. In una sessione di un''altra veste (script.fn_sessione_di_altra_veste: portale, area clienti) risponde false, perché il bypass del super admin non vale lì. In una sessione di operatore, o senza sessione (processi, pgTAP, psql), risponde script.fn_is_super_admin_account: la credenziale ha una veste OPERATORE con un binding SUPER_ADMIN attivo. Una veste di sessione fuori dall''enum dà E_SCRIPT_CHIAMATA_NON_VALIDA. LANGUAGE sql, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
