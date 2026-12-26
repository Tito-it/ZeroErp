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
-- Guard: il soggetto ha una natura, se il ruolo la chiede
-- (config.tipi_ruoli.natura_richiesta), e la sua natura di dettaglio e'
-- ammessa per il ruolo che nasce. La seconda risposta la da'
-- anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo: la matrice delle
-- macro-tipologie («matrice assente = libero») e il flag del privato del
-- tipo di ruolo. Solo all'INSERT: il tipo del ruolo non si cambia
-- (lucchetto E_SOGGETTO_RUOLO_TIPO_IMMUTABILE), il soggetto nemmeno; una
-- natura scritta non si svuota, e quella che cambia la giudica
-- anagrafiche.fn_check_cambio_natura_soggetto, con la stessa funzione.
DECLARE
    v_tsd_id      anagrafiche.soggetti.tipo_soggetto_dettaglio_id%TYPE;
    v_tipo_sogg   config.tipi_soggetto_dettaglio.tipo_soggetto_id%TYPE;
    v_ruolo       config.tipi_ruoli.descrizione%TYPE;
    v_richiesta   config.tipi_ruoli.natura_richiesta%TYPE;
    v_natura      config.tipi_soggetto_dettaglio.descrizione%TYPE;
BEGIN
    -- La natura di dettaglio del soggetto: NULL se non ne ha.
    SELECT s.tipo_soggetto_dettaglio_id, tsd.tipo_soggetto_id,
           COALESCE(tsd.descrizione, tsd.codice_interno)
      INTO v_tsd_id, v_tipo_sogg, v_natura
      FROM anagrafiche.soggetti s
      LEFT JOIN config.tipi_soggetto_dettaglio tsd ON tsd.id = s.tipo_soggetto_dettaglio_id
     WHERE s.id = NEW.soggetto_id;

    SELECT COALESCE(tr.descrizione, tr.codice_interno), tr.natura_richiesta
      INTO v_ruolo, v_richiesta
      FROM config.tipi_ruoli tr
     WHERE tr.id = NEW.tipo_ruolo_id;

    -- Caso A: il soggetto non ha natura. Lo decide il solo flag del ruolo:
    -- senza natura non c'e' niente da confrontare con la matrice.
    IF v_tsd_id IS NULL THEN
        IF COALESCE(v_richiesta, true) THEN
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
        RETURN NEW;
    END IF;

    -- Caso B: la natura non e' ammessa oggi (la macro-tipologia dalla
    -- matrice, il privato dal flag del ruolo). Un ruolo libero le ammette
    -- tutte.
    IF NOT EXISTS (
            SELECT 1
              FROM anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(
                       NEW.tipo_ruolo_id, script.fn_data_operativa()) n
             WHERE n.tipo_soggetto_dettaglio_id = v_tsd_id
               AND n.ammessa) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'trgfn_soggetti_ruoli_guard_natura_ammessa',
            'E_RUOLO_NATURA_NON_AMMESSA',
            jsonb_build_object(
                'campo',                      'tipo_ruolo_id',
                'soggetto_id',                NEW.soggetto_id,
                'tipo_ruolo_id',              NEW.tipo_ruolo_id,
                'tipo_soggetto_id',           v_tipo_sogg,
                'tipo_soggetto_dettaglio_id', v_tsd_id),
            NULL::uuid,
            v_ruolo,
            v_natura);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa()
IS 'Guard di anagrafiche.soggetti_ruoli (BEFORE INSERT), due domande. Il soggetto senza natura non riceve ruoli: prima la natura, poi i ruoli, anche se il tipo di ruolo non ha una matrice; fa eccezione il tipo di ruolo con config.tipi_ruoli.natura_richiesta = false (il processo automatico, il cui soggetto non e'' un''anagrafica). La natura di dettaglio di chi ce l''ha e'' ammessa per il ruolo secondo anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo alla data operativa: la macro-tipologia dalla matrice (ruolo senza nessuna riga = libero; con una riga, anche spenta, la natura passa solo con una riga attiva e valida) e il privato dal flag config.tipi_ruoli.privato_ammesso (un ruolo che non lo ammette non nasce su un privato, la ditta individuale si''). Ogni strada che fa nascere un ruolo passa di qui. Rifiuti: E_RUOLO_NATURA_TIPO_DET_NULL (soggetto senza natura, campo tipo_soggetto_dettaglio_id, nella frase il ruolo) ed E_RUOLO_NATURA_NON_AMMESSA (campo tipo_ruolo_id, nella frase il ruolo e la natura di dettaglio), senza id nella frase. Solo all''INSERT: il tipo del ruolo non si cambia (lucchetto E_SOGGETTO_RUOLO_TIPO_IMMUTABILE) e il soggetto nemmeno (E_SOGGETTO_RUOLO_SOGGETTO_IMMUTABILE); una natura scritta non si svuota, e quella che cambia la giudica anagrafiche.fn_check_cambio_natura_soggetto con la stessa regola. Una configurazione cambiata non tocca i ruoli che esistono: vale alla scrittura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
