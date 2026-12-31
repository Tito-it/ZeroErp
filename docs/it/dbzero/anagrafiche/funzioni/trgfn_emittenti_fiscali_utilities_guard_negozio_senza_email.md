{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email.md" %}
# ⚙️ Funzione `trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email`

```sql
CREATE FUNCTION trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email';
    v_soggetto anagrafiche.soggetti_ruoli.soggetto_id%TYPE;
BEGIN
    -- Scopo: il negozio dell'area clienti si apre solo se l'azienda ha un
    --   indirizzo di posta. Montato WHEN (NEW.aperta_negozio).
    SELECT sr.soggetto_id
      INTO v_soggetto
      FROM anagrafiche.soggetti_ruoli sr
     WHERE sr.id = NEW.emittente_soggetto_ruolo_id;

    -- In fila col guard dei contatti dell'azienda: chi toglie l'indirizzo
    -- prende la stessa riga prima di giudicare.
    PERFORM 1
       FROM anagrafiche.soggetti s
      WHERE s.id = v_soggetto
        FOR NO KEY UPDATE;

    IF anagrafiche.fn_email_azienda(NEW.emittente_soggetto_ruolo_id) IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA',
            jsonb_build_object('campo',                       'aperta_negozio',
                               'utility_id',                  NEW.utility_id,
                               'emittente_soggetto_ruolo_id', NEW.emittente_soggetto_ruolo_id)
            || jsonb_strip_nulls(jsonb_build_object(
                   'bersaglio', script.fn_bersaglio_di_riga('anagrafiche', 'soggetti',
                                                            'id', v_soggetto::text))),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email()
IS 'Guard di anagrafiche.emittenti_fiscali_utilities: il negozio dell''area clienti (aperta_negozio) si apre solo se l''azienda ha un indirizzo di posta, cioe'' se anagrafiche.fn_email_azienda ne rende uno: l''email del contatto predefinito dell''azienda. Da li'' rispondono i clienti alle mail che il negozio manda da solo. Senza: E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA, campo aperta_negozio, col bersaglio sul soggetto dell''azienda, dove si scrive l''email del contatto. Giudica la riga ogni volta che il negozio e'' aperto; chiuderlo passa sempre. Prima di leggere prende la riga del soggetto dell''azienda (FOR NO KEY UPDATE), la stessa che prende anagrafiche.trgfn_contatti_guard_email_azienda_negozio, che ferma il verso opposto: l''indirizzo tolto a negozio aperto. SECURITY DEFINER: la risposta non dipende da quali contatti vede chi scrive.';
```

</div>

---
{% include-markdown "signature-core.md" %}
