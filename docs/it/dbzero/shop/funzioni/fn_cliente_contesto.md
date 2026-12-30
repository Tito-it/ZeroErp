# ⚙️ Funzione `fn_cliente_contesto`

```sql
CREATE FUNCTION fn_cliente_contesto(p_cliente_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_cliente_contesto(p_cliente_id bigint)
 RETURNS TABLE(cliente_id bigint, billing_account_id bigint, utility_id integer, emittente_soggetto_ruolo_id bigint, emittente_fiscale_id bigint, soggetto_ruolo_id bigint, soggetto_id uuid, istanza_utility_id bigint)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: il contesto di vendita di un cliente. Non guarda chi chiede.
    SELECT c.id, c.billing_account_id, c.utility_id,
           e.emittente_soggetto_ruolo_id, ef.id,
           c.soggetto_ruolo_id, sr.soggetto_id, c.istanza_utility_id
      FROM anagrafiche.clienti c
      JOIN anagrafiche.soggetti_ruoli sr ON sr.id = c.soggetto_ruolo_id
     CROSS JOIN LATERAL (SELECT script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id)
                                AS emittente_soggetto_ruolo_id) e
      LEFT JOIN anagrafiche.emittenti_fiscali ef ON ef.soggetto_ruolo_id = e.emittente_soggetto_ruolo_id
     WHERE c.id = p_cliente_id
$function$

COMMENT ON FUNCTION shop.fn_cliente_contesto(p_cliente_id bigint)
IS 'Il contesto di vendita di un cliente nel negozio: conto, utility, azienda (soggetto-ruolo, da script.fn_get_ba_emittente_sr_id_installazione, ed emittente fiscale), ruolo, soggetto, istanza. Una riga, o nessuna se il cliente non c''e''. Non guarda chi chiede: lo decide chi la chiama, shop.fn_cliente_di_sessione per la veste CLIENTE e i verbi dell''operatore per il perimetro delle aziende. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
