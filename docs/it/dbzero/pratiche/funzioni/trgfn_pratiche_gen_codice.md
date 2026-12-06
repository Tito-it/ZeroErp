{% include-markdown "it/dbzero/pratiche/manual/trgfn_pratiche_gen_codice.md" %}
# ⚙️ Funzione `trgfn_pratiche_gen_codice`

```sql
CREATE FUNCTION trgfn_pratiche_gen_codice()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.trgfn_pratiche_gen_codice()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$ BEGIN   IF (NEW.codice IS NULL OR btrim(NEW.codice::text) = '') THEN     NEW.codice := script.fn_generate_codice('pratica');   END IF;   RETURN NEW; END; $function$

COMMENT ON FUNCTION pratiche.trgfn_pratiche_gen_codice()
IS 'Trigger BEFORE INSERT OR UPDATE OF codice su pratiche.pratiche: se codice e'' NULL o vuoto lo scrive script.fn_generate_codice(''pratica''). Un valore dato da chi scrive resta il suo. La crea, la riscrive e la toglie script.trgfn_config_sistema_codici_sync_gen_codice, dalla riga pratica di config.sistema_codici: non si modifica a mano.';
```

</div>

---
{% include-markdown "signature-core.md" %}
