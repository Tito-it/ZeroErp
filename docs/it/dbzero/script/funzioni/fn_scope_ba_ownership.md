{% include-markdown "it/dbzero/script/manual/fn_scope_ba_ownership.md" %}
# ⚙️ Funzione `fn_scope_ba_ownership`

```sql
CREATE FUNCTION fn_scope_ba_ownership(p_identita_id bigint, p_billing_account_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_ba_ownership(p_identita_id bigint, p_billing_account_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- L'identita' (veste CLIENTE utilizzabile oggi) vede il conto? La
    --   domanda su UNA riga, con la regola delle policy: il conto sta fra
    --   i conti della veste. Fail-closed: identita' o conto NULL o
    --   inesistenti, o un'altra veste -> false.
    SELECT script.fn_scope_ba_perimetro(
        script.fn_get_identita_ba_perimetro(p_identita_id),
        p_billing_account_id)
$function$

COMMENT ON FUNCTION script.fn_scope_ba_ownership(p_identita_id bigint, p_billing_account_id bigint)
IS 'La regola BA_OWNERSHIP (catalogo config.scope_policy) per un conto: true se l''identita'' e'' una veste CLIENTE utilizzabile oggi e il conto e'' fra i suoi conti, cioe'' i conti del cliente con l''azienda della veste. Compone i building block delle policy (script.fn_get_identita_ba_perimetro, script.fn_scope_ba_perimetro); le policy non passano di qui, calcolano il perimetro una volta per istruzione. Fail-closed: identita'' o conto NULL o inesistenti, o un''altra veste, danno false. STABLE, COST 5000.';
```

</div>

---
{% include-markdown "signature-core.md" %}
