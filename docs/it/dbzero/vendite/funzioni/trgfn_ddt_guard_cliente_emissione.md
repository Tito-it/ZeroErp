# ⚙️ Funzione `trgfn_ddt_guard_cliente_emissione`

```sql
CREATE FUNCTION trgfn_ddt_guard_cliente_emissione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_ddt_guard_cliente_emissione()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_emissione config.stati_doc_ddt.emissione%TYPE;
    v_motivo    jsonb;
BEGIN
    SELECT sdd.emissione INTO v_emissione
      FROM config.stati_doc_ddt sdd
     WHERE sdd.id = NEW.stato_doc_ddt_id;

    -- Uno stato che non si legge non e' l'emissione.
    IF v_emissione IS NOT TRUE THEN
        RETURN NEW;
    END IF;

    -- I soli due motivi del cliente, nell'ordine della check: gli altri li
    -- sollevano i guard che ne portano il nome.
    -- Il codice e' scritto qui, non letto dal motivo: chi cerca dove nasce un
    -- codice lo trova, e le due frasi non hanno segnaposto.
    FOR v_motivo IN
        SELECT m
          FROM jsonb_array_elements(script.fn_check_ddt_emittibile(NEW)) AS m
    LOOP
        IF v_motivo ->> 'codice' = 'E_DDT_SOGGETTO_DA_VERIFICARE' THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite', TG_NAME, 'E_DDT_SOGGETTO_DA_VERIFICARE',
                jsonb_build_object('ddt_id', NEW.id, 'numero', NEW.numero)
                    || coalesce(v_motivo -> 'dettaglio', '{}'::jsonb),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        ELSIF v_motivo ->> 'codice' = 'E_DDT_VENDITA_DA_CONFERMARE' THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite', TG_NAME, 'E_DDT_VENDITA_DA_CONFERMARE',
                jsonb_build_object('ddt_id', NEW.id, 'numero', NEW.numero)
                    || coalesce(v_motivo -> 'dettaglio', '{}'::jsonb),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;
    END LOOP;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_ddt_guard_cliente_emissione()
IS 'Il gate all''emissione della bolla sul cliente: scatta quando la bolla e'' nello stato di emissione (la colonna emissione di config.stati_doc_ddt) e solleva, il primo che trova, i due motivi del cliente di script.fn_check_ddt_emittibile, la stessa check della capability: E_DDT_SOGGETTO_DA_VERIFICARE (il cliente si e'' iscritto da se'' e nessuno l''ha controllato) ed E_DDT_VENDITA_DA_CONFERMARE (il cliente e'' sospeso e la vendita non e'' confermata). Gli altri motivi li sollevano i guard che ne portano il nome. Le due frasi non nominano la bolla: l''id e il numero viaggiano nel contesto dell''errore.';
```

</div>

---
{% include-markdown "signature-core.md" %}
