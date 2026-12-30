# ⚙️ Funzione `fn_carrello_aperto_blocca`

```sql
CREATE FUNCTION fn_carrello_aperto_blocca(p_cliente_id bigint, p_crea boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_carrello_aperto_blocca(p_cliente_id bigint, p_crea boolean)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    v_id shop.carrelli.id%TYPE;
BEGIN
    -- Scopo: il carrello aperto del cliente, bloccato fino alla fine
    --   della transazione. Se non c'e' e p_crea, nasce, con la consegna
    --   abituale gia' scelta.
    SELECT k.id INTO v_id
      FROM shop.carrelli k
     WHERE k.cliente_id = p_cliente_id
       AND k.stato = 'APERTO'
       FOR UPDATE;

    IF v_id IS NOT NULL OR NOT coalesce(p_crea, false) THEN
        RETURN v_id;
    END IF;

    -- Due nascite insieme: l'indice unico ne lascia una, e la lettura
    -- qui sotto aspetta l'altra.
    WITH abituale AS MATERIALIZED (
        SELECT a.origine, a.indirizzo_id FROM shop.fn_consegna_abituale(p_cliente_id) a
    )
    INSERT INTO shop.carrelli (cliente_id, consegna_indirizzo_id, consegna_indirizzo_soggetto_id)
    SELECT p_cliente_id,
           (SELECT a.indirizzo_id FROM abituale a WHERE a.origine = 'RUOLO'),
           (SELECT a.indirizzo_id FROM abituale a WHERE a.origine = 'SOGGETTO')
    ON CONFLICT (cliente_id) WHERE stato = 'APERTO' DO NOTHING;

    SELECT k.id INTO v_id
      FROM shop.carrelli k
     WHERE k.cliente_id = p_cliente_id
       AND k.stato = 'APERTO'
       FOR UPDATE;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION shop.fn_carrello_aperto_blocca(p_cliente_id bigint, p_crea boolean)
IS 'Il carrello aperto di un cliente, bloccato (FOR UPDATE) fino alla fine della transazione: e'' il primo passo di ogni verbo del carrello, cosi'' due gesti insieme sullo stesso carrello vanno in fila. Con p_crea il carrello che non c''e'' nasce, con la consegna abituale del cliente gia'' scelta (shop.fn_consegna_abituale; senza consegna se l''anagrafica non ne ha una): da li'' il cliente la cambia per quell''ordine con shop.fn_carrello_consegna. Un carrello che c''e'' gia'' non si tocca. Due nascite insieme ne lasciano uno solo (indice unico sul carrello aperto del cliente). Rende l''id, o NULL se non c''e'' e non si crea. INVOKER: gira dentro i verbi SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
