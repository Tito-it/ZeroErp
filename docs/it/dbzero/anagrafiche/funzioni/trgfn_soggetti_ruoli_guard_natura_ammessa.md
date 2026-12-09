{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_ruoli_guard_natura_ammessa.md" %}
# ⚙️ Funzione `trgfn_soggetti_ruoli_guard_natura_ammessa`

```sql
CREATE FUNCTION trgfn_soggetti_ruoli_guard_natura_ammessa()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Guard: la natura (macro-tipologia) del soggetto e' ammessa per il
-- ruolo che nasce. La matrice la legge
-- anagrafiche.fn_nature_ammesse_per_ruolo, con «matrice assente =
-- libero». Solo all'INSERT: il tipo del ruolo non si cambia (lucchetto
-- E_SOGGETTO_RUOLO_TIPO_IMMUTABILE), il soggetto nemmeno.
DECLARE
    v_tipo_soggetto_id  config.tipi_soggetto.id%TYPE;
    v_vincolato         boolean;  -- il ruolo ha una matrice: nessuna colonna
    v_ammessa           boolean;  -- la natura del soggetto e' ammessa: nessuna colonna
    v_ruolo             config.tipi_ruoli.descrizione%TYPE;
    v_natura            config.tipi_soggetto.descrizione%TYPE;
BEGIN
    -- La macro-tipologia del soggetto: NULL se il soggetto non ha natura.
    SELECT tsd.tipo_soggetto_id
      INTO v_tipo_soggetto_id
      FROM anagrafiche.soggetti s
      JOIN config.tipi_soggetto_dettaglio tsd ON tsd.id = s.tipo_soggetto_dettaglio_id
     WHERE s.id = NEW.soggetto_id;

    SELECT bool_or(n.vincolato),
           bool_or(n.ammessa AND n.tipo_soggetto_id = v_tipo_soggetto_id)
      INTO v_vincolato, v_ammessa
      FROM anagrafiche.fn_nature_ammesse_per_ruolo(NEW.tipo_ruolo_id,
                                                  script.fn_data_operativa()) n;

    -- Caso A: nessuna matrice per il ruolo -> nature libere
    IF NOT COALESCE(v_vincolato, false) THEN
        RETURN NEW;
    END IF;

    SELECT COALESCE(tr.descrizione, tr.codice_interno)
      INTO v_ruolo
      FROM config.tipi_ruoli tr
     WHERE tr.id = NEW.tipo_ruolo_id;

    -- Caso B: matrice definita, soggetto senza natura
    IF v_tipo_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'trgfn_soggetti_ruoli_guard_natura_ammessa',
            'E_RUOLO_NATURA_TIPO_DET_NULL',
            jsonb_build_object(
                'campo',         'tipo_soggetto_dettaglio_id',
                'soggetto_id',   NEW.soggetto_id,
                'tipo_ruolo_id', NEW.tipo_ruolo_id),
            NULL::uuid,
            v_ruolo);
    END IF;

    -- Caso C: la natura e' ammessa, attiva e valida oggi
    IF NOT COALESCE(v_ammessa, false) THEN
        SELECT COALESCE(ts.descrizione, ts.id)
          INTO v_natura
          FROM config.tipi_soggetto ts
         WHERE ts.id = v_tipo_soggetto_id;

        PERFORM script.fn_log_and_raise_error(
            'database',
            'trgfn_soggetti_ruoli_guard_natura_ammessa',
            'E_RUOLO_NATURA_NON_AMMESSA',
            jsonb_build_object(
                'campo',            'tipo_ruolo_id',
                'soggetto_id',      NEW.soggetto_id,
                'tipo_ruolo_id',    NEW.tipo_ruolo_id,
                'tipo_soggetto_id', v_tipo_soggetto_id),
            NULL::uuid,
            v_ruolo,
            v_natura);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa()
IS 'Guard di anagrafiche.soggetti_ruoli (BEFORE INSERT): la macro-tipologia del soggetto e'' ammessa per il ruolo che nasce, secondo anagrafiche.fn_nature_ammesse_per_ruolo alla data operativa: ruolo senza nessuna riga di matrice = libero; con una riga, anche spenta, il ruolo e'' vincolato, e la natura passa solo con una riga attiva e valida. Rifiuti: E_RUOLO_NATURA_NON_AMMESSA (campo tipo_ruolo_id) ed E_RUOLO_NATURA_TIPO_DET_NULL (soggetto senza natura, campo tipo_soggetto_dettaglio_id), con le descrizioni di ruolo e natura nella frase, senza id. Solo all''INSERT: il tipo del ruolo non si cambia (lucchetto E_SOGGETTO_RUOLO_TIPO_IMMUTABILE) e il soggetto nemmeno (E_SOGGETTO_RUOLO_SOGGETTO_IMMUTABILE). Una riga di matrice spenta non tocca i ruoli che esistono: la configurazione vale alla scrittura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
