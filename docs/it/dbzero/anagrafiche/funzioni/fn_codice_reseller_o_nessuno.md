# ⚙️ Funzione `fn_codice_reseller_o_nessuno`

```sql
CREATE FUNCTION fn_codice_reseller_o_nessuno(p_reseller_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_codice_reseller_o_nessuno(p_reseller_soggetto_ruolo_id bigint)
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
    SELECT CASE
               WHEN p_reseller_soggetto_ruolo_id IS NULL THEN 'nessuno'
               ELSE COALESCE((SELECT r.codice::text
                                FROM anagrafiche.resellers r
                               WHERE r.soggetto_ruolo_id = p_reseller_soggetto_ruolo_id),
                             p_reseller_soggetto_ruolo_id::text)
           END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_codice_reseller_o_nessuno(p_reseller_soggetto_ruolo_id bigint)
IS 'Il codice del reseller per la frase di un rifiuto: «nessuno» se il ruolo e'' NULL, il codice di anagrafiche.resellers, o l''id del ruolo se la riga non c''e''. Non solleva. La usa anagrafiche.fn_guard_albero_ba_reseller. STABLE, INVOKER: anagrafiche.resellers non ha row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
