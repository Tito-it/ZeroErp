# ⚙️ Funzione `fn_togli_immagine_articolo`

```sql
CREATE FUNCTION fn_togli_immagine_articolo(p_immagine_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.fn_togli_immagine_articolo(p_immagine_id bigint)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'catalogo.fn_togli_immagine_articolo';
    v_articolo   catalogo.articoli_immagini.articolo_id%TYPE;
    v_principale catalogo.articoli_immagini.principale%TYPE;
    v_tolta      catalogo.articoli_immagini.storage_key%TYPE;
BEGIN
    -- Scopo: toglie un'immagine, e ne rende la chiave: il file lo cancella chi
    --   chiama. Se era la principale lo diventa la prima che resta.
    PERFORM script.fn_guard_livello(
                script.fn_utente_di_sessione(c_chi), 'catalogo', 'articolo',
                'TUTTO'::config.livello_accesso);

    SELECT i.articolo_id INTO v_articolo
      FROM catalogo.articoli_immagini i
     WHERE i.id = p_immagine_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_ARTICOLO_IMMAGINE_NON_TROVATA',
            jsonb_build_object('campo', 'immagine_id', 'immagine_id', p_immagine_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    PERFORM catalogo.fn_articolo_contenuti_blocca(v_articolo, c_chi);

    DELETE FROM catalogo.articoli_immagini i
     WHERE i.id = p_immagine_id
    RETURNING i.storage_key, i.principale INTO v_tolta, v_principale;

    -- Tolta da un collega fra la lettura e il lucchetto.
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_ARTICOLO_IMMAGINE_NON_TROVATA',
            jsonb_build_object('campo', 'immagine_id', 'immagine_id', p_immagine_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF v_principale THEN
        UPDATE catalogo.articoli_immagini i
           SET principale = true
         WHERE i.id = (SELECT x.id
                         FROM catalogo.articoli_immagini x
                        WHERE x.articolo_id = v_articolo
                        ORDER BY x.ordine, x.id
                        LIMIT 1);
    END IF;

    RETURN v_tolta;
END
$function$

COMMENT ON FUNCTION catalogo.fn_togli_immagine_articolo(p_immagine_id bigint)
IS 'Verbo: toglie un''immagine da un articolo e ne ritorna la chiave nello storage, perche'' chi chiama cancelli il file dopo il commit. Se era la principale, lo diventa la prima che resta nell''ordine. L''immagine che non c''e'': E_ARTICOLO_IMMAGINE_NON_TROVATA. Permesso: il livello di scrittura sull''articolo. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
