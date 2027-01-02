# ⚙️ Funzione `fn_fatture`

```sql
CREATE FUNCTION fn_fatture(p_limite integer, p_salta integer, p_filtro text, p_dal date, p_al date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fatture(p_limite integer DEFAULT 50, p_salta integer DEFAULT 0, p_filtro text DEFAULT 'TUTTE'::text, p_dal date DEFAULT NULL::date, p_al date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_fatture';
    v_filtro text := upper(btrim(COALESCE(p_filtro, 'TUTTE')));  -- un filtro: nessuna colonna
    v_out    jsonb;
BEGIN
    -- Scopo: una pagina delle fatture della veste CLIENTE, dalla piu'
    --   recente, col conto delle righe che segue i filtri.
    IF v_filtro NOT IN ('TUTTE', 'DA_PAGARE', 'SCADUTE') THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', c_chi, 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('campo', 'filtro', 'filtro', p_filtro),
            NULL::uuid,
            'p_filtro (TUTTE, DA_PAGARE, SCADUTE)');
    END IF;

    WITH tutte AS MATERIALIZED (
        SELECT d.*
          FROM shop.fn_fatture_del_cliente(c_chi) d
         WHERE (p_dal IS NULL OR d.data >= p_dal)
           AND (p_al  IS NULL OR d.data <= p_al)
           AND (v_filtro = 'TUTTE'
                OR (v_filtro = 'DA_PAGARE' AND d.residuo > 0)
                OR (v_filtro = 'SCADUTE'   AND d.scaduto > 0))
    ),
    pagina AS (
        SELECT t.*
          FROM tutte t
         ORDER BY t.data DESC, t.anno DESC NULLS LAST, t.serie, t.progressivo DESC NULLS LAST, t.fattura_id DESC
         LIMIT  least(greatest(COALESCE(p_limite, 50), 1), 200)
         OFFSET greatest(COALESCE(p_salta, 0), 0)
    )
    SELECT jsonb_build_object(
               'totale_righe', (SELECT count(*) FROM tutte),
               'righe',        COALESCE((
                   SELECT jsonb_agg(shop.fn_fattura_componi(to_jsonb(p), false)
                                    ORDER BY p.data DESC, p.anno DESC NULLS LAST, p.serie,
                                             p.progressivo DESC NULLS LAST, p.fattura_id DESC)
                     FROM pagina p),
                   jsonb_build_array()))
      INTO v_out;

    RETURN v_out;
END;
$function$

COMMENT ON FUNCTION shop.fn_fatture(p_limite integer, p_salta integer, p_filtro text, p_dal date, p_al date)
IS 'Lettura dell''area clienti: una pagina delle fatture della veste CLIENTE della sessione (shop.fn_fatture_del_cliente), in jsonb: totale_righe (quante sono coi filtri, su tutte le pagine) e righe, dalla piu'' recente (data, poi numero), ognuna nella forma di shop.fn_fattura_componi senza il dettaglio. p_filtro: TUTTE (anche se manca), DA_PAGARE (con un residuo da pagare), SCADUTE (con dello scaduto); un altro valore, E_PARAMETRO_INVALIDO. p_dal e p_al stringono sulla data della fattura, estremi compresi, e si sommano al filtro. p_limite: 50 se non detto, 200 al massimo; p_salta: quante righe saltare. I totali in testa alla pagina li da'' shop.fn_fatture_totali, e non seguono i filtri. Senza una veste CLIENTE: nessuna riga. Non chiede il negozio aperto. SECURITY DEFINER: il cliente non legge i saldi, le stampe ne'' le richieste di mail.';
```

</div>

---
{% include-markdown "signature-core.md" %}
