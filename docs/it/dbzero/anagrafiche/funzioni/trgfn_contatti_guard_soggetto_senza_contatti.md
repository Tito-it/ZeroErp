{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_contatti_guard_soggetto_senza_contatti.md" %}
# ⚙️ Funzione `trgfn_contatti_guard_soggetto_senza_contatti`

```sql
CREATE FUNCTION trgfn_contatti_guard_soggetto_senza_contatti()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti';
BEGIN
    -- =========================================================
    -- Scopo:
    --   Un soggetto ha sempre almeno un contatto, di qualunque
    --   contesto: la regola si giudica dove un contatto se ne va.
    --
    -- Regole:
    --   - si giudica al COMMIT (constraint trigger differito), cosi'
    --     l'ultimo contatto si sostituisce nella stessa transazione;
    --   - il soggetto giudicato e' quello che il contatto lascia
    --     (OLD.soggetto_id): alla cancellazione, o al cambio di soggetto;
    --   - il soggetto che non c'e' piu' (la cascata della sua
    --     cancellazione) non si giudica;
    --   - la riga del soggetto si prende FOR NO KEY UPDATE prima di
    --     contare: due transazioni che tolgono ciascuna l'ultimo contatto
    --     di un contesto diverso si mettono in fila, e la seconda vede la
    --     cancellazione della prima;
    --   - nessun contatto rimasto: E_SOGGETTO_NO_CONTATTI;
    --   - il rifiuto porta il BERSAGLIO SOGGETTO (script.fn_bersaglio_di_riga,
    --     dal vocabolario config.tipi_entita): l'operatore apre il soggetto
    --     e ne corregge i contatti.
    -- =========================================================
    IF TG_OP = 'UPDATE' AND OLD.soggetto_id IS NOT DISTINCT FROM NEW.soggetto_id THEN
        RETURN NULL;
    END IF;

    PERFORM 1
       FROM anagrafiche.soggetti s
      WHERE s.id = OLD.soggetto_id
        FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    IF NOT EXISTS (SELECT 1
                     FROM anagrafiche.contatti c
                    WHERE c.soggetto_id = OLD.soggetto_id)
    THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SOGGETTO_NO_CONTATTI',
            jsonb_build_object('tabella',     TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'operazione',  TG_OP,
                               'contatto_id', OLD.id,
                               'soggetto_id', OLD.soggetto_id)
            || jsonb_strip_nulls(jsonb_build_object(
                   'bersaglio', script.fn_bersaglio_di_riga('anagrafiche', 'soggetti',
                                                            'id', OLD.soggetto_id::text))),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NULL;  -- AFTER: ritorno ignorato
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti()
IS 'Un soggetto ha sempre almeno un contatto, di qualunque contesto: al COMMIT, il soggetto che un contatto lascia (cancellato, o passato a un altro soggetto) deve averne ancora uno, altrimenti E_SOGGETTO_NO_CONTATTI, col bersaglio SOGGETTO (script.fn_bersaglio_di_riga): l''operatore apre il soggetto e ne corregge i contatti. L''ultimo contatto si sostituisce nella stessa transazione; la cascata della cancellazione del soggetto non si giudica. Prende la riga del soggetto FOR NO KEY UPDATE prima di contare, cosi'' due cancellazioni concorrenti degli ultimi contatti si mettono in fila. La nascita del soggetto la giudica anagrafiche.trgfn_soggetti_guard_soggetto_contatti. SECURITY DEFINER: anagrafiche.contatti ha la row security, e il contatto rimasto puo'' essere del ruolo cliente di un''altra azienda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
