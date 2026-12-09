# ⚙️ Funzione `trgfn_token_monouso_veste_dal_meta`

```sql
CREATE FUNCTION trgfn_token_monouso_veste_dal_meta()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_token_monouso_veste_dal_meta()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- La veste dell'invito dal JSON, se la colonna e' vuota e la chiave
    -- porta un numero. Non solleva: il resto lo giudicano il CHECK del
    -- ponte e la FK composita.
    IF NEW.identita_id IS NULL
       AND NEW.meta ->> 'identita_id' ~ '^[0-9]{1,18}$' THEN
        NEW.identita_id := (NEW.meta ->> 'identita_id')::bigint;
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_token_monouso_veste_dal_meta()
IS 'Il ponte col backend su config.token_monouso, fase a01: copia meta.identita_id nella colonna identita_id quando la colonna e'' vuota e la chiave porta un numero. Non solleva: una chiave che non e'' un numero la rifiuta chk_token_monouso_veste_come_meta, una veste che non e'' della credenziale la FK composita. Si ritira, col CHECK, quando il backend scrive la colonna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
