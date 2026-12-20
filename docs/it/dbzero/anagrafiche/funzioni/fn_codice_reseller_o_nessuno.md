# ⚙️ Funzione `fn_codice_reseller_o_nessuno`

```sql
CREATE FUNCTION fn_codice_reseller_o_nessuno(p_reseller_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_codice_reseller_o_nessuno(p_reseller_id bigint)
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
    SELECT CASE
               WHEN p_reseller_id IS NULL THEN 'nessuno'
               ELSE COALESCE((SELECT r.codice::text
                                FROM anagrafiche.resellers r
                               WHERE r.id = p_reseller_id),
                             p_reseller_id::text)
           END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_codice_reseller_o_nessuno(p_reseller_id bigint)
IS 'Il codice del reseller per la frase di un rifiuto: «nessuno» se la riga e'' NULL, il codice della riga di anagrafiche.resellers, o il suo id se non la si vede. Non solleva. La usa anagrafiche.fn_guard_albero_ba_reseller, DEFINER, che vede tutte le righe. STABLE, INVOKER: chiamata da chi e'' filtrato, legge sotto la row level security del reseller.';
```

</div>

---
{% include-markdown "signature-core.md" %}
