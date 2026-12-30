# ⚙️ Funzione `fn_indirizzi_consegna`

```sql
CREATE FUNCTION fn_indirizzi_consegna(p_cliente_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_indirizzi_consegna(p_cliente_id bigint)
 RETURNS TABLE(origine text, indirizzo_id bigint, tipo_codice character varying, tipo_descrizione text, indirizzo text, scelto boolean)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_cli record;
BEGIN
    -- Scopo: gli indirizzi fra cui il cliente sceglie la consegna, con
    --   quello che ha scelto nel carrello aperto.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, 'shop.fn_indirizzi_consegna');

    RETURN QUERY
    SELECT c.origine, c.indirizzo_id, t.codice_interno, t.descrizione, c.indirizzo,
           EXISTS (SELECT 1
                     FROM shop.carrelli k
                    WHERE k.cliente_id = v_cli.cliente_id
                      AND k.stato = 'APERTO'
                      AND CASE c.origine
                              WHEN 'RUOLO' THEN k.consegna_indirizzo_id = c.indirizzo_id
                              ELSE k.consegna_indirizzo_soggetto_id = c.indirizzo_id
                          END)
      FROM shop.fn_indirizzi_consegna_candidati(
               v_cli.soggetto_ruolo_id, v_cli.soggetto_id, v_cli.istanza_utility_id) c
      JOIN config.tipi_indirizzi t ON t.id = c.tipo_indirizzo_id
     ORDER BY t.descrizione, c.indirizzo, c.indirizzo_id;
END;
$function$

COMMENT ON FUNCTION shop.fn_indirizzi_consegna(p_cliente_id bigint)
IS 'Lettura del negozio dell''area clienti: gli indirizzi fra cui il cliente sceglie la consegna (shop.fn_indirizzi_consegna_candidati), ciascuno con origine (RUOLO o SOGGETTO) e indirizzo_id, che insieme sono la chiave da passare a shop.fn_carrello_consegna, il tipo, il testo gia'' composto e scelto, vero per quello scelto nel carrello aperto. Parte da shop.fn_cliente_di_sessione: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
