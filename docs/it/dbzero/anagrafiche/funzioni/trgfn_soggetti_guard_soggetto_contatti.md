{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_guard_soggetto_contatti.md" %}
# ⚙️ Funzione `trgfn_soggetti_guard_soggetto_contatti`

```sql
CREATE FUNCTION trgfn_soggetti_guard_soggetto_contatti()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_guard_soggetto_contatti()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'anagrafiche.trgfn_soggetti_guard_soggetto_contatti';
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il soggetto nasce con almeno un contatto, di qualunque
    --   contesto (soggetto, ruolo, istanza).
    --
    -- Regole:
    --   - si giudica al COMMIT della transazione che crea il soggetto
    --     (constraint trigger differito su INSERT): il soggetto si
    --     scrive prima dei suoi contatti;
    --   - un contatto vale anche senza recapiti: il processo automatico
    --     nasce con un contatto di riferimento senza canali;
    --   - nessun contatto: E_SOGGETTO_NO_CONTATTI;
    --   - il rifiuto porta il BERSAGLIO SOGGETTO (script.fn_bersaglio_di_riga,
    --     dal vocabolario config.tipi_entita): l'operatore apre il soggetto
    --     e ne corregge i contatti.
    --   Dopo la nascita la regola la tiene
    --   anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti, dove
    --   un contatto se ne va.
    -- =========================================================
    IF NOT EXISTS (SELECT 1
                     FROM anagrafiche.contatti c
                    WHERE c.soggetto_id = NEW.id)
    THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SOGGETTO_NO_CONTATTI',
            jsonb_build_object('tabella',     TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'operazione',  TG_OP,
                               'soggetto_id', NEW.id)
            || jsonb_strip_nulls(jsonb_build_object(
                   'bersaglio', script.fn_bersaglio_di_riga('anagrafiche', 'soggetti',
                                                            'id', NEW.id::text))),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NULL;  -- AFTER: ritorno ignorato
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_guard_soggetto_contatti()
IS 'Il soggetto nasce con almeno un contatto, di qualunque contesto (soggetto, ruolo, istanza), anche senza recapiti. Si giudica al COMMIT della transazione che crea il soggetto, perche'' il soggetto si scrive prima dei suoi contatti; solleva E_SOGGETTO_NO_CONTATTI, col bersaglio SOGGETTO (script.fn_bersaglio_di_riga): l''operatore apre il soggetto e ne corregge i contatti. Dopo la nascita la regola la tiene anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti, sul contatto che se ne va: una modifica del soggetto non paga un contatto cancellato altrove. SECURITY DEFINER: anagrafiche.contatti ha la row security, e il guard conta i contatti di ogni ruolo del soggetto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
