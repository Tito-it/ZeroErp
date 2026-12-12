{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_guard_da_verificare.md" %}
# ⚙️ Funzione `trgfn_soggetti_guard_da_verificare`

```sql
CREATE FUNCTION trgfn_soggetti_guard_da_verificare()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_guard_da_verificare()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF ((TG_OP = 'INSERT' AND NEW.da_verificare)
        OR (TG_OP = 'UPDATE' AND NEW.da_verificare IS DISTINCT FROM OLD.da_verificare))
       AND NOT script.fn_is_proprietario_tabella(TG_RELID)
    THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.trgfn_soggetti_guard_da_verificare',
            'E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO',
            jsonb_build_object('campo',      'da_verificare',
                               'operazione', TG_OP,
                               'soggetto_id', NEW.id),
            NULL::uuid,
            TG_OP::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_guard_da_verificare()
IS 'Guard di anagrafiche.soggetti: il segno da_verificare lo scrive solo il proprietario della tabella (script.fn_is_proprietario_tabella), cioe'' la conferma dell''iscrizione che lo accende e anagrafiche.fn_verifica_soggetto che lo spegne, verbi SECURITY DEFINER. Un soggetto che nasce col segno, o un segno che cambia, da ogni altra strada: E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO, campo da_verificare. Un salvataggio che riscrive il segno com''era passa.';
```

</div>

---
{% include-markdown "signature-core.md" %}
