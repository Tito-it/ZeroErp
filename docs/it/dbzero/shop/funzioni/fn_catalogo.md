# ⚙️ Funzione `fn_catalogo`

```sql
CREATE FUNCTION fn_catalogo(p_cliente_id bigint, p_ricerca text, p_categoria_id bigint, p_limite integer, p_salta integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_catalogo(p_cliente_id bigint, p_ricerca text DEFAULT NULL::text, p_categoria_id bigint DEFAULT NULL::bigint, p_limite integer DEFAULT 50, p_salta integer DEFAULT 0)
 RETURNS TABLE(articolo_id uuid, codice character varying, descrizione character varying, immagine_id bigint, uom_id bigint, uom_codice character varying, imponibile numeric, aliquota numeric, prezzo_con_iva numeric, ordinabile boolean, omaggio boolean, richiedibile boolean, motivo_key text, nel_carrello numeric, totale_righe bigint, passo numeric)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_cli     record;
    v_oggi    date := script.fn_data_operativa();
    v_ricerca text := nullif(btrim(lower(p_ricerca)), '');
BEGIN
    -- Scopo: la lista degli articoli che il cliente vede, una pagina alla
    --   volta, col prezzo dell'unita' predefinita. Il prezzo si calcola
    --   sulle sole righe della pagina.
    SELECT * INTO v_cli FROM shop.fn_cliente_di_sessione(p_cliente_id, 'shop.fn_catalogo');

    RETURN QUERY
    WITH pagina AS MATERIALIZED (
        SELECT a.id, a.codice, a.descrizione, a.uom_id, v.omaggio,
               count(*) OVER () AS totale,
               row_number() OVER (ORDER BY a.descrizione, a.codice, a.id) AS posizione
          FROM shop.fn_articoli_in_vista(
                   v_cli.emittente_soggetto_ruolo_id, v_cli.utility_id) v
          JOIN catalogo.articoli a ON a.id = v.articolo_id
         WHERE (v_ricerca IS NULL
                OR position(v_ricerca IN lower(a.codice)) > 0
                OR position(v_ricerca IN lower(a.descrizione)) > 0)
           AND (p_categoria_id IS NULL
                OR EXISTS (SELECT 1
                             FROM shop.articoli_vendibili_categorie avc
                            WHERE avc.articolo_vendibile_id = v.articolo_vendibile_id
                              AND avc.categoria_id = p_categoria_id))
         ORDER BY a.descrizione, a.codice, a.id
         LIMIT  least(greatest(coalesce(p_limite, 50), 1), 200)
         OFFSET greatest(coalesce(p_salta, 0), 0)
    )
    SELECT g.id, g.codice, g.descrizione,
           (SELECT i.id
              FROM catalogo.articoli_immagini i
             WHERE i.articolo_id = g.id AND i.principale),
           g.uom_id, um.codice,
           p.imponibile, p.aliquota, p.prezzo_con_iva,
           p.ordinabile, p.omaggio, p.richiedibile, p.motivo_key,
           (SELECT kr.quantita
              FROM shop.carrelli k
              JOIN shop.carrelli_righe kr ON kr.carrello_id = k.id
             WHERE k.cliente_id = v_cli.cliente_id
               AND k.stato = 'APERTO'
               AND kr.articolo_id = g.id),
           g.totale,
           (SELECT u.passo
              FROM shop.fn_unita_vendita(g.id, v_oggi) u
             WHERE u.predefinita)
      FROM pagina g
      JOIN catalogo.unita_misura um ON um.id = g.uom_id
     CROSS JOIN LATERAL shop.fn_prezzo(
                g.id, g.uom_id,
                v_cli.billing_account_id, v_cli.utility_id,
                v_cli.emittente_soggetto_ruolo_id, v_cli.emittente_fiscale_id,
                v_cli.soggetto_id, g.omaggio, v_oggi) p
     ORDER BY g.posizione;
END;
$function$

COMMENT ON FUNCTION shop.fn_catalogo(p_cliente_id bigint, p_ricerca text, p_categoria_id bigint, p_limite integer, p_salta integer)
IS 'Lettura del negozio dell''area clienti: gli articoli che il cliente vede (shop.fn_articoli_in_vista), una pagina alla volta. p_ricerca: «contiene», senza maiuscole, letterale, su codice o descrizione; vuota = tutti. p_categoria_id: i soli articoli di quella categoria. p_limite (da 1 a 200, predefinito 50) e p_salta. Per riga: codice, descrizione, l''immagine principale (o vuoto), l''unita'' di vendita predefinita (la base), i sette campi del prezzo di shop.fn_prezzo per quella unita'', la quantita'' gia'' nel carrello aperto (o vuoto), totale_righe ripetuto, il passo della quantita'' in quella unita'' (shop.fn_unita_vendita; vuoto se non ne ha uno). Ordine: descrizione, poi codice; mai per prezzo, che si calcola sulle sole righe della pagina. Parte da shop.fn_cliente_di_sessione: E_CLIENTE_NON_TROVATO, E_SHOP_NEGOZIO_CHIUSO. SECURITY DEFINER: il cliente non legge listini, articoli in vendita ne'' carrelli.';
```

</div>

---
{% include-markdown "signature-core.md" %}
