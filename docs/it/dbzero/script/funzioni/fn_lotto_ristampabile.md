{% include-markdown "it/dbzero/script/manual/fn_lotto_ristampabile.md" %}
# ⚙️ Funzione `fn_lotto_ristampabile`

```sql
CREATE FUNCTION fn_lotto_ristampabile(p_stato_doc_fiscale_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_lotto_ristampabile(p_stato_doc_fiscale_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT (EXISTS ( SELECT 1
            FROM config.stati_doc_fiscale s
           WHERE ((s.id = fn_lotto_ristampabile.p_stato_doc_fiscale_id) AND (s.applica_lotto IS TRUE) AND (s.congela_fiscale IS TRUE) AND (s.is_abortito IS FALSE)))) AS "exists";
END

COMMENT ON FUNCTION script.fn_lotto_ristampabile(p_stato_doc_fiscale_id bigint)
IS 'In questo stato un lotto di fatturazione si ristampa? true quando le sue fatture sono numerate: lo stato si applica al lotto (applica_lotto), congela il fiscale (congela_fiscale) e non e'' quello d''annullo (is_abortito), che congela anche un lotto mai numerato. false per uno stato assente o NULL. La ristampa non e'' un passaggio della matrice: stampare e'' leggere. La legge la capability script.fn_available_actions_lotto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
