{% include-markdown "it/dbzero/script/manual/fn_get_conto_bancario_predefinito.md" %}
# ⚙️ Funzione `fn_get_conto_bancario_predefinito`

```sql
CREATE FUNCTION fn_get_conto_bancario_predefinito(p_soggetto_ruolo_id bigint, p_uso character varying, p_istanza_utility_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_conto_bancario_predefinito(p_soggetto_ruolo_id bigint, p_uso character varying, p_istanza_utility_id bigint DEFAULT NULL::bigint)
 RETURNS anagrafiche.vw_conti_bancari_per_ruolo
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_res  anagrafiche.vw_conti_bancari_per_ruolo%ROWTYPE;
    v_uso  anagrafiche.soggetti_ruoli_conti_bancari.uso%TYPE
           := UPPER(TRIM(COALESCE(p_uso, 'GENERICO')));
BEGIN
    -- Un ruolo nascosto non e' un ruolo senza conti: niente ripiego.
    PERFORM script.fn_guard_ruolo_in_perimetro(p_soggetto_ruolo_id, 'script.fn_get_conto_bancario_predefinito');

    -- FASE A: uso richiesto

    -- 1) Ruolo + istanza specifica + uso richiesto
    IF p_istanza_utility_id IS NOT NULL THEN
        SELECT * INTO v_res
        FROM anagrafiche.vw_conti_bancari_per_ruolo v
        WHERE v.soggetto_ruolo_id = p_soggetto_ruolo_id
          AND v.uso = v_uso AND v.fonte = 'RUOLO'
          AND v.istanza_utility_id = p_istanza_utility_id
        ORDER BY v.predefinito DESC, v.data_update DESC
        LIMIT 1;
        IF v_res.soggetto_ruolo_id IS NOT NULL THEN RETURN v_res; END IF;
    END IF;

    -- 2) Ruolo + istanza NULL + uso richiesto
    SELECT * INTO v_res
    FROM anagrafiche.vw_conti_bancari_per_ruolo v
    WHERE v.soggetto_ruolo_id = p_soggetto_ruolo_id
      AND v.uso = v_uso AND v.fonte = 'RUOLO'
      AND v.istanza_utility_id IS NULL
    ORDER BY v.predefinito DESC, v.data_update DESC
    LIMIT 1;
    IF v_res.soggetto_ruolo_id IS NOT NULL THEN RETURN v_res; END IF;

    -- 3) Soggetto + uso richiesto
    SELECT * INTO v_res
    FROM anagrafiche.vw_conti_bancari_per_ruolo v
    WHERE v.soggetto_ruolo_id = p_soggetto_ruolo_id
      AND v.uso = v_uso AND v.fonte = 'SOGGETTO'
    ORDER BY v.predefinito DESC, v.data_update DESC
    LIMIT 1;
    IF v_res.soggetto_ruolo_id IS NOT NULL THEN RETURN v_res; END IF;

    -- FASE B: fallback a uso GENERICO
    IF v_uso <> 'GENERICO' THEN

        -- 4) Ruolo + istanza specifica + GENERICO
        IF p_istanza_utility_id IS NOT NULL THEN
            SELECT * INTO v_res
            FROM anagrafiche.vw_conti_bancari_per_ruolo v
            WHERE v.soggetto_ruolo_id = p_soggetto_ruolo_id
              AND v.uso = 'GENERICO' AND v.fonte = 'RUOLO'
              AND v.istanza_utility_id = p_istanza_utility_id
            ORDER BY v.predefinito DESC, v.data_update DESC
            LIMIT 1;
            IF v_res.soggetto_ruolo_id IS NOT NULL THEN RETURN v_res; END IF;
        END IF;

        -- 5) Ruolo + istanza NULL + GENERICO
        SELECT * INTO v_res
        FROM anagrafiche.vw_conti_bancari_per_ruolo v
        WHERE v.soggetto_ruolo_id = p_soggetto_ruolo_id
          AND v.uso = 'GENERICO' AND v.fonte = 'RUOLO'
          AND v.istanza_utility_id IS NULL
        ORDER BY v.predefinito DESC, v.data_update DESC
        LIMIT 1;
        IF v_res.soggetto_ruolo_id IS NOT NULL THEN RETURN v_res; END IF;

        -- 6) Soggetto + GENERICO
        SELECT * INTO v_res
        FROM anagrafiche.vw_conti_bancari_per_ruolo v
        WHERE v.soggetto_ruolo_id = p_soggetto_ruolo_id
          AND v.uso = 'GENERICO' AND v.fonte = 'SOGGETTO'
        ORDER BY v.predefinito DESC, v.data_update DESC
        LIMIT 1;
        IF v_res.soggetto_ruolo_id IS NOT NULL THEN RETURN v_res; END IF;
    END IF;

    -- 7) Nessun conto trovato
    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION script.fn_get_conto_bancario_predefinito(p_soggetto_ruolo_id bigint, p_uso character varying, p_istanza_utility_id bigint)
IS 'Il conto bancario da usare per un soggetto-ruolo e un uso (p_uso, GENERICO se vuoto), da anagrafiche.vw_conti_bancari_per_ruolo. Si ferma al primo che trova: 1) del ruolo per quell''uso e quell''istanza utility, se p_istanza_utility_id e'' data; 2) del ruolo per quell''uso, senza istanza; 3) del soggetto per quell''uso; poi, se l''uso non era gia'' GENERICO, gli stessi tre passi con l''uso GENERICO. A parita'' vince il predefinito, poi il piu'' recente. NULL se non ne trova. Un ruolo che chi chiama non vede: E_SOGGETTO_RUOLO_NON_TROVATO (script.fn_guard_ruolo_in_perimetro), mai il ripiego sul soggetto. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
