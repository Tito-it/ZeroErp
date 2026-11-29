{% include-markdown "it/dbzero/vendite/manual/trgfn_contratti_guard_rinnovo_emittente_ritirato.md" %}
# ⚙️ Funzione `trgfn_contratti_guard_rinnovo_emittente_ritirato`

```sql
CREATE FUNCTION trgfn_contratti_guard_rinnovo_emittente_ritirato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_contratti_guard_rinnovo_emittente_ritirato()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_obsoleto_dal anagrafiche.emittenti_fiscali.obsoleto_dal%TYPE;
    v_sr_id        anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: la scadenza del contratto di un'azienda ritirata non
    --   si allunga (D-T12-2b: il contratto in corso arriva alla sua
    --   scadenza, non si rinnova). Accorciare passa.
    -- =========================================================
    IF NOT (   (OLD.valido_al IS NOT NULL AND NEW.valido_al IS NULL)
            OR (OLD.valido_al IS NOT NULL AND NEW.valido_al > OLD.valido_al)) THEN
        RETURN NEW;
    END IF;

    SELECT e.obsoleto_dal, e.soggetto_ruolo_id
      INTO v_obsoleto_dal, v_sr_id
      FROM anagrafiche.emittenti_fiscali e
     WHERE e.id = NEW.emittente_fiscale_id;

    IF script.fn_e_obsoleto(v_obsoleto_dal) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA',
            jsonb_build_object(
                'contratto_id', NEW.id,
                'valido_al',    OLD.valido_al,
                'obsoleto_dal', v_obsoleto_dal,
                'campo',        'valido_al'
            ) || jsonb_strip_nulls(jsonb_build_object(
                'bersaglio', script.fn_bersaglio_di_riga('anagrafiche', 'emittenti_fiscali',
                                                         'soggetto_ruolo_id', v_sr_id::text))),
            NULL::uuid,
            VARIADIC ARRAY[NEW.numero::text]
        );
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION vendite.trgfn_contratti_guard_rinnovo_emittente_ritirato()
IS 'Guard: la scadenza (valido_al) del contratto di un''azienda ritirata alla data operativa (anagrafiche.emittenti_fiscali.obsoleto_dal, script.fn_e_obsoleto) non si allunga, ne'' si toglie -> E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA, VARIADIC il numero del contratto, campo valido_al, bersaglio sull''azienda. Accorciarla, o fissarla su un contratto aperto, passa (cessazione e successione). Il contratto in corso arriva alla sua scadenza e fattura; il rinnovo come contratto nuovo lo ferma la nascita. Montata BEFORE UPDATE con WHEN sul cambio di valido_al.';
```

</div>

---
{% include-markdown "signature-core.md" %}
