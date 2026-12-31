# ⚙️ Funzione `fn_articoli_in_vista`

```sql
CREATE FUNCTION fn_articoli_in_vista(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer, p_articolo_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_articoli_in_vista(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer, p_articolo_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(articolo_id uuid, articolo_vendibile_id bigint, omaggio boolean)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_oggi     date  := script.fn_data_operativa();
    v_contesto jsonb := script.fn_articolo_riga_contesto('ORDINE_VENDITA', NULL::bigint);
BEGIN
    -- Scopo: gli articoli che si vedono nel negozio di un'azienda per
    --   un'utility (tutti, o il solo p_articolo_id). Quattro condizioni.
    RETURN QUERY
    WITH scelta AS (
        -- 1. La scelta di vendita che vince: quella dell'azienda,
        --    altrimenti quella comune.
        SELECT DISTINCT ON (v.articolo_id)
               v.articolo_id, v.id, v.vendibile, v.omaggio
          FROM shop.articoli_vendibili v
         WHERE (v.emittente_soggetto_ruolo_id = p_emittente_soggetto_ruolo_id
                OR v.emittente_soggetto_ruolo_id IS NULL)
           AND (p_articolo_id IS NULL OR v.articolo_id = p_articolo_id)
         ORDER BY v.articolo_id, (v.emittente_soggetto_ruolo_id IS NULL)
    ), a_listino AS MATERIALIZED (
        -- 2. Un listino attivo dell'azienda per l'utility lo porta, nella
        --    versione in vigore oggi: riga semplice o kit.
        SELECT DISTINCT e.articolo_id
          FROM (SELECT vendite.fn_listino_versione_in_vigore(l.id, v_oggi) AS versione_id
                  FROM vendite.listini l
                 WHERE l.attivo
                   AND l.emittente_soggetto_ruolo_id = p_emittente_soggetto_ruolo_id
                   AND l.utility_id = p_utility_id) lv
         CROSS JOIN LATERAL vendite.fn_espandi_listino_versione(
                                lv.versione_id, NULL::varchar, NULL::numeric) e
         WHERE lv.versione_id IS NOT NULL
    )
    SELECT s.articolo_id, s.id, s.omaggio
      FROM scelta s
      JOIN catalogo.articoli a ON a.id = s.articolo_id
     WHERE s.vendibile
       AND a.attivo
       AND s.articolo_id IN (SELECT l.articolo_id FROM a_listino l)
       -- 3. E' merce.
       AND script.fn_natura_e_merce(a.natura_vendita_id) IS TRUE
       -- 4. Una riga d'ordine lo accetta, come scelta nuova.
       AND script.fn_check_articolo_riga_su_contesto(v_contesto, a.id, NULL::bigint, true)
           = jsonb_build_array();
END;
$function$

COMMENT ON FUNCTION shop.fn_articoli_in_vista(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer, p_articolo_id uuid)
IS 'Gli articoli che si vedono nel negozio di un''azienda per un''utility, col segno omaggio della scelta di vendita; tutti, o il solo p_articolo_id. Un articolo si vede se: la scelta di vendita che vince (quella dell''azienda, altrimenti quella comune) dice si''; e'' attivo; un listino attivo dell''azienda per l''utility lo porta nella versione in vigore alla data operativa (vendite.fn_listino_versione_in_vigore, vendite.fn_espandi_listino_versione: riga semplice o kit); e'' merce (script.fn_natura_e_merce); una riga d''ordine lo accetta come scelta nuova (script.fn_check_articolo_riga_su_contesto: non ritirato, non solo componente, non un kit senza distinta). Non guarda il prezzo: un articolo che il listino della categoria del cliente non porta si vede, senza prezzo. Sede unica della regola, per catalogo, carrello e conferma. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
