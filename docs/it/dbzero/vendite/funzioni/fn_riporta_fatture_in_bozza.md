{% include-markdown "it/dbzero/vendite/manual/fn_riporta_fatture_in_bozza.md" %}
# ⚙️ Funzione `fn_riporta_fatture_in_bozza`

```sql
CREATE FUNCTION fn_riporta_fatture_in_bozza(p_fatture_ids bigint[], p_lock_batch_ids uuid[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_riporta_fatture_in_bozza(p_fatture_ids bigint[], p_lock_batch_ids uuid[])
 RETURNS TABLE(deleted_righe integer, updated_attivita integer, riemesse_attivita integer)
 LANGUAGE plpgsql
AS $function$
-- Scopo: riportare un gruppo di fatture a bozze vuote, tenendo la testata
--   e il suo lotto: la rigenerazione le ritrova e le riempie.
-- ⛔ Il gruppo INTERO in una chiamata: una nota di credito e la sua fattura
--   svuotate a pezzi si fermerebbero a vicenda.
-- ⚠️ Vuole fatture gia' senza numero e senza tentativi SDI: lo pretende il
--   nucleo dello svuotamento.
-- ⚠️ Non chiede permessi e non controlla il perimetro: e' una primitiva
--   riservata, dentro verbi DEFINER che l'hanno gia' fatto.
DECLARE
    v_bozza_id          vendite.fatture.stato_doc_fiscale_id%TYPE;
    v_fattura_id        vendite.fatture.id%TYPE;
    v_deleted_righe     integer := 0;
    v_updated_attivita  integer := 0;
    v_riemesse_attivita integer := 0;
BEGIN
    -- Prima lo stato: un fondo non si resetta su una fattura congelata, e il
    -- nucleo vuole le fatture in bozza. Passa dalla porta «solo dal verbo»; la
    -- matrice la giudica il guard della fattura.
    v_bozza_id := script.fn_doc_stato_iniziale_id('vendite.fatture'::regclass);

    FOR v_fattura_id IN
        SELECT f.id
          FROM vendite.fatture f
         WHERE f.id = ANY (p_fatture_ids)
           AND f.stato_doc_fiscale_id IS DISTINCT FROM v_bozza_id
         ORDER BY f.id
    LOOP
        PERFORM script.fn_doc_scrivi_stato('vendite.fatture'::regclass, v_fattura_id, v_bozza_id);
    END LOOP;

    SELECT s.deleted_righe, s.updated_attivita, s.riemesse_attivita
      INTO v_deleted_righe, v_updated_attivita, v_riemesse_attivita
      FROM vendite.fn_svuota_fatture_by_ids(
               p_fatture_ids, p_lock_batch_ids, 'RECUPERO') AS s;

    -- Il ponte torna com'era alla nascita della testata.
    UPDATE vendite.fatturazione_lotti_fatture lf
       SET stato_sdi_id         = NULL,
           stato_doc_fiscale_id = NULL,
           stato_esecuzione     = 'PENDING',
           data_update          = now(),
           user_update          = current_user
     WHERE lf.fattura_id = ANY (p_fatture_ids);

    RETURN QUERY SELECT v_deleted_righe, v_updated_attivita, v_riemesse_attivita;
END;
$function$

COMMENT ON FUNCTION vendite.fn_riporta_fatture_in_bozza(p_fatture_ids bigint[], p_lock_batch_ids uuid[])
IS 'Riporta un gruppo di fatture a bozze vuote, tenendo la testata e il suo legame col lotto: stato iniziale con la scrittura comune (script.fn_doc_scrivi_stato; la matrice la giudica il guard della fattura), svuotamento col nucleo vendite.fn_svuota_fatture_by_ids sulla regola RECUPERO, e la riga del ponte vendite.fatturazione_lotti_fatture come alla nascita (PENDING, senza stati). Il gruppo si passa intero: i legami fra le sue fatture si giudicano insieme. Il secondo parametro sono i marchi dei giri da liberare per intero, come nel nucleo. Le fatture devono arrivare senza numero e senza tentativi SDI. Ritorna righe cancellate, attivita'' liberate, attivita'' di commessa rimesse in coda. Riservata al proprietario: la chiamano vendite.fn_recupera_numeri_fatture e vendite.fn_cleanup_fatture_conservando, dentro verbi SECURITY DEFINER che rimettono perimetro e permesso.';
```

</div>

---
{% include-markdown "signature-core.md" %}
