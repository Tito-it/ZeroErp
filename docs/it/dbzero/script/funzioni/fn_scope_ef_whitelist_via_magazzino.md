{% include-markdown "it/dbzero/script/manual/fn_scope_ef_whitelist_via_magazzino.md" %}
# ⚙️ Funzione `fn_scope_ef_whitelist_via_magazzino`

```sql
CREATE FUNCTION fn_scope_ef_whitelist_via_magazzino(p_auth_user_id integer, p_magazzino_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_ef_whitelist_via_magazzino(p_auth_user_id integer, p_magazzino_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: l'utente vede l'emittente della chiave (magazzino)? La
    --   domanda su UN emittente, per chi non sta in una policy (verbi, guard,
    --   backend): la regola e' della canonica, l'emittente del risolutore.
    -- ⭐ Rev 2026-10-18 (20261018-49, D-3b-2 ondata 2): l'emittente si chiede a
    --   script.fn_resolve_emittente_fiscale_id('magazzino', ...), DEFINER, invece di
    --   leggerlo sotto la RLS del padre: una strada sola, e nessuna policy del
    --   padre rieseguita a ogni chiamata. Stesse risposte. Le policy non passano
    --   piu' di qui (20261018-50).
    SELECT script.fn_check_user_emittente_scope(
        p_auth_user_id,
        script.fn_resolve_emittente_fiscale_id('magazzino', p_magazzino_id))
$function$

COMMENT ON FUNCTION script.fn_scope_ef_whitelist_via_magazzino(p_auth_user_id integer, p_magazzino_id bigint)
IS 'Il perimetro di un magazzino, per chi non sta in una policy (verbi, guard, backend): l''utente p_auth_user_id vede l''emittente del magazzino p_magazzino_id? L''emittente lo dà script.fn_resolve_emittente_fiscale_id (''magazzino'', ...), DEFINER, la stessa strada delle policy del dominio; la regola è script.fn_check_user_emittente_scope. Magazzino inesistente: emittente NULL, quindi false a perimetro valorizzato (fail-closed). STABLE, non SECURITY DEFINER. La usano i verbi e i guard di magazzino: magazzino.fn_guard_magazzino_nel_perimetro, magazzino.fn_documento_interno_blocca, i tre verbi di registrazione, i blocchi, magazzino.fn_modifica_ubicazione, magazzino.trgfn_ubicazioni_guard_parent.';
```

</div>

---
{% include-markdown "signature-core.md" %}
