# ⚙️ Funzione `trgfn_articoli_vendibili_categorie_guard_azienda`

```sql
CREATE FUNCTION trgfn_articoli_vendibili_categorie_guard_azienda()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.trgfn_articoli_vendibili_categorie_guard_azienda()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_azienda_vendibile  shop.articoli_vendibili.emittente_soggetto_ruolo_id%TYPE;
    v_azienda_categoria  shop.categorie.emittente_soggetto_ruolo_id%TYPE;
    v_categoria          shop.categorie.descrizione%TYPE;
BEGIN
    -- Scopo: la categoria e' comune, o e' dell'azienda della scelta di vendita.
    SELECT v.emittente_soggetto_ruolo_id
      INTO v_azienda_vendibile
      FROM shop.articoli_vendibili v
     WHERE v.id = NEW.articolo_vendibile_id;

    -- Un padre che non c'e' lo rifiuta la chiave esterna, con la sua frase.
    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    SELECT c.emittente_soggetto_ruolo_id, c.descrizione
      INTO v_azienda_categoria, v_categoria
      FROM shop.categorie c
     WHERE c.id = NEW.categoria_id;

    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    IF v_azienda_categoria IS NOT NULL
       AND v_azienda_categoria IS DISTINCT FROM v_azienda_vendibile THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', 'shop.trgfn_articoli_vendibili_categorie_guard_azienda',
            'E_SHOP_CATEGORIA_ALTRA_AZIENDA',
            jsonb_build_object(
                'campo',                 'categoria_id',
                'articolo_vendibile_id', NEW.articolo_vendibile_id,
                'categoria_id',          NEW.categoria_id,
                'azienda_vendibile',     v_azienda_vendibile,
                'azienda_categoria',     v_azienda_categoria),
            NULL::uuid,
            v_categoria);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION shop.trgfn_articoli_vendibili_categorie_guard_azienda()
IS 'Guard BEFORE INSERT / UPDATE OF articolo_vendibile_id, categoria_id di shop.articoli_vendibili_categorie, fase a10: la scelta di vendita di un''azienda si lega a una categoria della stessa azienda o a una categoria comune; la scelta comune a tutte le aziende, solo a una categoria comune. Altrimenti E_SHOP_CATEGORIA_ALTRA_AZIENDA, campo categoria_id, col nome della categoria. Un padre assente lo rifiuta la chiave esterna. SECURITY DEFINER: i due padri sono sotto la row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
