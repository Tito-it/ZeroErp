# ⚙️ Funzione `fn_scope_ordine_letto_dal_cliente`

```sql
CREATE FUNCTION fn_scope_ordine_letto_dal_cliente(p_stato_doc_ordine_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_ordine_letto_dal_cliente(p_stato_doc_ordine_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: un ordine in questo stato e' fra quelli che la veste
    --   CLIENTE legge? Si': fuori dallo stato in cui l'ordine nasce.
    --   Stato nullo o che il vocabolario non ha: false.
    SELECT EXISTS (
        SELECT 1
          FROM config.stati_doc_ordini s
         WHERE s.id = p_stato_doc_ordine_id
           AND NOT s.iniziale)
$function$

COMMENT ON FUNCTION script.fn_scope_ordine_letto_dal_cliente(p_stato_doc_ordine_id bigint)
IS 'Un ordine in questo stato e'' fra quelli che la veste CLIENTE legge? Si'' quando lo stato non e'' quello in cui l''ordine nasce (config.stati_doc_ordini.iniziale): la bozza e'' dell''operatore, gli altri stati il cliente li legge, l''annullato compreso. Riceve lo stato e non l''ordine: chi chiama ha gia'' la riga. Non guarda di chi e'' l''ordine: il conto lo giudica chi chiama, con script.fn_scope_ba_perimetro. Sede unica della regola: la chiedono la policy rls_ordini_cliente_ownership, script.fn_resolve_controparte_ba_id per le tabelle figlie e shop.fn_ordini_del_cliente. Stato nullo o che il vocabolario non ha: false. STABLE, COST 5000, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
