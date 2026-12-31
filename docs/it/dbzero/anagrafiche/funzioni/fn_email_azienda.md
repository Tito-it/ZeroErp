{% include-markdown "it/dbzero/anagrafiche/manual/fn_email_azienda.md" %}
# ⚙️ Funzione `fn_email_azienda`

```sql
CREATE FUNCTION fn_email_azienda(p_emittente_soggetto_ruolo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_email_azienda(p_emittente_soggetto_ruolo_id bigint)
 RETURNS character varying
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_soggetto anagrafiche.soggetti_ruoli.soggetto_id%TYPE;
    v_email    anagrafiche.contatti.email%TYPE;
BEGIN
    -- Scopo: l'indirizzo di posta dell'azienda, dai suoi contatti. NULL se
    --   l'azienda non ne ha uno, o se il ruolo non e' di un'azienda.
    IF p_emittente_soggetto_ruolo_id IS NULL OR p_emittente_soggetto_ruolo_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_email_azienda', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_emittente_soggetto_ruolo_id',
                               'valore',    p_emittente_soggetto_ruolo_id),
            NULL::uuid,
            'p_emittente_soggetto_ruolo_id obbligatorio e > 0');
    END IF;

    SELECT sr.soggetto_id
      INTO v_soggetto
      FROM anagrafiche.emittenti_fiscali ef
      JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ef.soggetto_ruolo_id
     WHERE ef.soggetto_ruolo_id = p_emittente_soggetto_ruolo_id;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    -- Il contatto del ruolo di emittente, poi quello del soggetto: il primo
    -- predefinito che ha un'email.
    SELECT pe.email
      INTO v_email
      FROM script.fn_contatto_predefinito_con_email(
               v_soggetto, p_emittente_soggetto_ruolo_id, NULL) pe;

    RETURN v_email;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_email_azienda(p_emittente_soggetto_ruolo_id bigint)
IS 'L''indirizzo di posta di un''azienda (emittente fiscale), dato il suo ruolo: l''email del contatto predefinito del ruolo di emittente, altrimenti di quello del soggetto, il primo che ne ha una (script.fn_contatto_predefinito_con_email). NULL se nessun predefinito dell''azienda ha un''email, e se il ruolo non e'' di un''azienda. E'' l''indirizzo a cui chi riceve una mail d''azienda risponde (config.email_outbox.rispondi_a), e quello senza il quale il negozio dell''area clienti non si apre (anagrafiche.trgfn_emittenti_fiscali_utilities_guard_negozio_senza_email) e che non si toglie finche'' il negozio e'' aperto (anagrafiche.trgfn_contatti_guard_email_azienda_negozio). Il ruolo e'' obbligatorio: E_PARAMETRO_INVALIDO. SECURITY DEFINER: la risposta non dipende da quali contatti vede chi chiama, e rende il solo indirizzo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
