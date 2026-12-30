# ⚙️ Funzione `fn_forniture`

```sql
CREATE FUNCTION fn_forniture()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_forniture()
 RETURNS TABLE(cliente_id bigint, utility_id integer, utility_descrizione character varying, fornitura_indirizzo text, consegna_origine text, consegna_indirizzo_id bigint, consegna_indirizzo text, consegna_scelta boolean, consegna_modificabile boolean, fatturazione_indirizzo text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    SELECT f.cliente_id, f.utility_id, f.utility_descrizione, f.fornitura_indirizzo,
           f.consegna_origine, f.consegna_indirizzo_id, f.consegna_indirizzo,
           f.consegna_scelta, f.consegna_modificabile, f.fatturazione_indirizzo
      FROM shop.fn_forniture_del_cliente('shop.fn_forniture') f
$function$

COMMENT ON FUNCTION shop.fn_forniture()
IS 'Lettura dell''area clienti, «Le tue forniture»: le forniture della veste CLIENTE della sessione, nella forma di shop.fn_forniture_del_cliente: cliente_id, utility_id, utility_descrizione, fornitura_indirizzo, la consegna abituale (consegna_origine, consegna_indirizzo_id, consegna_indirizzo, consegna_scelta, consegna_modificabile) e fatturazione_indirizzo, che il cliente legge e non cambia. Non chiede il negozio aperto. Zero righe senza una veste CLIENTE. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
