{% include-markdown "it/dbzero/script/manual/fn_url_porta_principale.md" %}
# ⚙️ Funzione `fn_url_porta_principale`

```sql
CREATE FUNCTION fn_url_porta_principale(p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_url_porta_principale(p_emittente_soggetto_ruolo_id bigint)
 RETURNS character varying
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_url    anagrafiche.emittenti_fiscali_porte.url%TYPE;
    v_codice anagrafiche.emittenti_fiscali.codice%TYPE;
BEGIN
    IF p_emittente_soggetto_ruolo_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'script.fn_url_porta_principale', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id),
            NULL::uuid,
            'script.fn_url_porta_principale',
            'azienda mancante');
    END IF;

    SELECT p.url
      INTO v_url
      FROM anagrafiche.emittenti_fiscali_porte p
     WHERE p.emittente_soggetto_ruolo_id = p_emittente_soggetto_ruolo_id
       AND p.principale;

    IF v_url IS NULL THEN
        -- Il codice dell'azienda nel messaggio: l'id non dice niente a chi legge.
        SELECT ef.codice
          INTO v_codice
          FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.soggetto_ruolo_id = p_emittente_soggetto_ruolo_id;
        PERFORM script.fn_log_and_raise_error(
            'script', 'script.fn_url_porta_principale', 'E_AZIENDA_SENZA_PORTA',
            jsonb_build_object('campo', 'emittente_soggetto_ruolo_id',
                               'emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id),
            NULL::uuid,
            coalesce(v_codice::text, p_emittente_soggetto_ruolo_id::text));
    END IF;

    RETURN v_url;
END;
$function$

COMMENT ON FUNCTION script.fn_url_porta_principale(p_emittente_soggetto_ruolo_id bigint)
IS 'L''url pubblico della porta principale di un''azienda (anagrafiche.emittenti_fiscali_porte, principale): da qui partono i link ai clienti che non nascono da una richiesta, come l''invito di una veste CLIENTE. Senza porta principale E_AZIENDA_SENZA_PORTA (campo emittente_soggetto_ruolo_id): un link altrove porterebbe il cliente dove la sua veste non si apre. Azienda NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. La chiamano il backend, per comporre il link, e i verbi dell''invito (anagrafiche.fn_invita_veste, anagrafiche.fn_togli_revoca_veste), che senza porta principale non partono.';
```

</div>

---
{% include-markdown "signature-core.md" %}
