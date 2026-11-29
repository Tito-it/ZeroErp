{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_emittenti_fiscali_guard_ritiro_gestore.md" %}
# ⚙️ Funzione `trgfn_emittenti_fiscali_guard_ritiro_gestore`

```sql
CREATE FUNCTION trgfn_emittenti_fiscali_guard_ritiro_gestore()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_sr_id        anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE;
    v_codice       anagrafiche.emittenti_fiscali.codice%TYPE;
    v_obsoleto_dal anagrafiche.emittenti_fiscali.obsoleto_dal%TYPE;
    -- text: il nome della colonna da accendere, che dipende dal lato montato
    v_campo        text;
BEGIN
    -- =========================================================
    -- Scopo: il gestore globale (il collegamento is_default) e una
    --   data di ritiro non stanno sulla stessa azienda, nemmeno con
    --   una data futura (brief-db-revisione-anagrafiche D-T12-4).
    --   Due montaggi: l'azienda (si scrive la data) e il collegamento
    --   (nasce o si sposta il gestore).
    -- =========================================================
    IF TG_TABLE_NAME = 'emittenti_fiscali' THEN
        -- togliere la data, o riscrivere la stessa, passa sempre
        IF NEW.obsoleto_dal IS NULL
           OR (TG_OP = 'UPDATE' AND OLD.obsoleto_dal IS NOT DISTINCT FROM NEW.obsoleto_dal) THEN
            RETURN NEW;
        END IF;
        IF NOT EXISTS (SELECT 1
                         FROM anagrafiche.emittenti_fiscali_billing_account l
                        WHERE l.emittente_soggetto_ruolo_id = NEW.soggetto_ruolo_id
                          AND l.is_default) THEN
            RETURN NEW;
        END IF;
        v_sr_id        := NEW.soggetto_ruolo_id;
        v_codice       := NEW.codice;
        v_obsoleto_dal := NEW.obsoleto_dal;
        v_campo        := 'obsoleto_dal';
    ELSE
        -- il collegamento: conta solo il gestore globale, quando nasce
        -- o cambia azienda (o diventa gestore)
        IF NOT NEW.is_default
           OR (TG_OP = 'UPDATE'
               AND OLD.is_default
               AND OLD.emittente_soggetto_ruolo_id IS NOT DISTINCT FROM NEW.emittente_soggetto_ruolo_id) THEN
            RETURN NEW;
        END IF;
        SELECT e.soggetto_ruolo_id, e.codice, e.obsoleto_dal
          INTO v_sr_id, v_codice, v_obsoleto_dal
          FROM anagrafiche.emittenti_fiscali e
         WHERE e.soggetto_ruolo_id = NEW.emittente_soggetto_ruolo_id;
        -- azienda assente: la rifiuta la FK, col suo messaggio
        IF v_obsoleto_dal IS NULL THEN
            RETURN NEW;
        END IF;
        v_campo := 'emittente_soggetto_ruolo_id';
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'database',
        TG_NAME,
        'E_EMITTENTE_RITIRO_GESTORE_GLOBALE',
        jsonb_build_object(
            'emittente_soggetto_ruolo_id', v_sr_id,
            'obsoleto_dal',                v_obsoleto_dal,
            'campo',                       v_campo
        ) || jsonb_strip_nulls(jsonb_build_object(
            'bersaglio', script.fn_bersaglio_di_riga('anagrafiche', 'emittenti_fiscali',
                                                     'soggetto_ruolo_id', v_sr_id::text))),
        NULL::uuid,
        VARIADIC ARRAY[v_codice::text]
    );
    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore()
IS 'Guard: il gestore globale (il collegamento is_default di anagrafiche.emittenti_fiscali_billing_account) e una data di ritiro (anagrafiche.emittenti_fiscali.obsoleto_dal) non stanno sulla stessa azienda, anche con una data futura -> E_EMITTENTE_RITIRO_GESTORE_GLOBALE, VARIADIC il codice dell''azienda, bersaglio sull''azienda. Montata sull''azienda (BEFORE INSERT OR UPDATE OF obsoleto_dal: l''azienda col gestore non riceve la data; campo obsoleto_dal) e sul collegamento (BEFORE INSERT OR UPDATE OF emittente_soggetto_ruolo_id, is_default: il gestore non nasce ne'' si sposta su un''azienda con la data; campo emittente_soggetto_ruolo_id). Togliere la data, o riscriverla uguale, passa. Letture da invocante: le due tabelle non hanno la row security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
