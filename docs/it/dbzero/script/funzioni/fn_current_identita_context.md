{% include-markdown "it/dbzero/script/manual/fn_current_identita_context.md" %}
# ⚙️ Funzione `fn_current_identita_context`

```sql
CREATE FUNCTION fn_current_identita_context()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_current_identita_context()
 RETURNS TABLE(current_identita_id bigint, ruolo_applicativo config.ruolo_applicativo, soggetto_ruolo_id bigint)
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: i tre valori del contesto d'identita' della sessione, campo per
    --   campo. Un valore che manca e' NULL e gli altri restano: che la tripla
    --   sia intera lo garantisce chi scrive le GUC, non questa lettura.
    --   La veste e il suo tipo vengono dalle loro sedi; app.soggetto_ruolo_id
    --   la legge solo questa funzione.
    SELECT
        script.fn_identita_di_sessione('script.fn_current_identita_context'),
        script.fn_ruolo_applicativo_di_sessione('script.fn_current_identita_context'),
        NULLIF(current_setting('app.soggetto_ruolo_id', true), '')::bigint;
$function$

COMMENT ON FUNCTION script.fn_current_identita_context()
IS 'I tre valori del contesto d''identità della sessione, in una riga e campo per campo: current_identita_id (script.fn_identita_di_sessione), ruolo_applicativo (script.fn_ruolo_applicativo_di_sessione) e soggetto_ruolo_id (app.soggetto_ruolo_id). Un valore che manca è NULL e gli altri restano: che la tripla sia intera lo garantisce chi scrive le GUC, quindi chi la usa controlla i campi che gli servono. Una veste o un tipo di veste rotti danno E_SCRIPT_CHIAMATA_NON_VALIDA. La legge script.fn_get_user_profile. LANGUAGE sql, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
