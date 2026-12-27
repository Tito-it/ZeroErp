{% include-markdown "it/dbzero/vendite/manual/trgfn_fatture_righe_importo.md" %}
# ⚙️ Funzione `trgfn_fatture_righe_importo`

```sql
CREATE FUNCTION trgfn_fatture_righe_importo()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_fatture_righe_importo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: l'importo di riga esiste sempre ed e' coerente con quantita',
--        prezzo e sconto della riga stessa.
-- Regole: sempre ai centesimi, col metodo commerciale. Nessuna
--         configurazione lo cambia: l'arrotondamento configurabile vale solo
--         sul totale a pagare (vendite.fn_ricalcola_totali_fattura), dove lo
--         scarto si riporta sulla fattura successiva.
BEGIN
    NEW.imponibile_riga := script.fn_arrotonda_importo(
        script.fn_imponibile_riga(NEW.qta, NEW.prezzo_unitario, NEW.sconto_percentuale),
        2,
        'HALF_UP'
    );

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_fatture_righe_importo()
IS 'Calcola vendite.fatture_righe.imponibile_riga a ogni INSERT e UPDATE: l''imponibile pieno di script.fn_imponibile_riga (quantita'' per prezzo, meno lo sconto), arrotondato ai centesimi con HALF_UP da script.fn_arrotonda_importo. Decimali e metodo sono fissi: ne'' i parametri dell''emittente ne'' le regole dell''articolo li cambiano. L''arrotondamento configurabile vale solo sul totale a pagare. Un valore passato da chi scrive viene sovrascritto. Non tocca la quantita'': il suo arrotondamento e'' una regola della singola attivita'', a monte.';
```

</div>

---
{% include-markdown "signature-core.md" %}
