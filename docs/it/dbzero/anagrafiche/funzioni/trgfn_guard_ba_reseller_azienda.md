# ⚙️ Funzione `trgfn_guard_ba_reseller_azienda`

```sql
CREATE FUNCTION trgfn_guard_ba_reseller_azienda()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_guard_ba_reseller_azienda()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il quando del guard dell'azienda del reseller: il lavoro
    --   sta in anagrafiche.fn_guard_ba_reseller_azienda.
    --   TG_ARGV[0] = la colonna di NEW che porta l'id del
    --   billing account: id su billing_account,
    --   billing_account_id sul collegamento d'azienda.
    -- =========================================================
    IF TG_NARGS <> 1 THEN
        PERFORM script.fn_log_and_raise_error(
            TG_TABLE_SCHEMA::text,
            'anagrafiche.trgfn_guard_ba_reseller_azienda',
            'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'detail',    'atteso un argomento: la colonna dell''id del billing account',
                'tabella',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'trigger',   TG_NAME,
                'tg_op',     TG_OP,
                'argomenti', to_jsonb(TG_ARGV)),
            NULL::uuid,
            concat_ws(' ', TG_OP, coalesce(NULLIF(array_to_string(TG_ARGV, ', '), ''), '(nessun argomento)')));
    END IF;

    PERFORM anagrafiche.fn_guard_ba_reseller_azienda(
        (to_jsonb(NEW) ->> TG_ARGV[0])::bigint);
    RETURN NULL;   -- trigger AFTER: il valore di ritorno e' ignorato
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_guard_ba_reseller_azienda()
IS 'Trigger AFTER differito (DEFERRABLE INITIALLY DEFERRED) del guard anagrafiche.fn_guard_ba_reseller_azienda: il reseller di un billing account e'' della sua azienda (E_BA_RESELLER_ALTRA_AZIENDA). TG_ARGV[0] e'' la colonna di NEW con l''id del billing account: id su anagrafiche.billing_account (INSERT o UPDATE OF reseller_id), billing_account_id su anagrafiche.emittenti_fiscali_billing_account (INSERT o UPDATE dell''azienda o del billing account). Differito perche'' il billing account nasce collegato a un''azienda da un trigger AFTER, e un verbo puo'' cambiarla nella stessa transazione. Argomenti sbagliati: E_TRIGGER_ARGOMENTI_INVALIDI.';
```

</div>

---
{% include-markdown "signature-core.md" %}
