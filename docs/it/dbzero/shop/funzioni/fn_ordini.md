# ⚙️ Funzione `fn_ordini`

```sql
CREATE FUNCTION fn_ordini(p_limite integer, p_salta integer, p_dal date, p_al date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_ordini(p_limite integer DEFAULT 50, p_salta integer DEFAULT 0, p_dal date DEFAULT NULL::date, p_al date DEFAULT NULL::date)
 RETURNS TABLE(ordine_id bigint, numero character varying, data date, stato character varying, stato_descrizione character varying, cliente_id bigint, utility_descrizione character varying, fornitura_indirizzo text, totale_con_iva numeric, canale_origine config.canale_origine, totale_righe bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Il periodo filtra l'elenco gia' ristretto al perimetro della veste,
    -- reso da una funzione: qui non c'e' un indice da perdere.
    -- Il canale si legge dall'ordine, per chiave: il perimetro resta di
    -- shop.fn_ordini_del_cliente.
    SELECT o.ordine_id, o.numero, o.data, o.stato, o.stato_descrizione,
           o.cliente_id, o.utility_descrizione, o.fornitura_indirizzo,
           o.totale_con_iva, t.canale_origine, count(*) OVER ()
      FROM shop.fn_ordini_del_cliente('shop.fn_ordini') o
      JOIN vendite.ordini t ON t.id = o.ordine_id
     WHERE (p_dal IS NULL OR o.data >= p_dal)
       AND (p_al  IS NULL OR o.data <= p_al)
     ORDER BY o.anno DESC NULLS LAST, o.serie, o.progressivo DESC NULLS LAST, o.ordine_id DESC
     LIMIT  least(greatest(coalesce(p_limite, 50), 1), 200)
     OFFSET greatest(coalesce(p_salta, 0), 0)
$function$

COMMENT ON FUNCTION shop.fn_ordini(p_limite integer, p_salta integer, p_dal date, p_al date)
IS 'Lettura del negozio dell''area clienti, «I miei ordini»: una pagina degli ordini di tutti i clienti della veste CLIENTE della sessione (shop.fn_ordini_del_cliente), col cliente accanto: ordine_id, numero, data, stato, stato_descrizione, cliente_id, utility_descrizione, fornitura_indirizzo, totale_con_iva, canale_origine (da dove e'' nato l''ordine, il valore di config.canale_origine: SHOP per quello confermato dal cliente nel negozio, un altro valore per quello scritto da un operatore), e totale_righe ripetuto. p_dal e p_al, facoltativi, tengono i soli ordini con la data nel periodo, estremi compresi; uno solo dei due lascia aperto l''altro capo. totale_righe conta gli ordini del periodo, non quelli della pagina. Dal piu'' recente: anno, serie, progressivo. p_limite da 1 a 200, predefinito 50. Non chiede il negozio aperto. Zero righe senza una veste CLIENTE. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
