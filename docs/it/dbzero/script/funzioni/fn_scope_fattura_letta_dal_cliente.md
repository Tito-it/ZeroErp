# ⚙️ Funzione `fn_scope_fattura_letta_dal_cliente`

```sql
CREATE FUNCTION fn_scope_fattura_letta_dal_cliente(p_fattura_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_fattura_letta_dal_cliente(p_fattura_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER COST 5000
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: la fattura e' fra quelle che la veste CLIENTE legge?
    --   Si': quando e' inviata, cioe' quando il suo ultimo tentativo
    --   di invio e' inviato o consegnato. E' la regola con cui esce il
    --   suo PDF, e non si riscrive: vendite.fn_fattura_inviata_sdi.
    --   Fattura nulla o inesistente: false.
    SELECT vendite.fn_fattura_inviata_sdi(p_fattura_id)
$function$

COMMENT ON FUNCTION script.fn_scope_fattura_letta_dal_cliente(p_fattura_id bigint)
IS 'La fattura e'' fra quelle che la veste CLIENTE legge? Si'' quando e'' inviata: il suo ultimo tentativo di invio (vendite.fatture_sdi) e'' inviato o consegnato, la regola di vendite.fn_fattura_inviata_sdi, la stessa con cui esce il suo PDF. Fino ad allora il numero si puo'' liberare e la fattura puo'' cambiare: il cliente non la trova, ne'' lei ne'' le sue righe, rate, incassi e note. Una fattura scartata dopo l''invio non e'' inviata: esce dall''elenco e torna quando e'' rispedita. Non guarda di chi e'' la fattura: il conto lo giudica chi chiama, con script.fn_scope_ba_perimetro. Sede unica della regola: la chiedono la policy rls_fatture_ba_ownership, script.fn_resolve_controparte_ba_id per le tabelle figlie, e le letture dell''area clienti che girano da proprietario. Fattura nulla o inesistente: false. SECURITY DEFINER: chiamata dalla policy della fattura legge i tentativi senza passare dalla loro policy, che risale alla fattura. STABLE, COST 5000, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
