{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_specializzazione_guard_soggetto_acceso.md" %}
# ⚙️ Funzione `trgfn_specializzazione_guard_soggetto_acceso`

```sql
CREATE FUNCTION trgfn_specializzazione_guard_soggetto_acceso()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_chi CONSTANT text := 'anagrafiche.trgfn_specializzazione_guard_soggetto_acceso';
    v_soggetto_id anagrafiche.soggetti.id%TYPE;
    v_attivo      anagrafiche.soggetti.attivo%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Una specializzazione di ruolo (fornitore, azienda, vettore, PSP,
    --   reseller) si accende solo su un soggetto acceso: un ruolo acceso
    --   ha sempre il soggetto acceso.
    --
    -- Regole:
    --   - riga spenta, o accesa che resta accesa sullo stesso ruolo:
    --     niente da giudicare;
    --   - nasce accesa, passa ad accesa o cambia ruolo da accesa: il
    --     soggetto del ruolo deve essere acceso, altrimenti
    --     E_RUOLO_SOGGETTO_SPENTO;
    --   - la riga del soggetto si legge FOR SHARE: chi spegne il soggetto
    --     nello stesso momento aspetta, o si fa aspettare
    --     (anagrafiche.trgfn_soggetti_guard_ruoli_accesi);
    --   - il ruolo che non c'e' lo dice la FK.
    -- =========================================================
    IF NOT NEW.attivo THEN
        RETURN NEW;
    END IF;
    IF TG_OP = 'UPDATE'
       AND OLD.attivo
       AND OLD.soggetto_ruolo_id IS NOT DISTINCT FROM NEW.soggetto_ruolo_id
    THEN
        RETURN NEW;
    END IF;

    SELECT s.id, s.attivo
      INTO v_soggetto_id, v_attivo
      FROM anagrafiche.soggetti_ruoli sr
      JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
     WHERE sr.id = NEW.soggetto_ruolo_id
       FOR SHARE OF s;

    IF FOUND AND NOT v_attivo THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_RUOLO_SOGGETTO_SPENTO',
            jsonb_build_object('campo',             'attivo',
                               'tabella',           TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'soggetto_ruolo_id', NEW.soggetto_ruolo_id,
                               'soggetto_id',       v_soggetto_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_specializzazione_guard_soggetto_acceso()
IS 'Una specializzazione di ruolo si accende solo su un soggetto acceso: un ruolo acceso ha sempre il soggetto acceso. Montata BEFORE INSERT OR UPDATE su emittenti_fiscali, fornitori, psp, resellers e vettori: giudica la riga che nasce accesa, che passa ad accesa o che cambia ruolo da accesa, e solleva E_RUOLO_SOGGETTO_SPENTO (campo attivo). Legge la riga del soggetto FOR SHARE, cosi'' non si incrocia con chi spegne il soggetto (anagrafiche.trgfn_soggetti_guard_ruoli_accesi). La risorsa umana non la monta: la lega al soggetto il require generato dall''automazione ATTIVO sulla sua FK soggetto_id. Il ruolo senza interruttore nasce solo su un soggetto acceso per il require generato su anagrafiche.soggetti_ruoli.';
```

</div>

---
{% include-markdown "signature-core.md" %}
