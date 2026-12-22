{% include-markdown "it/dbzero/config/manual/fn_email_bozza_guard_limiti_allegati.md" %}
# ⚙️ Funzione `fn_email_bozza_guard_limiti_allegati`

```sql
CREATE FUNCTION fn_email_bozza_guard_limiti_allegati(p_email_outbox_id bigint, p_emittente_fiscale_id bigint, p_nome_file text, p_dimensione_bytes bigint, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_guard_limiti_allegati(p_email_outbox_id bigint, p_emittente_fiscale_id bigint, p_nome_file text, p_dimensione_bytes bigint, p_chi text)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: la bozza puo' ricevere ANCORA un allegato, di questo peso?
DECLARE
    -- NUDI di proposito: valori di parametro e conteggi, nessuna colonna.
    v_max_numero integer;
    v_max_mb     integer;
    v_quanti     integer;
BEGIN
    v_max_numero := script.fn_get_parameter_full('email_allegati_max_numero', p_emittente_fiscale_id)::integer;
    v_max_mb     := script.fn_get_parameter_full('email_allegato_max_mb', p_emittente_fiscale_id)::integer;

    -- Senza i limiti non si allega: un limite che manca non e' «nessun limite».
    IF v_max_numero IS NULL OR v_max_mb IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_CONFIG_MANCANTE',
            jsonb_build_object('config', 'config.parameters',
                               'parametri', jsonb_build_array('email_allegati_max_numero',
                                                              'email_allegato_max_mb')),
            NULL::uuid,
            'i limiti degli allegati di una mail (email_allegati_max_numero, email_allegato_max_mb)');
    END IF;

    SELECT count(*)::integer INTO v_quanti
      FROM config.email_allegato a
     WHERE a.email_outbox_id = p_email_outbox_id;

    IF v_quanti >= v_max_numero THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_EMAIL_ALLEGATI_LIMITE',
            jsonb_build_object('email_outbox_id', p_email_outbox_id,
                               'allegati', v_quanti,
                               'massimo', v_max_numero),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF p_dimensione_bytes > v_max_mb::bigint * 1024 * 1024 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_EMAIL_ALLEGATO_TROPPO_GRANDE',
            jsonb_build_object('email_outbox_id', p_email_outbox_id,
                               'dimensione_bytes', p_dimensione_bytes,
                               'massimo_mb', v_max_mb),
            NULL::uuid,
            p_nome_file::text, v_max_mb::text);
    END IF;
END
$function$

COMMENT ON FUNCTION config.fn_email_bozza_guard_limiti_allegati(p_email_outbox_id bigint, p_emittente_fiscale_id bigint, p_nome_file text, p_dimensione_bytes bigint, p_chi text)
IS 'Guard dei verbi che allegano a una bozza di mail: la bozza puo'' ricevere ancora un allegato, di questo peso? I limiti sono i parametri email_allegati_max_numero ed email_allegato_max_mb, coi valori che valgono per l''azienda della mail (script.fn_get_parameter_full), uguali per ogni origine dell''allegato. La bozza ha gia'' il massimo: E_EMAIL_ALLEGATI_LIMITE. Il file pesa piu'' del massimo: E_EMAIL_ALLEGATO_TROPPO_GRANDE, col nome e il limite. Un parametro che manca: E_CONFIG_MANCANTE, non «nessun limite». p_chi e'' il nome del verbo, per il log. Non scrive. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
