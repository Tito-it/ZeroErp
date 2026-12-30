# ⚙️ Funzione `trgfn_carrelli_versione`

```sql
CREATE FUNCTION trgfn_carrelli_versione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.trgfn_carrelli_versione()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
BEGIN
    -- Scopo: l'indirizzo di consegna che cambia alza la versione del carrello.
    --   Una colonna riscritta uguale non e' un cambio.
    IF NEW.consegna_indirizzo_id IS DISTINCT FROM OLD.consegna_indirizzo_id
       OR NEW.consegna_indirizzo_soggetto_id IS DISTINCT FROM OLD.consegna_indirizzo_soggetto_id THEN
        NEW.versione := OLD.versione + 1;
    END IF;
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION shop.trgfn_carrelli_versione()
IS 'Trigger BEFORE UPDATE OF consegna_indirizzo_id, consegna_indirizzo_soggetto_id di shop.carrelli, fase a15: se l''indirizzo di consegna cambia, la versione del carrello sale di uno. Vale anche quando l''indirizzo scelto viene cancellato e la chiave si svuota. La versione la confronta shop.fn_carrello_conferma con quella che il cliente ha visto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
