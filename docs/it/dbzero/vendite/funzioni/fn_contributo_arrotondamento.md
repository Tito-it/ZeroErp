{% include-markdown "it/dbzero/vendite/manual/fn_contributo_arrotondamento.md" %}
# ⚙️ Funzione `fn_contributo_arrotondamento`

```sql
CREATE FUNCTION fn_contributo_arrotondamento(p_arrotondamento_precedente numeric, p_arrotondamento_attuale numeric)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_contributo_arrotondamento(p_arrotondamento_precedente numeric, p_arrotondamento_attuale numeric)
 RETURNS numeric
 LANGUAGE sql
 IMMUTABLE
AS $function$
    SELECT COALESCE(p_arrotondamento_precedente, 0) + COALESCE(p_arrotondamento_attuale, 0)
$function$

COMMENT ON FUNCTION vendite.fn_contributo_arrotondamento(p_arrotondamento_precedente numeric, p_arrotondamento_attuale numeric)
IS 'Il contributo di una fattura al saldo degli arrotondamenti del suo ambito: arrotondamento precedente piu'' attuale, cioe'' il totale a pagare meno il totale documento e i fondi. Positivo: la fattura ha chiesto piu'' del dovuto; negativo: meno. Un importo vuoto vale zero. E'' la quota che entra in vendite.fatture_arrotondamenti_scope e che ne esce quando la fattura si svuota. La leggono vendite.fn_ricalcola_totali_fattura, vendite.fn_svuota_fatture_by_ids e vendite.fn_fatture_legami. IMMUTABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
