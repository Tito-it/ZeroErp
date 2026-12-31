# ⚙️ Funzione `fn_ordina_immagini_articolo`

```sql
CREATE FUNCTION fn_ordina_immagini_articolo(p_articolo_id uuid, p_immagine_ids bigint[], p_principale_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.fn_ordina_immagini_articolo(p_articolo_id uuid, p_immagine_ids bigint[], p_principale_id bigint DEFAULT NULL::bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'catalogo.fn_ordina_immagini_articolo';
    v_principale catalogo.articoli_immagini.id%TYPE;
BEGIN
    -- Scopo: l'ordine delle immagini di un articolo, e quale e' la principale.
    PERFORM catalogo.fn_articolo_contenuti_blocca(p_articolo_id, c_chi);

    -- L'elenco e' quello delle immagini dell'articolo, tutte e una volta sola.
    IF p_immagine_ids IS NULL
       OR array_position(p_immagine_ids, NULL) IS NOT NULL
       OR EXISTS (SELECT 1
                    FROM (SELECT i.id FROM catalogo.articoli_immagini i
                           WHERE i.articolo_id = p_articolo_id) a
                    FULL JOIN (SELECT x.id, count(*) AS volte
                                 FROM unnest(p_immagine_ids) AS x(id)
                                GROUP BY x.id) b ON b.id = a.id
                   WHERE a.id IS NULL OR b.id IS NULL OR b.volte > 1) THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO',
            jsonb_build_object('campo', 'immagine_ids', 'articolo_id', p_articolo_id,
                               'immagine_ids', to_jsonb(p_immagine_ids)),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    v_principale := COALESCE(p_principale_id, p_immagine_ids[1]);

    IF v_principale IS NOT NULL AND v_principale <> ALL (p_immagine_ids) THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO',
            jsonb_build_object('campo', 'principale_id', 'articolo_id', p_articolo_id,
                               'principale_id', p_principale_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- Prima si toglie il segno, poi si rimette: l'indice unico parziale non
    -- vede mai due principali.
    UPDATE catalogo.articoli_immagini i
       SET principale = false
     WHERE i.articolo_id = p_articolo_id
       AND i.principale
       AND i.id <> v_principale;

    UPDATE catalogo.articoli_immagini i
       SET ordine     = x.posizione,
           principale = (i.id = v_principale)
      FROM unnest(p_immagine_ids) WITH ORDINALITY AS x(id, posizione)
     WHERE i.id = x.id
       AND (i.ordine IS DISTINCT FROM x.posizione::integer
            OR i.principale IS DISTINCT FROM (i.id = v_principale));
END
$function$

COMMENT ON FUNCTION catalogo.fn_ordina_immagini_articolo(p_articolo_id uuid, p_immagine_ids bigint[], p_principale_id bigint)
IS 'Verbo: mette in ordine le immagini di un articolo e ne sceglie la principale. p_immagine_ids e'' l''elenco di tutte le immagini dell''articolo, una volta ciascuna, nell''ordine voluto: l''ordine diventa la posizione nell''elenco. La principale e'' p_principale_id, o la prima dell''elenco se non e'' indicata. Un elenco che non coincide con le immagini dell''articolo (ne manca una, ne ha una di un altro articolo, ne ripete una) e una principale fuori elenco: E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO; cosi'' chi ordina su un elenco letto prima che un collega aggiungesse o togliesse un''immagine non scrive un ordine a meta''. Permesso: il livello di scrittura sull''articolo. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
