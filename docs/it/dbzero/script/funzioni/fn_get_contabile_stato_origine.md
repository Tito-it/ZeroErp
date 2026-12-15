{% include-markdown "it/dbzero/script/manual/fn_get_contabile_stato_origine.md" %}
# ⚙️ Funzione `fn_get_contabile_stato_origine`

```sql
CREATE FUNCTION fn_get_contabile_stato_origine(p_contabile_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_contabile_stato_origine(p_contabile_id bigint)
 RETURNS TABLE(stato_id smallint, origine character varying)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER ROWS 1
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Lo stato e l'origine di una distinta contabile, e
    --   nient'altro, letti fuori dalla row security.
    --
    -- 🔴 Perche' SECURITY DEFINER: una riga contabile si vede
    --   anche dalla FATTURA (seconda strada della policy). Chi
    --   la vede cosi' non vede la sua distinta, e un guard
    --   SECURITY INVOKER che la legge sotto RLS non la trova e
    --   lascia passare.
    --
    -- ⚠️ Il CODICE non si risponde: chi non vede la distinta
    --   non ne legge il numero. Il chiamante lo legge sotto la
    --   RLS e, se manca, ripiega sull'id.
    --
    -- ⚠️ Dipende dalla RLS abilitata e NON forzata.
    --
    -- Zero righe: distinta inesistente (o id NULL). La FK della
    -- riga la rende un caso di chiamata, non di perimetro.
    -- =========================================================

    RETURN QUERY
    SELECT c.stato_id, c.origine
      FROM pagamenti.vendite_contabili c
     WHERE c.id = p_contabile_id;
END
$function$

COMMENT ON FUNCTION script.fn_get_contabile_stato_origine(p_contabile_id bigint)
IS 'Stato e origine di una distinta contabile, letti fuori dalla row security. Una riga contabile si vede anche dalla FATTURA: chi la vede cosi'' non vede la sua distinta, e un lettore sotto row security non la troverebbe. La usano i guard delle righe (pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale, la porta del congelamento di pagamenti.trgfn_vendite_contabili_righe_guard_contenuto, pagamenti.trgfn_vendite_contabili_righe_guard_rata) e i due lettori del dichiarato (pagamenti.fn_get_saldi_rate_con_ipotesi, pagamenti.fn_get_saldo_fattura_contabili), che sono INVOKER: per loro l''applicazione ne ha l''EXECUTE. Non risponde il codice: chi non vede la distinta non ne legge il numero. Zero righe se la distinta non esiste. Dipende dalla row security abilitata e NON forzata, come script.fn_get_sistemazione_di_contabile.';
```

</div>

---
{% include-markdown "signature-core.md" %}
