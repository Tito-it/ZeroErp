{% include-markdown "it/dbzero/script/manual/fn_pgtap_registro_fattura.md" %}
# ⚙️ Funzione `fn_pgtap_registro_fattura`

```sql
CREATE FUNCTION fn_pgtap_registro_fattura(p_emittente_sr_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_pgtap_registro_fattura(p_emittente_sr_id bigint DEFAULT NULL::bigint)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_emittente vendite.registri_fatturazione.emittente_soggetto_ruolo_id%TYPE;
    v_registro  vendite.registri_fatturazione.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dare a una fixture pgTAP un registro di fatturazione
    --   COERENTE con l'emittente della fattura che sta per
    --   scrivere — e crearlo se quell'emittente non ne ha.
    --
    -- Uso, al posto di «un registro qualunque»:
    --   registro_id = script.fn_pgtap_registro_fattura()
    --   registro_id = script.fn_pgtap_registro_fattura(<sr_id>)
    --
    -- ⛔ Non aggira vendite.trgfn_fatture_guard_registro_emittente:
    --   il registro e' dell'emittente. Chi vuole il caso
    --   INCOERENTE se lo costruisce apposta — lo fa
    --   db/pgtap/vendite/test-fatture-guard-registro-emittente.sql.
    --
    -- ⚠️ Salta il registro STANDARD (dal 2026-10-18, R-BE-14):
    --   ha il limite di emissione di default, e le fixture
    --   datano i documenti nel passato. Chi prova lo standard
    --   lo legge da vendite.fn_get_registro_id.
    -- =========================================================

    -- Senza argomento: l'emittente dell'operatore di contesto,
    -- cioe' lo stesso che le fixture mettono sulla fattura.
    v_emittente := COALESCE(p_emittente_sr_id,
                            script.fn_pgtap_emittente_sr_operatore());

    IF v_emittente IS NULL THEN
        RAISE EXCEPTION
            'script.fn_pgtap_registro_fattura: nessun emittente — la fixture deve passarlo o impostare il contesto operatore';
    END IF;

    -- ⚠️ ORDER BY esplicito: un LIMIT 1 senza ordine non sceglie,
    --   scommette — e due corse darebbero registri diversi.
    SELECT r.id INTO v_registro
      FROM vendite.registri_fatturazione r
     WHERE r.emittente_soggetto_ruolo_id = v_emittente
       AND r.famiglia_documento = 'FATTURA'
       AND r.attivo IS TRUE
       AND r.codice <> vendite.fn_codice_registro_provisionato('FATTURA', v_emittente)
     ORDER BY r.id
     LIMIT 1;

    IF v_registro IS NOT NULL THEN
        RETURN v_registro;
    END IF;

    -- ⚠️ limite_emissione_giorni = 9999: le fixture datano i
    --   documenti nel passato, e un limite attivo le farebbe
    --   cadere su un presidio che non stanno provando. Chi il
    --   limite lo prova davvero si costruisce il registro da se'.
    INSERT INTO vendite.registri_fatturazione (
        codice, descrizione, reset_policy, attivo,
        emittente_soggetto_ruolo_id, limite_emissione_giorni, meta)
    VALUES (
        left('PGTAPREG_' || v_emittente::text, 32),
        'Registro di fixture pgTAP',
        'ANNUALE', TRUE,
        v_emittente, 9999,
        jsonb_build_object('test_scope', 'pgtap_registro_fattura'))
    RETURNING id INTO v_registro;

    RETURN v_registro;
END;
$function$

COMMENT ON FUNCTION script.fn_pgtap_registro_fattura(p_emittente_sr_id bigint)
IS 'Helper pgTAP: un registro di fatturazione dell''emittente indicato, o di quello dell''operatore di contesto se non si passa niente; lo crea se manca. Garantisce che registro ed emittente di una fattura di prova siano coerenti, come vuole vendite.trgfn_fatture_guard_registro_emittente. Il registro che crea ha limite_emissione_giorni = 9999: le fixture datano i documenti nel passato, e un limite attivo le farebbe cadere su una regola che non stanno provando. ⚠️ Salta il registro standard dell''emittente (vendite.fn_codice_registro_provisionato), che ha il limite di emissione vero: chi vuole provare quello lo legge da vendite.fn_get_registro_id. Senza emittente solleva. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
