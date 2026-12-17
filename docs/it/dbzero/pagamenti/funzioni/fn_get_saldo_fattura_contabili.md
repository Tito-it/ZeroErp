{% include-markdown "it/dbzero/pagamenti/manual/fn_get_saldo_fattura_contabili.md" %}
# ⚙️ Funzione `fn_get_saldo_fattura_contabili`

```sql
CREATE FUNCTION fn_get_saldo_fattura_contabili(p_fattura_id bigint, p_escludi_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_saldo_fattura_contabili(p_fattura_id bigint, p_escludi_contabile_riga_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(saldo_contabile numeric, has_righe_postabili boolean)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: il dichiarato di UN documento, e se c'e' almeno una riga che lo
--        compone. Quali righe contano lo dice
--        pagamenti.fn_get_righe_in_lavorazione.
BEGIN
  IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'database', 'pagamenti.fn_get_saldo_fattura_contabili', 'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
      jsonb_build_object(
        'detail', 'fattura_id obbligatoria e maggiore di zero',
        'p_fattura_id', p_fattura_id
      ),
      NULL::uuid,
      'pagamenti.fn_get_saldo_fattura_contabili', 'p_fattura_id (obbligatorio, maggiore di zero)'
    );
  END IF;

  -- Un id di esclusione fornito e non positivo non esce da nessuna
  -- interfaccia: lo produce solo un chiamante rotto (TECNICO).
  IF p_escludi_contabile_riga_id IS NOT NULL AND p_escludi_contabile_riga_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'database', 'pagamenti.fn_get_saldo_fattura_contabili', 'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
      jsonb_build_object(
        'detail', 'p_escludi_contabile_riga_id, se fornito, deve essere maggiore di zero',
        'p_fattura_id', p_fattura_id,
        'p_escludi_contabile_riga_id', p_escludi_contabile_riga_id
      ),
      NULL::uuid,
      'pagamenti.fn_get_saldo_fattura_contabili', 'p_escludi_contabile_riga_id, se fornito, deve essere maggiore di zero'
    );
  END IF;

  RETURN QUERY
  SELECT COALESCE(sum(r.importo), 0)::numeric AS saldo_contabile,
         count(*) > 0                         AS has_righe_postabili
    FROM pagamenti.fn_get_righe_in_lavorazione(ARRAY[p_fattura_id]) r
   WHERE p_escludi_contabile_riga_id IS NULL
      OR r.contabile_riga_id <> p_escludi_contabile_riga_id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_get_saldo_fattura_contabili(p_fattura_id bigint, p_escludi_contabile_riga_id bigint)
IS 'Il denaro dichiarato su una fattura e non ancora registrato: la somma delle righe di pagamenti.fn_get_righe_in_lavorazione (attive, in uno stato postabile, sotto una distinta non finale), e se ce ne sono. p_escludi_contabile_riga_id toglie una riga dal conto: chi la sta scrivendo chiede quanto era dichiarato prima di lei, come in pagamenti.fn_get_saldo_rata. Un id nullo o non positivo e'' E_PAGAMENTI_CHIAMATA_NON_VALIDA (TECNICO). STABLE, INVOKER: somma le righe che chi legge vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
