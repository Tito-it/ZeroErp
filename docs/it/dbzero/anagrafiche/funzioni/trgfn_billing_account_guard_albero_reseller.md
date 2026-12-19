# ⚙️ Funzione `trgfn_billing_account_guard_albero_reseller`

```sql
CREATE FUNCTION trgfn_billing_account_guard_albero_reseller()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_billing_account_guard_albero_reseller()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- Il lavoro sta nel guard, SECURITY DEFINER: qui resta il quando.
    PERFORM anagrafiche.fn_guard_albero_ba_reseller(NEW.id);
    RETURN NULL;   -- trigger AFTER: il valore di ritorno e' ignorato
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_billing_account_guard_albero_reseller()
IS 'Trigger AFTER INSERT OR UPDATE OF parent_account_id, reseller_soggetto_ruolo_id su anagrafiche.billing_account: chiama anagrafiche.fn_guard_albero_ba_reseller sulla riga. Scatta a istruzione finita, quindi padre e figli aggiornati in una sola istruzione si giudicano allineati.';
```

</div>

---
{% include-markdown "signature-core.md" %}
