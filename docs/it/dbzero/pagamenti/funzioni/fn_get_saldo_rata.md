{% include-markdown "it/dbzero/pagamenti/manual/fn_get_saldo_rata.md" %}
# ⚙️ Funzione `fn_get_saldo_rata`

```sql
CREATE FUNCTION fn_get_saldo_rata(p_scadenza_id bigint, p_escludi_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_saldo_rata(p_scadenza_id bigint, p_escludi_contabile_riga_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(saldo numeric, in_lavorazione numeric, incassato numeric, has_movimenti boolean)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: il saldo di UNA rata — la porta a un elemento del nucleo
--        pagamenti.fn_get_saldi_rate. Qui stanno il guard di
--        parametro e l'errore; la formula sta nel nucleo.
BEGIN
    -- =========================================================
    -- Guard di parametro: un id nullo o non positivo non esce da
    -- nessuna interfaccia — lo produce solo un chiamante rotto.
    -- =========================================================
    IF p_scadenza_id IS NULL OR p_scadenza_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_get_saldo_rata',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_scadenza_id', 'valore', p_scadenza_id),
            NULL::uuid,
            'pagamenti.fn_get_saldo_rata',
            'p_scadenza_id obbligatorio e maggiore di zero');
    END IF;

    IF p_escludi_contabile_riga_id IS NOT NULL AND p_escludi_contabile_riga_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_get_saldo_rata',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_escludi_contabile_riga_id',
                               'valore', p_escludi_contabile_riga_id),
            NULL::uuid,
            'pagamenti.fn_get_saldo_rata',
            'p_escludi_contabile_riga_id, se fornito, deve essere maggiore di zero');
    END IF;

    -- =========================================================
    -- La formula sta nel NUCLEO: qui si chiede per un elemento.
    -- ⚠️ La tabella ha la RLS: «non esiste» e «non la vedi»
    --    arrivano qui allo stesso modo (zero righe), ed e' la
    --    stessa scelta gia' fatta da fn_get_saldo_fattura. Dove
    --    la differenza conta — il guard di coerenza — la domanda
    --    si fa fuori dalla row security con
    --    script.fn_check_scadenza_di_fattura.
    -- =========================================================
    RETURN QUERY
        SELECT r.saldo, r.in_lavorazione, r.incassato, r.has_movimenti
          FROM pagamenti.fn_get_saldi_rate(ARRAY[p_scadenza_id], p_escludi_contabile_riga_id) r;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_get_saldo_rata',
            'E_RATA_NON_TROVATA',
            jsonb_build_object('scadenza_id', p_scadenza_id),
            NULL::uuid,
            p_scadenza_id::text);
    END IF;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_get_saldo_rata(p_scadenza_id bigint, p_escludi_contabile_riga_id bigint)
IS 'Il saldo di una RATA, in tre numeri: saldo = importo della rata meno i movimenti registrati; in_lavorazione = quanto e'' gia'' dichiarato su righe contabili pronte ma non ancora registrato; incassato = quanto di cio'' che e'' registrato e'' denaro davvero arrivato. E'' la porta a un elemento del nucleo pagamenti.fn_get_saldi_rate, dove sta la formula; qui restano il guard di parametro (E_PAGAMENTI_CHIAMATA_NON_VALIDA, TECNICO) e l''errore sulla rata che non c''e'' (E_RATA_NON_TROVATA). incassato esclude i centri is_fondo_fattura e is_compensazione, che saldano per trasferimento senza che in banca entri niente, e i movimenti senza centro. saldo e in_lavorazione restano due colonne: chi vuole sapere quanto spazio c''e'' ancora fa saldo - in_lavorazione, ed e'' cio'' che fa il guard di capienza. p_escludi_contabile_riga_id: chi sta scrivendo una riga chiede quanto spazio c''era prima di lei. La tabella delle rate ha la RLS: «non esiste» e «non la vedi» danno lo stesso errore; dove la differenza conta si usa script.fn_check_scadenza_di_fattura, che gira fuori dalla row security. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
