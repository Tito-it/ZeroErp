{% include-markdown "it/dbzero/pagamenti/manual/fn_prendi_lucchetti_fatture.md" %}
# ⚙️ Funzione `fn_prendi_lucchetti_fatture`

```sql
CREATE FUNCTION fn_prendi_lucchetti_fatture(p_fattura_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_prendi_lucchetti_fatture(p_fattura_ids bigint[])
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: mettere in fila, fino alla fine della transazione, chi legge lo
--   spazio delle stesse fatture per decidere se un importo ci rientra.
-- ⚠️ Lettura e presa in due tempi: prima le chiavi ORDINATE, poi una alla
--    volta. In una SELECT sola il piano potrebbe prendere i lucchetti prima
--    di ordinare.
DECLARE
    v_chiave integer;  -- un hash: nessuna colonna
BEGIN
    FOR v_chiave IN
        SELECT DISTINCT hashtext(x.fattura_id::text) AS chiave
          FROM unnest(p_fattura_ids) AS x(fattura_id)
         WHERE num_nulls(x.fattura_id) = 0
         ORDER BY chiave
    LOOP
        PERFORM pg_advisory_xact_lock(hashtext('pagamenti.capienza.fattura'), v_chiave);
    END LOOP;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_prendi_lucchetti_fatture(p_fattura_ids bigint[])
IS 'Prende, fino alla fine della transazione, il lucchetto sullo spazio di ogni fattura dell''elenco: chi abbina denaro alla stessa fattura si mette in fila, e legge lo spazio che l''altro ha lasciato. Una sede sola per la chiave e per l''ordine di presa (chiavi distinte, ordinate): chi tocca piu'' fatture le passa tutte insieme prima di scrivere. Gli elementi NULL non chiedono niente; un elenco vuoto o NULL e'' «nessuna fattura», non un errore. La chiamano pagamenti.trgfn_vendite_contabili_righe_guard_rata, prima di leggere la capienza, e pagamenti.fn_ripensa_righe, per tutte le destinazioni. Riservata al proprietario: l''applicazione ci arriva dai verbi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
