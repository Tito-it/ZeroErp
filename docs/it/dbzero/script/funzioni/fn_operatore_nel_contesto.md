{% include-markdown "it/dbzero/script/manual/fn_operatore_nel_contesto.md" %}
# ⚙️ Funzione `fn_operatore_nel_contesto`

```sql
CREATE FUNCTION fn_operatore_nel_contesto(p_auth_user_id integer, p_chi text, OUT ha_identita boolean, OUT e_super_admin boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_operatore_nel_contesto(p_auth_user_id integer, p_chi text DEFAULT NULL::text, OUT ha_identita boolean, OUT e_super_admin boolean)
 RETURNS record
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- Scopo: la premessa delle catene dei permessi di un operatore.
    --   Sessione di un'altra veste: niente identita', niente super admin.
    --   Altrimenti (sessione di operatore, o nessuna sessione): la veste
    --   OPERATORE utilizzabile della credenziale e, con quella, il super admin.
    IF script.fn_sessione_di_altra_veste(
           'OPERATORE'::config.ruolo_applicativo,
           COALESCE(p_chi, 'script.fn_operatore_nel_contesto')) THEN
        ha_identita   := false;
        e_super_admin := false;
        RETURN;
    END IF;

    ha_identita   := script.fn_has_identita_attiva(
                         p_auth_user_id,
                         'OPERATORE'::config.ruolo_applicativo);
    e_super_admin := ha_identita
                     AND script.fn_is_super_admin(p_auth_user_id);
END;
$function$

COMMENT ON FUNCTION script.fn_operatore_nel_contesto(p_auth_user_id integer, p_chi text, OUT ha_identita boolean, OUT e_super_admin boolean)
IS 'BB: i due flag di un operatore nel contesto della sessione, in una riga. ha_identita: la credenziale ha la veste OPERATORE utilizzabile (script.fn_has_identita_attiva) e la sessione non è di un''altra veste. e_super_admin: ha_identita, ed è super admin (script.fn_is_super_admin). In una sessione di un''altra veste (script.fn_sessione_di_altra_veste) sono falsi tutti e due; senza sessione rispondono per la credenziale. p_chi: chi legge, per il log e per la frase di un''eventuale veste fuori dominio (E_SCRIPT_CHIAMATA_NON_VALIDA). È la premessa di script.fn_get_permessi_effettivi_aree, script.fn_get_permessi_effettivi_azioni e script.fn_get_permessi_effettivi_oggetti. plpgsql, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
