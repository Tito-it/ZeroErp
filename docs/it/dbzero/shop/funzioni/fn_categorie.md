# ⚙️ Funzione `fn_categorie`

```sql
CREATE FUNCTION fn_categorie(p_cliente_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_categorie(p_cliente_id bigint)
 RETURNS TABLE(categoria_id bigint, codice character varying, descrizione character varying, ordine integer)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_cli record;
BEGIN
    -- Scopo: le categorie con almeno un articolo che il cliente vede.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, 'shop.fn_categorie');

    RETURN QUERY
    SELECT c.id, c.codice, c.descrizione, c.ordine
      FROM shop.categorie c
     WHERE c.attivo
       AND EXISTS (SELECT 1
                     FROM shop.fn_articoli_in_vista(
                              v_cli.emittente_soggetto_ruolo_id, v_cli.utility_id) v
                     JOIN shop.articoli_vendibili_categorie avc
                       ON avc.articolo_vendibile_id = v.articolo_vendibile_id
                    WHERE avc.categoria_id = c.id)
     ORDER BY c.ordine, c.descrizione, c.id;
END;
$function$

COMMENT ON FUNCTION shop.fn_categorie(p_cliente_id bigint)
IS 'Lettura del negozio dell''area clienti: le categorie accese con almeno un articolo che il cliente vede (shop.fn_articoli_in_vista), per il filtro del catalogo. Ordine: ordine, descrizione. Parte da shop.fn_cliente_di_sessione: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO. SECURITY DEFINER: il cliente non legge le tabelle del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
