# ⚙️ Funzione `fn_carrello_consegna`

```sql
CREATE FUNCTION fn_carrello_consegna(p_cliente_id bigint, p_origine text, p_indirizzo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_carrello_consegna(p_cliente_id bigint, p_origine text, p_indirizzo_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_carrello_consegna';
    v_cli      record;
    v_carrello shop.carrelli.id%TYPE;
BEGIN
    -- Scopo: sceglie l'indirizzo di consegna del carrello, fra quelli
    --   ammessi per il cliente.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, c_chi);

    IF NOT EXISTS (SELECT 1
                     FROM shop.fn_indirizzi_consegna_candidati(
                              v_cli.soggetto_ruolo_id, v_cli.soggetto_id,
                              v_cli.istanza_utility_id) c
                    WHERE c.origine = p_origine
                      AND c.indirizzo_id = p_indirizzo_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_SHOP_INDIRIZZO_NON_AMMESSO',
            jsonb_build_object('campo', 'indirizzo_id',
                               'cliente_id', p_cliente_id,
                               'origine', p_origine,
                               'indirizzo_id', p_indirizzo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    v_carrello := shop.fn_carrello_aperto_blocca(v_cli.cliente_id, true);

    UPDATE shop.carrelli k
       SET consegna_indirizzo_id          = CASE WHEN p_origine = 'RUOLO'    THEN p_indirizzo_id END,
           consegna_indirizzo_soggetto_id = CASE WHEN p_origine = 'SOGGETTO' THEN p_indirizzo_id END
     WHERE k.id = v_carrello;

    RETURN shop.fn_carrello_componi(p_cliente_id, c_chi);
END;
$function$

COMMENT ON FUNCTION shop.fn_carrello_consegna(p_cliente_id bigint, p_origine text, p_indirizzo_id bigint)
IS 'Verbo del negozio dell''area clienti: sceglie l''indirizzo di consegna del carrello. La chiave e'' la coppia p_origine (RUOLO o SOGGETTO) e p_indirizzo_id, come la rende shop.fn_indirizzi_consegna. Il carrello nasce se non c''e''. Rende il carrello nella forma di shop.fn_carrello. Errori: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO; E_SHOP_INDIRIZZO_NON_AMMESSO (non e'' fra gli indirizzi di shop.fn_indirizzi_consegna_candidati: di un altro, inesistente, o chiave vuota). SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
