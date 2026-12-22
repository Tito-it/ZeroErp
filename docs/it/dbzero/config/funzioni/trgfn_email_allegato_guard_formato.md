{% include-markdown "it/dbzero/config/manual/trgfn_email_allegato_guard_formato.md" %}
# ⚙️ Funzione `trgfn_email_allegato_guard_formato`

```sql
CREATE FUNCTION trgfn_email_allegato_guard_formato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_email_allegato_guard_formato()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il tipo MIME di un allegato e' fra quelli che la posta
    --   ammette (config.email_formati_ammessi), per ogni origine.
    --
    -- Regole:
    --   - si confronta minuscolo: il vocabolario dei formati lo
    --     tiene minuscolo, e un tipo MIME non distingue le maiuscole;
    --   - in modifica giudica il valore che CAMBIA: il salvataggio
    --     che riscrive la riga uguale passa, anche se la lista nel
    --     frattempo si e' ristretta.
    -- =========================================================
    IF TG_OP = 'UPDATE' AND NEW.mime_type IS NOT DISTINCT FROM OLD.mime_type THEN
        RETURN NEW;
    END IF;

    IF NOT EXISTS (SELECT 1
                     FROM config.email_formati_ammessi a
                     JOIN config.formati_file f ON f.id = a.formato_file_id
                    WHERE f.mime_type = lower(NEW.mime_type)) THEN
        PERFORM script.fn_log_and_raise_error(
            'config', TG_NAME::text, 'E_EMAIL_FORMATO_NON_AMMESSO',
            jsonb_build_object('table',     TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'id',        NEW.id,
                               'mime_type', NEW.mime_type,
                               'campo',     'mime_type'),
            NULL::uuid,
            NEW.nome_file,
            NEW.mime_type);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_email_allegato_guard_formato()
IS 'Guard: il tipo MIME di un allegato di una mail (config.email_allegato.mime_type) e'' fra i formati che la posta ammette, cioe'' quelli elencati in config.email_formati_ammessi sul vocabolario config.formati_file. Vale per ogni origine dell''allegato e per ogni strada che lo scrive. Il confronto e'' in minuscolo. In modifica giudica solo il valore che cambia: il salvataggio che riscrive la riga uguale passa. Codice E_EMAIL_FORMATO_NON_AMMESSO, con il nome del file e il formato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
