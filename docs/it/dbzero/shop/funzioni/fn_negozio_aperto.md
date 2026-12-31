# ⚙️ Funzione `fn_negozio_aperto`

```sql
CREATE FUNCTION fn_negozio_aperto(p_cliente_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_negozio_aperto(p_cliente_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: il negozio e' aperto per questo cliente? Tre condizioni:
    --   il cliente e' in fornitura alla data operativa; l'utility della
    --   sua azienda ha il negozio; l'azienda non e' spenta ne' ritirata.
    --   Mai NULL.
    SELECT EXISTS (
        SELECT 1
          FROM anagrafiche.clienti c
          JOIN config.stati_cliente s
            ON s.id = c.stato_cliente_id
           AND s.fornitura
          JOIN anagrafiche.emittenti_fiscali_utilities efu
            ON efu.emittente_soggetto_ruolo_id
               = script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id)
           AND efu.utility_id = c.utility_id
           AND efu.aperta_negozio
          JOIN anagrafiche.emittenti_fiscali ef
            ON ef.soggetto_ruolo_id = efu.emittente_soggetto_ruolo_id
           AND ef.attivo
           AND NOT script.fn_e_obsoleto(ef.obsoleto_dal)
         WHERE c.id = p_cliente_id
           AND c.periodo @> script.fn_data_operativa())
$function$

COMMENT ON FUNCTION shop.fn_negozio_aperto(p_cliente_id bigint)
IS 'Il negozio dell''area clienti e'' aperto per questo cliente? Vero se il cliente e'' in fornitura alla data operativa (stato con config.stati_cliente.fornitura e data dentro il suo periodo: il sospeso compra, il chiuso compra fino alla chiusura), l''utility della sua azienda ha il negozio (anagrafiche.emittenti_fiscali_utilities.aperta_negozio) e l''azienda non e'' spenta ne'' ritirata. Mai NULL: cliente assente, falso. L''azienda e'' quella del conto del cliente, letta a ogni chiamata. Sede unica della regola: la leggono shop.fn_cliente_di_sessione, e con lei ogni lettura e ogni verbo del cliente, e shop.fn_clienti_negozio. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
