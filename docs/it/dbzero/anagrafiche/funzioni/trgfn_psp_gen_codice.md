{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_psp_gen_codice.md" %}
# ⚙️ Funzione `trgfn_psp_gen_codice`

```sql
CREATE FUNCTION trgfn_psp_gen_codice()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_psp_gen_codice()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$ BEGIN   IF (NEW.codice IS NULL OR btrim(NEW.codice::text) = '') THEN     NEW.codice := script.fn_generate_codice('psp');   END IF;   RETURN NEW; END; $function$

COMMENT ON FUNCTION anagrafiche.trgfn_psp_gen_codice()
IS 'Trigger BEFORE INSERT OR UPDATE OF codice su anagrafiche.psp: se codice e'' NULL o vuoto lo scrive script.fn_generate_codice(''psp''). Un valore dato da chi scrive resta il suo. La crea, la riscrive e la toglie script.trgfn_config_sistema_codici_sync_gen_codice, dalla riga psp di config.sistema_codici: non si modifica a mano.';
```

</div>

---
{% include-markdown "signature-core.md" %}
