{% include-markdown "it/dbzero/vendite/manual/fn_recupero_fatture_contatore.md" %}
# ⚙️ Funzione `fn_recupero_fatture_contatore`

```sql
CREATE FUNCTION fn_recupero_fatture_contatore(p_registro_id bigint, p_anno smallint, p_serie character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_recupero_fatture_contatore(p_registro_id bigint, p_anno smallint, p_serie character varying)
 RETURNS TABLE(progressivo_id bigint, last_numero bigint, seme bigint, ultima_data date)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
-- Scopo: leggere il contatore (registro, anno del secchio, serie) su
--   cui lavora la procedura di recupero, e dire la sua fascia
--   liberabile: sopra `seme`, fino a `last_numero`.
-- ⚠️ Non prende il lock della sequenza: chi deve decidere e scrivere
--   lo prende prima, con vendite.fn_blocca_sequenza_progressivo.
DECLARE
    v_progressivo_id vendite.registri_fatturazione_progressivi.id%TYPE;
    v_last           vendite.registri_fatturazione_progressivi.last_numero%TYPE;
    v_ultima_data    vendite.registri_fatturazione_progressivi.ultima_data%TYPE;
    v_famiglia       vendite.registri_fatturazione.famiglia_documento%TYPE;
    v_codice         vendite.registri_fatturazione.codice%TYPE;
BEGIN
    IF p_registro_id IS NULL OR p_registro_id <= 0
       OR p_anno IS NULL OR p_anno < 0
       OR p_serie IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_recupero_fatture_contatore',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'detail',        'registro maggiore di zero, anno non negativo e serie obbligatori',
                'p_registro_id', p_registro_id,
                'p_anno',        p_anno,
                'p_serie',       p_serie),
            NULL::uuid,
            'vendite.fn_recupero_fatture_contatore',
            'il registro, l''anno del contatore e la serie, tutti e tre obbligatori');
    END IF;

    SELECT rp.id, rp.last_numero, rp.ultima_data, r.famiglia_documento, r.codice
      INTO v_progressivo_id, v_last, v_ultima_data, v_famiglia, v_codice
      FROM vendite.registri_fatturazione_progressivi rp
      JOIN vendite.registri_fatturazione r ON r.id = rp.registro_id
     WHERE rp.registro_id = p_registro_id
       AND rp.anno        = p_anno
       AND rp.serie       = p_serie;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_recupero_fatture_contatore',
            'E_RECUPERO_CONTATORE_NON_TROVATO',
            jsonb_build_object(
                'registro_id', p_registro_id,
                'anno',        p_anno,
                'serie',       p_serie),
            NULL::uuid,
            p_registro_id::text, p_anno::text, p_serie::text);
    END IF;

    -- ⛔ Solo i registri delle fatture: gli altri documenti non vanno
    --   allo SDI, e per loro «uscito» e' un'altra cosa.
    IF v_famiglia IS DISTINCT FROM 'FATTURA' THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_recupero_fatture_contatore',
            'E_RECUPERO_REGISTRO_NON_DI_FATTURE',
            jsonb_build_object(
                'campo',       'registro_id',
                'registro_id', p_registro_id,
                'famiglia',    v_famiglia),
            NULL::uuid,
            v_codice::text);
    END IF;

    RETURN QUERY
    SELECT v_progressivo_id,
           v_last,
           vendite.fn_seme_secchio_progressivo(p_registro_id, p_anno, p_serie),
           v_ultima_data;
END;
$function$

COMMENT ON FUNCTION vendite.fn_recupero_fatture_contatore(p_registro_id bigint, p_anno smallint, p_serie character varying)
IS 'Il contatore (registro, anno del secchio, serie) su cui lavora la procedura di recupero delle fatture numerate e non inviate, con la sua fascia liberabile: una riga con progressivo_id, last_numero (l''ultimo numero consegnato), seme (vendite.fn_seme_secchio_progressivo: sotto o su quel numero non si libera, perche'' appartiene a un altro contatore della stessa sequenza) e ultima_data. Si liberano i numeri maggiori di seme e fino a last_numero. Rifiuta con E_RECUPERO_CONTATORE_NON_TROVATO un contatore che non esiste e con E_RECUPERO_REGISTRO_NON_DI_FATTURE un registro di un''altra famiglia di documenti: il contatore di DDT, ordini, resi e commesse va solo avanti. Parametri mancanti o non validi: E_VENDITE_CHIAMATA_NON_VALIDA. Non prende il lock della sequenza: lo prende chi scrive, con vendite.fn_blocca_sequenza_progressivo. La chiamano vendite.fn_recupero_fatture_insieme e vendite.fn_recupero_fatture_punti_di_partenza. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
