{% include-markdown "it/dbzero/vendite/manual/fn_lotto_sgancia_fatture.md" %}
# ⚙️ Funzione `fn_lotto_sgancia_fatture`

```sql
CREATE FUNCTION fn_lotto_sgancia_fatture(p_lotto_id bigint, p_fatture_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_lotto_sgancia_fatture(p_lotto_id bigint, p_fatture_ids bigint[])
 RETURNS void
 LANGUAGE plpgsql
AS $function$
-- Scopo: togliere dal lotto delle fatture vuote rimaste da un recupero dei
--   numeri, e scriverlo nel giornale del lotto. La testata non si
--   cancella: resta una bozza vuota, fuori da ogni lotto.
-- ⚠️ Non chiede permessi e non controlla il perimetro: e' una primitiva
--   riservata, dentro verbi DEFINER che l'hanno gia' fatto e che tengono
--   il lotto FOR UPDATE.
DECLARE
    -- le fatture tolte davvero
    v_tolte vendite.fatturazione_lotti_fatture.fattura_id%TYPE[];
BEGIN
    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_lotto_sgancia_fatture',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_lotto_id', p_lotto_id),
            NULL::uuid,
            'vendite.fn_lotto_sgancia_fatture',
            'p_lotto_id (obbligatorio, maggiore di zero)');
    END IF;

    WITH tolte AS (
        DELETE FROM vendite.fatturazione_lotti_fatture lf
         WHERE lf.lotto_id   = p_lotto_id
           AND lf.fattura_id = ANY (p_fatture_ids)
        RETURNING lf.fattura_id)
    SELECT array_agg(t.fattura_id ORDER BY t.fattura_id)
      INTO v_tolte
      FROM tolte t;

    -- Niente tolto, niente da raccontare.
    IF v_tolte IS NULL THEN
        RETURN;
    END IF;

    PERFORM vendite.fn_log_event(
        p_entity_type    => 'LOTTO',
        p_entity_id      => p_lotto_id,
        p_event_code     => 'LOTTO_TESTATE_SGANCIATE',
        p_severity       => 'WARN',
        p_correlation_id => NULL::uuid,
        p_payload        => jsonb_build_object(
                                'fatture_ids', to_jsonb(v_tolte),
                                'quante',      cardinality(v_tolte)));
END;
$function$

COMMENT ON FUNCTION vendite.fn_lotto_sgancia_fatture(p_lotto_id bigint, p_fatture_ids bigint[])
IS 'Toglie delle fatture dal ponte vendite.fatturazione_lotti_fatture di un lotto e lo scrive nel giornale del lotto, evento LOTTO_TESTATE_SGANCIATE (WARN; payload fatture_ids e quante). La fattura non si cancella: resta una bozza vuota fuori da ogni lotto, coi suoi PDF superati. Quali fatture escono lo decide chi chiama: vendite.fn_lotto_proietta_stato_step toglie le testate che la rigenerazione non ha ritrovato dopo un recupero dei numeri, vendite.fn_annulla_lotto_da_draft e vendite.fn_elimina_fattura_da_lotto quelle di vendite.fn_fatture_da_conservare, dopo averle svuotate. Elenco nullo, vuoto o di fatture di un altro lotto: nessuna scrittura e nessun evento. Riservata al proprietario: non chiede permessi e non controlla il perimetro, lo fanno i verbi SECURITY DEFINER che la chiamano. p_lotto_id assente o non positivo: E_VENDITE_CHIAMATA_NON_VALIDA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
