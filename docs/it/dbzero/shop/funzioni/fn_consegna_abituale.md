# ⚙️ Funzione `fn_consegna_abituale`

```sql
CREATE FUNCTION fn_consegna_abituale(p_cliente_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_consegna_abituale(p_cliente_id bigint)
 RETURNS TABLE(origine text, indirizzo_id bigint, indirizzo text, scelta boolean)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: dove un cliente si fa consegnare di solito. L'indirizzo che ha
    --   scelto, se e' ancora fra quelli ammessi; altrimenti quello che
    --   l'anagrafica risolve. Una riga, o nessuna.
    SELECT c.origine, c.indirizzo_id, c.indirizzo, a.id IS NOT NULL
      FROM shop.fn_cliente_contesto(p_cliente_id) x
     CROSS JOIN LATERAL shop.fn_indirizzi_consegna_candidati(
                    x.soggetto_ruolo_id, x.soggetto_id, x.istanza_utility_id) c
      LEFT JOIN shop.consegne_abituali a
        ON a.cliente_id = x.cliente_id
       AND (   (c.origine = 'RUOLO'    AND a.indirizzo_id          = c.indirizzo_id)
            OR (c.origine = 'SOGGETTO' AND a.indirizzo_soggetto_id = c.indirizzo_id))
     WHERE a.id IS NOT NULL
        OR c.risolta
     ORDER BY (a.id IS NOT NULL) DESC, c.origine, c.indirizzo_id
     LIMIT 1
$function$

COMMENT ON FUNCTION shop.fn_consegna_abituale(p_cliente_id bigint)
IS 'La consegna abituale di un cliente nel negozio dell''area clienti: una riga, o nessuna se l''anagrafica non ha un indirizzo di consegna. E'' l''indirizzo che il cliente ha scelto (shop.consegne_abituali), e allora scelta e'' vero, purche'' sia ancora fra quelli ammessi (shop.fn_indirizzi_consegna_candidati); altrimenti quello che un ordine scritto a mano risolverebbe dall''anagrafica, e scelta e'' falso. Rende la coppia origine (RUOLO o SOGGETTO) e indirizzo_id, e il testo gia'' composto. La leggono shop.fn_carrello_aperto_blocca, per il carrello che nasce, e shop.fn_forniture_del_cliente. Non guarda chi chiede. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
