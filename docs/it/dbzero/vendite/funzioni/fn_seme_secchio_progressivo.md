{% include-markdown "it/dbzero/vendite/manual/fn_seme_secchio_progressivo.md" %}
# ⚙️ Funzione `fn_seme_secchio_progressivo`

```sql
CREATE FUNCTION fn_seme_secchio_progressivo(p_registro_id bigint, p_anno smallint, p_serie character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_seme_secchio_progressivo(p_registro_id bigint, p_anno smallint, p_serie character varying)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_seme vendite.registri_fatturazione_progressivi.last_numero%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il valore da cui parte il secchio (registro, anno, serie):
    --   il massimo dei secchi dello stesso registro e della
    --   stessa serie che possono COLLIDERE con lui, cioe' quelli
    --   i cui documenti condividono un anno solare:
    --     · secchio continuo (anno 0)  -> li attraversa tutti;
    --     · secchio d'anno (anno Y)    -> solo il continuo, se c'e'.
    --   Gli altri anni no: sotto ANNUALE il primo documento
    --   dell'anno riparte da 1, ed e' il senso della politica.
    --   Senza nessun secchio che collide il seme e' 0.
    --
    -- ⭐ Il secchio stesso non conta: il seme risponde per un
    --   secchio che sta per nascere, e lo chiedono il motore
    --   (vendite.fn_get_next_progressivo) e il guard della
    --   tabella su un INSERT.
    -- ⚠️ Non prende il lock: lo prende chi chiama, con
    --   vendite.fn_blocca_sequenza_progressivo, prima di
    --   leggere.
    -- =========================================================
    IF p_registro_id IS NULL OR p_registro_id <= 0
       OR p_anno IS NULL OR p_anno < 0
       OR p_serie IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_seme_secchio_progressivo',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'detail',        'registro maggiore di zero, anno non negativo e serie obbligatori',
                'p_registro_id', p_registro_id,
                'p_anno',        p_anno,
                'p_serie',       p_serie),
            NULL::uuid,
            'vendite.fn_seme_secchio_progressivo',
            'p_registro_id, p_anno, p_serie (obbligatori)');
    END IF;

    SELECT COALESCE(max(rp.last_numero), 0)
      INTO v_seme
      FROM vendite.registri_fatturazione_progressivi rp
     WHERE rp.registro_id = p_registro_id
       AND rp.serie       = p_serie
       AND rp.anno       <> p_anno
       AND (p_anno = 0 OR rp.anno = 0);

    RETURN v_seme;
END;
$function$

COMMENT ON FUNCTION vendite.fn_seme_secchio_progressivo(p_registro_id bigint, p_anno smallint, p_serie character varying)
IS 'Il seme del secchio (registro, anno, serie) dei contatori dei registri: il massimo last_numero dei secchi dello stesso registro e della stessa serie che possono collidere con lui, il secchio stesso escluso. Per il secchio continuo (anno 0) sono tutti gli altri; per un secchio d''anno solo il continuo, se c''e'': sotto ANNUALE il primo documento dell''anno riparte da 1. Senza secchi che collidono, 0. Lo leggono il motore (vendite.fn_get_next_progressivo), quando crea un secchio, e il guard della tabella (vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra), che rifiuta un INSERT sotto il seme. Non prende il lock: chi chiama lo prende prima con vendite.fn_blocca_sequenza_progressivo. Solleva E_VENDITE_CHIAMATA_NON_VALIDA per un registro assente o non positivo, un anno negativo o una serie NULL. STABLE, SECURITY INVOKER: la tabella non ha la RLS.';
```

</div>

---
{% include-markdown "signature-core.md" %}
