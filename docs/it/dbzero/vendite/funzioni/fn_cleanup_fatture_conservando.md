{% include-markdown "it/dbzero/vendite/manual/fn_cleanup_fatture_conservando.md" %}
# ⚙️ Funzione `fn_cleanup_fatture_conservando`

```sql
CREATE FUNCTION fn_cleanup_fatture_conservando(p_fatture_ids bigint[], p_lock_batch_id uuid, p_da_conservare bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_cleanup_fatture_conservando(p_fatture_ids bigint[], p_lock_batch_id uuid, p_da_conservare bigint[])
 RETURNS TABLE(deleted_fatture integer, deleted_righe integer, updated_attivita integer, riemesse_attivita integer)
 LANGUAGE plpgsql
AS $function$
-- Scopo: la pulizia di un gruppo di fatture in cui alcune si conservano.
--   Le conservate tornano bozze vuote, nel loro lotto; le altre si
--   cancellano. Con un elenco vuoto e' la pulizia di sempre.
-- ⛔ Si svuota il gruppo INTERO prima di cancellare: una nota di credito e la
--   sua fattura possono stare una fra le conservate e una fra le altre.
-- ⚠️ Che cosa fare della conservata (tenerla nel lotto o farla uscire) lo
--   decide chi chiama, dopo.
-- ⚠️ Non chiede permessi e non controlla il perimetro: e' una primitiva
--   riservata, dentro verbi DEFINER che l'hanno gia' fatto.
DECLARE
    v_righe    integer := 0;
    v_attivita integer := 0;
    v_riemesse integer := 0;
BEGIN
    IF cardinality(p_da_conservare) > 0 THEN
        -- Il marchio NULL lo toglie il nucleo: nessun giro da liberare.
        SELECT b.deleted_righe, b.updated_attivita, b.riemesse_attivita
          INTO v_righe, v_attivita, v_riemesse
          FROM vendite.fn_riporta_fatture_in_bozza(p_fatture_ids, ARRAY[p_lock_batch_id]) AS b;

        p_fatture_ids := ARRAY(SELECT u.id
                                 FROM unnest(p_fatture_ids) AS u(id)
                                WHERE u.id <> ALL (p_da_conservare));

        -- ⛔ Il giro e' gia' liberato: emit_batch_id resta sull'attivita'
        --   libera, e un secondo passaggio col marchio la conterebbe due volte.
        p_lock_batch_id := NULL;
    END IF;

    -- Le altre: se il gruppo e' gia' vuoto restano solo le testate da
    -- cancellare, e i contatori si sommano.
    RETURN QUERY
    SELECT c.deleted_fatture,
           v_righe    + c.deleted_righe,
           v_attivita + c.updated_attivita,
           v_riemesse + c.riemesse_attivita
      FROM vendite.fn_cleanup_fatture_by_ids(p_fatture_ids, p_lock_batch_id) AS c;
END;
$function$

COMMENT ON FUNCTION vendite.fn_cleanup_fatture_conservando(p_fatture_ids bigint[], p_lock_batch_id uuid, p_da_conservare bigint[])
IS 'La pulizia di un gruppo di fatture in cui alcune si conservano. Se il terzo parametro ne nomina, svuota il gruppo intero con vendite.fn_riporta_fatture_in_bozza e poi cancella le sole altre con vendite.fn_cleanup_fatture_by_ids; con un elenco nullo o vuoto e'' la sola pulizia. Quali conservare lo dice vendite.fn_fatture_da_conservare, chiesta da chi chiama; se la conservata resta nel lotto o ne esce lo decide chi chiama, dopo. p_lock_batch_id e'' il marchio del giro da liberare per intero, NULL nel reset di una fattura sola. Ritorna fatture cancellate (le conservate non contano), righe cancellate, attivita'' liberate, attivita'' di commessa rimesse in coda. Riservata al proprietario: la chiamano vendite.fn_annulla_lotto_da_draft, vendite.fn_riporta_lotto_a_draft e vendite.fn_elimina_fattura_da_lotto, che rimettono perimetro e permesso.';
```

</div>

---
{% include-markdown "signature-core.md" %}
