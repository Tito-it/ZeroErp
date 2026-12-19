# ⚙️ Funzione `fn_reseller_del_billing_account`

```sql
CREATE FUNCTION fn_reseller_del_billing_account(p_billing_account_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_reseller_del_billing_account(p_billing_account_id bigint)
 RETURNS bigint
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    SELECT ba.reseller_soggetto_ruolo_id
      FROM anagrafiche.billing_account ba
     WHERE ba.id = p_billing_account_id;
$function$

COMMENT ON FUNCTION anagrafiche.fn_reseller_del_billing_account(p_billing_account_id bigint)
IS 'Il reseller di un billing account (anagrafiche.billing_account.reseller_soggetto_ruolo_id), letto fuori dalla row level security: un padre fuori dal perimetro di chi scrive ha il suo reseller anche per lui. NULL se il billing account non ha reseller o non esiste. La legge il trigger che da'' al figlio il reseller del padre (anagrafiche.trgfn_billing_account_reseller_dal_padre). SECURITY DEFINER, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
