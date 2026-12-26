{% include-markdown "it/dbzero/vendite/manual/fn_fatture_da_conservare.md" %}
# ⚙️ Funzione `fn_fatture_da_conservare`

```sql
CREATE FUNCTION fn_fatture_da_conservare(p_fatture_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_fatture_da_conservare(p_fatture_ids bigint[])
 RETURNS bigint[]
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: fra le fatture di un gruppo che si disfa, quelle da svuotare e
--   CONSERVARE invece di cancellare. Tutte queste condizioni insieme:
--     · liberata da un recupero dei numeri (vendite.recuperi_numeri_fatture);
--     · fermata nella pulizia da almeno un PDF, e da nient'altro;
--     · ogni suo PDF e' superato.
-- Ritorna: gli id in ordine; array vuoto se non ce n'e' nessuna.
-- ⭐ «Senza numero» non si chiede a parte: il numero e' un legame che ferma
--   la pulizia, quindi una fattura numerata ha un fermo che non e' un PDF.
-- ⚠️ Il gruppo e' quello che si disfa INSIEME: il lotto intero, o la fattura
--   sola. Una nota di credito nel gruppo non ferma la sua fattura, una fuori
--   si': passare un gruppo piu' largo farebbe sparire un fermo vero.
BEGIN
    -- Il caso comune: nessuna viene da un recupero, e i legami non si
    -- leggono. Vale anche per il gruppo nullo o vuoto.
    IF NOT EXISTS (SELECT 1
                     FROM vendite.recuperi_numeri_fatture rf
                    WHERE rf.fattura_id = ANY (p_fatture_ids)) THEN
        RETURN ARRAY[]::bigint[];
    END IF;

    RETURN ARRAY(
        SELECT l.fattura_id
          FROM vendite.fn_fatture_legami(p_fatture_ids) l
         WHERE l.ferma_pulizia
           AND EXISTS (SELECT 1
                         FROM vendite.recuperi_numeri_fatture rf
                        WHERE rf.fattura_id = l.fattura_id)
         GROUP BY l.fattura_id
        HAVING bool_and(CASE WHEN l.tipo = 'PDF'
                             THEN documenti.fn_documento_generato_superato(l.record_id)
                             ELSE false END)
         ORDER BY l.fattura_id);
END;
$function$

COMMENT ON FUNCTION vendite.fn_fatture_da_conservare(p_fatture_ids bigint[])
IS 'Fra le fatture di un gruppo che si disfa insieme, quelle da svuotare e conservare invece di cancellare: liberate da un recupero dei numeri (vendite.recuperi_numeri_fatture) e fermate nella pulizia dai soli PDF, almeno uno e tutti superati (documenti.fn_documento_generato_superato). Un altro legame che ferma, o un PDF non superato, le tiene fuori dall''elenco, e la porta resta chiusa. Una fattura recuperata e mai stampata non c''e'': si cancella come le altre. I legami vengono da vendite.fn_fatture_legami, chiesti per il gruppo dato: il lotto intero, o la fattura sola. Ritorna gli id in ordine; gruppo nullo o vuoto: array vuoto. La leggono script.fn_check_lotto_fatture_demolibili e script.fn_check_fattura_eliminabile_da_lotto, che per queste fatture non si fermano, e i verbi vendite.fn_annulla_lotto_da_draft, vendite.fn_riporta_lotto_a_draft e vendite.fn_elimina_fattura_da_lotto. STABLE, SECURITY INVOKER: legge sotto la RLS di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
