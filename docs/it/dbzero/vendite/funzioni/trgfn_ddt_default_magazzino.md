# ⚙️ Funzione `trgfn_ddt_default_magazzino`

```sql
CREATE FUNCTION trgfn_ddt_default_magazzino()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_ddt_default_magazzino()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: una bolla nata senza magazzino prende il predefinito della sua
--   azienda, se e' in uso. Solo se manca: chi lo sceglie vince.
DECLARE
    v_magazzino_id magazzino.magazzini.id%TYPE;
BEGIN
    IF NEW.magazzino_id IS NULL AND NEW.emittente_fiscale_id IS NOT NULL THEN
        SELECT m.id INTO v_magazzino_id
          FROM magazzino.magazzini m
         WHERE m.emittente_fiscale_id = NEW.emittente_fiscale_id
           AND m.predefinito
           AND m.attivo
           AND NOT script.fn_e_obsoleto(m.obsoleto_dal);
        NEW.magazzino_id := v_magazzino_id;   -- NULL se non c'e' un predefinito
    END IF;
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_ddt_default_magazzino()
IS 'BEFORE INSERT su vendite.ddt: se magazzino_id manca, prende il magazzino predefinito dell''azienda della bolla (uno solo per azienda, uq_mag_magazzini_predefinito_emittente), attivo e non ritirato. Nessun predefinito: resta NULL, e se la bolla muove merce lo chiede la check dell''emissione. Gira dopo il trigger che risolve l''azienda: una bolla nata da un ordine la riceve dalla sorgente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
