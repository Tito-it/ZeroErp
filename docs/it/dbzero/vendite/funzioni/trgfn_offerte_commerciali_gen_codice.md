{% include-markdown "it/dbzero/vendite/manual/trgfn_offerte_commerciali_gen_codice.md" %}
# ⚙️ Funzione `trgfn_offerte_commerciali_gen_codice`

```sql
CREATE FUNCTION trgfn_offerte_commerciali_gen_codice()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_offerte_commerciali_gen_codice()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$ BEGIN   IF (NEW.codice IS NULL OR btrim(NEW.codice::text) = '') THEN     NEW.codice := script.fn_generate_codice('offerta_commerciale');   END IF;   RETURN NEW; END; $function$

COMMENT ON FUNCTION vendite.trgfn_offerte_commerciali_gen_codice()
IS 'Trigger BEFORE INSERT OR UPDATE OF codice su vendite.offerte_commerciali: se codice e'' NULL o vuoto lo scrive script.fn_generate_codice(''offerta_commerciale''). Un valore dato da chi scrive resta il suo. La crea, la riscrive e la toglie script.trgfn_config_sistema_codici_sync_gen_codice, dalla riga offerta_commerciale di config.sistema_codici: non si modifica a mano.';
```

</div>

---
{% include-markdown "signature-core.md" %}
