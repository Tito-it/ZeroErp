{% include-markdown "it/dbzero/script/manual/fn_imponibile_riga.md" %}
# ⚙️ Funzione `fn_imponibile_riga`

```sql
CREATE FUNCTION fn_imponibile_riga(p_quantita numeric, p_prezzo_unitario numeric, p_sconto_percentuale numeric)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_imponibile_riga(p_quantita numeric, p_prezzo_unitario numeric, p_sconto_percentuale numeric)
 RETURNS numeric
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    -- ⭐ La forma e' quella che le otto copie scrivevano, byte per
    --   byte nell'aritmetica: prima quantita' x prezzo, poi il
    --   fattore di sconto. Cambiare l'ordine delle moltiplicazioni
    --   non cambia il valore esatto ma cambia la SCALA del numeric
    --   risultante, cioe' come esce a video un valore non arrotondato.
    -- ⛔ Nessun COALESCE su prezzo o quantita': NULL deve uscire NULL.
    SELECT (p_quantita * p_prezzo_unitario)
         * (1::numeric - COALESCE(p_sconto_percentuale, 0::numeric) / 100::numeric);
$function$

COMMENT ON FUNCTION script.fn_imponibile_riga(p_quantita numeric, p_prezzo_unitario numeric, p_sconto_percentuale numeric)
IS 'Sede unica dell''imponibile di una riga di documento: quantita'' x prezzo x (1 - sconto/100), a precisione piena. Prezzo o quantita'' NULL -> NULL, mai zero: lo zero sarebbe indistinguibile da una riga che vale zero. Sconto NULL -> nessuno sconto. ⚠️ Nessun arrotondamento: lo decide chi consuma (due decimali per mostrare, somma piena poi arrotondata per il riepilogo IVA, script.fn_arrotonda_importo per la fattura). La usano le viste di riga e di riepilogo IVA dei documenti, i cruscotti di fatturazione, il ricalcolo IVA del preventivo e il trigger dell''importo di fattura. Tipi numeric e non %TYPE: serve righe di documenti diversi. IMMUTABLE, PARALLEL SAFE; non STRICT, perche'' lo sconto NULL e'' un caso normale.';
```

</div>

---
{% include-markdown "signature-core.md" %}
