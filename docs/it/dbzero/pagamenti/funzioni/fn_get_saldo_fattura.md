{% include-markdown "it/dbzero/pagamenti/manual/fn_get_saldo_fattura.md" %}
# ⚙️ Funzione `fn_get_saldo_fattura`

```sql
CREATE FUNCTION fn_get_saldo_fattura(p_fattura_id bigint, p_escludi_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_saldo_fattura(p_fattura_id bigint, p_escludi_contabile_riga_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(saldo numeric, in_lavorazione numeric, incassato numeric, has_movimenti boolean)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: il saldo di UN documento — la porta a un elemento del nucleo
--        pagamenti.fn_get_saldi_fatture. Qui stanno il guard di
--        parametro e l'errore; la formula sta nel nucleo.
BEGIN
    -- Guard di parametro: un id nullo o non positivo non esce da
    -- nessuna interfaccia — lo produce solo un chiamante rotto.
    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
      PERFORM script.fn_log_and_raise_error(
        'database', 'pagamenti.fn_get_saldo_fattura', 'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
        jsonb_build_object(
          'detail', 'fattura_id obbligatoria e maggiore di zero',
          'p_fattura_id', p_fattura_id
        ),
        NULL::uuid,
        'pagamenti.fn_get_saldo_fattura', 'p_fattura_id (obbligatorio, maggiore di zero)'
      );
    END IF;

    IF p_escludi_contabile_riga_id IS NOT NULL AND p_escludi_contabile_riga_id <= 0 THEN
      PERFORM script.fn_log_and_raise_error(
        'database', 'pagamenti.fn_get_saldo_fattura', 'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
        jsonb_build_object(
          'detail', 'p_escludi_contabile_riga_id, se fornito, deve essere maggiore di zero',
          'p_fattura_id', p_fattura_id,
          'p_escludi_contabile_riga_id', p_escludi_contabile_riga_id
        ),
        NULL::uuid,
        'pagamenti.fn_get_saldo_fattura', 'p_escludi_contabile_riga_id, se fornito, deve essere maggiore di zero'
      );
    END IF;

    RETURN QUERY
        SELECT s.saldo, s.in_lavorazione, s.incassato, s.has_movimenti
          FROM pagamenti.fn_get_saldi_fatture(ARRAY[p_fattura_id], p_escludi_contabile_riga_id) s;

    -- ⚠️ L'id e' valido: e' il documento a non esserci. Codice
    --    diverso dal guard di parametro perche' il rimedio e'
    --    diverso. E la tabella ha la RLS: «non esiste» e «non la
    --    vedi» arrivano qui allo stesso modo, per scelta.
    IF NOT FOUND THEN
      PERFORM script.fn_log_and_raise_error(
        'database', 'pagamenti.fn_get_saldo_fattura', 'E_FATTURA_NON_TROVATA',
        jsonb_build_object('detail','Fattura non trovata', 'fattura_id', p_fattura_id),
        NULL::uuid,
        p_fattura_id::text
      );
    END IF;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_get_saldo_fattura(p_fattura_id bigint, p_escludi_contabile_riga_id bigint)
IS 'Il saldo di un DOCUMENTO, in tre numeri: saldo = totale_a_pagare meno i movimenti attivi; in_lavorazione = quanto e'' gia'' dichiarato su righe contabili pronte sotto una testata non finale; incassato = quanto di cio'' che e'' registrato e'' denaro davvero arrivato. E'' la porta a un elemento del nucleo pagamenti.fn_get_saldi_fatture, dove sta la formula; qui restano il guard di parametro (E_PAGAMENTI_CHIAMATA_NON_VALIDA, TECNICO) e l''errore sul documento che non c''e'' (E_FATTURA_NON_TROVATA). incassato esclude i centri is_fondo_fattura e is_compensazione, che saldano il documento per trasferimento senza che in banca entri niente, e i movimenti senza centro: «canale non dichiarato» non e'' «denaro arrivato». saldo e in_lavorazione restano due colonne e non si sommano: il registrato e il dichiarato sono due stati dello stesso denaro. p_escludi_contabile_riga_id toglie dai due conti la riga che chi chiede sta scrivendo, e il suo movimento, come in pagamenti.fn_get_saldo_rata. La fattura ha la RLS: «non esiste» e «non la vedi» danno lo stesso errore, per scelta. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
