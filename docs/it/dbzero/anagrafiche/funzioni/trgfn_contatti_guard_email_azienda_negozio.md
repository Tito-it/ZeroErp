{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_contatti_guard_email_azienda_negozio.md" %}
# ⚙️ Funzione `trgfn_contatti_guard_email_azienda_negozio`

```sql
CREATE FUNCTION trgfn_contatti_guard_email_azienda_negozio()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_contatti_guard_email_azienda_negozio()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'anagrafiche.trgfn_contatti_guard_email_azienda_negozio';
    v_ruolo anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE;
BEGIN
    -- Scopo: l'azienda col negozio aperto non resta senza indirizzo di
    --   posta. Si giudica al COMMIT, sul soggetto che il contatto lascia.

    -- Una modifica che non tocca niente da cui l'indirizzo dipende.
    IF TG_OP = 'UPDATE'
       AND NEW.email              IS NOT DISTINCT FROM OLD.email
       AND NEW.is_default         IS NOT DISTINCT FROM OLD.is_default
       AND NEW.soggetto_id        IS NOT DISTINCT FROM OLD.soggetto_id
       AND NEW.soggetto_ruolo_id  IS NOT DISTINCT FROM OLD.soggetto_ruolo_id
       AND NEW.istanza_utility_id IS NOT DISTINCT FROM OLD.istanza_utility_id THEN
        RETURN NULL;
    END IF;

    -- Chi non e' un'azienda non ha un negozio: nessuna riga da prendere.
    IF NOT EXISTS (SELECT 1
                     FROM anagrafiche.emittenti_fiscali ef
                     JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ef.soggetto_ruolo_id
                    WHERE sr.soggetto_id = OLD.soggetto_id) THEN
        RETURN NULL;
    END IF;

    -- In fila col guard che apre il negozio. Il soggetto che non c'e' piu'
    -- (la cascata della sua cancellazione) non si giudica.
    PERFORM 1
       FROM anagrafiche.soggetti s
      WHERE s.id = OLD.soggetto_id
        FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    FOR v_ruolo IN
        SELECT ef.soggetto_ruolo_id
          FROM anagrafiche.emittenti_fiscali ef
          JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ef.soggetto_ruolo_id
         WHERE sr.soggetto_id = OLD.soggetto_id
           AND EXISTS (SELECT 1
                         FROM anagrafiche.emittenti_fiscali_utilities efu
                        WHERE efu.emittente_soggetto_ruolo_id = ef.soggetto_ruolo_id
                          AND efu.aperta_negozio)
         ORDER BY ef.soggetto_ruolo_id
    LOOP
        IF anagrafiche.fn_email_azienda(v_ruolo) IS NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'anagrafiche', v_chi, 'E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO',
                jsonb_build_object('campo',                       'email',
                                   'operazione',                  TG_OP,
                                   'contatto_id',                 OLD.id,
                                   'soggetto_id',                 OLD.soggetto_id,
                                   'emittente_soggetto_ruolo_id', v_ruolo)
                || jsonb_strip_nulls(jsonb_build_object(
                       'bersaglio', script.fn_bersaglio_di_riga('anagrafiche', 'soggetti',
                                                                'id', OLD.soggetto_id::text))),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;
    END LOOP;

    RETURN NULL;  -- AFTER: ritorno ignorato
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_contatti_guard_email_azienda_negozio()
IS 'Guard di anagrafiche.contatti: un''azienda con il negozio dell''area clienti aperto (anagrafiche.emittenti_fiscali_utilities.aperta_negozio) non resta senza indirizzo di posta, cioe'' senza un contatto predefinito con l''email (anagrafiche.fn_email_azienda). Si giudica al COMMIT, sul soggetto che il contatto lascia, quando cambia qualcosa da cui l''indirizzo dipende: l''email, il segno di predefinito, il soggetto, il ruolo o l''istanza del contatto, o la sua cancellazione. Rifiuto: E_CONTATTO_EMAIL_AZIENDA_NEGOZIO_APERTO, campo email, col bersaglio sul soggetto dell''azienda; per togliere l''indirizzo si chiude prima il negozio. Sostituire il predefinito nella stessa transazione passa. Il soggetto che non e'' un''azienda esce subito; quello che non c''e'' piu'' non si giudica. Prima di leggere prende la riga del soggetto (FOR NO KEY UPDATE), la stessa di anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email, che ferma il verso opposto. SECURITY DEFINER: la risposta non dipende da che cosa vede chi scrive.';
```

</div>

---
{% include-markdown "signature-core.md" %}
