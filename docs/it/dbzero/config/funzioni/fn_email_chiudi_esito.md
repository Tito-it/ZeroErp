{% include-markdown "it/dbzero/config/manual/fn_email_chiudi_esito.md" %}
# ⚙️ Funzione `fn_email_chiudi_esito`

```sql
CREATE FUNCTION fn_email_chiudi_esito(p_email_log_id bigint, p_stato character varying, p_errore text, p_inviato_at timestamp with time zone, p_email_account_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_chiudi_esito(p_email_log_id bigint, p_stato character varying, p_errore text DEFAULT NULL::text, p_inviato_at timestamp with time zone DEFAULT NULL::timestamp with time zone, p_email_account_id integer DEFAULT NULL::integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi    text := 'config.fn_email_chiudi_esito';  -- un nome: nessuna colonna
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_ambito config.email_log.ambito%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Scrivere l'ESITO dell'invio di una mail d'azienda, e
    --   lasciarne coerenti la bozza e la storia dei documenti.
    -- =========================================================

    -- 0) La porta: chi puo' spedire, oppure il processo d'invio. Chiudere
    --    un esito non e' spedire: il processo non ha azioni, ha un'identita'.
    v_utente := script.fn_utente_di_sessione(v_chi);
    IF script.fn_scope_identita_processo(v_utente, 'send_pending_emails') IS NOT TRUE THEN
        PERFORM script.fn_guard_azione(v_utente, 'invia_email');
    END IF;

    -- 1) La riga, bloccata e sotto la RLS di chi chiama: quella che non si
    --    vede non c'e'.
    SELECT l.ambito INTO v_ambito
      FROM config.email_log l
     WHERE l.id = p_email_log_id
       FOR UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_EMAIL_LOG_NOT_FOUND',
            jsonb_build_object('email_log_id', p_email_log_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 2) Le mail di sistema hanno la loro porta.
    IF v_ambito = 'SISTEMA' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_EMAIL_LOG_DI_SISTEMA',
            jsonb_build_object('email_log_id', p_email_log_id),
            NULL::uuid,
            p_email_log_id::text);
    END IF;

    -- 3) L'esito, dalla scrittura comune; poi le sue conseguenze.
    PERFORM config.fn_email_log_scrivi_esito(
        'fn_email_chiudi_esito',
        p_email_log_id, p_stato, p_errore, p_inviato_at, p_email_account_id);

    PERFORM config.fn_email_esito_propaga(p_email_log_id);

    RETURN true;
END
$function$

COMMENT ON FUNCTION config.fn_email_chiudi_esito(p_email_log_id bigint, p_stato character varying, p_errore text, p_inviato_at timestamp with time zone, p_email_account_id integer)
IS 'Scrive l''esito dell''invio di una mail d''azienda (ambito REPARTO o OPERATORE): stato (SENT, FAILED, RETRY, SIMULATA), errore, inviato_at, tentativi + 1 e, se passato, l''account da cui l''invio e'' partito; poi ne propaga le conseguenze con config.fn_email_esito_propaga (la bozza, l''evento sui documenti allegati). La chiamano chi ha confermato la bozza, dopo aver spedito, e il processo d''invio a ogni tentativo. La porta: l''azione invia_email oppure l''identita'' viva del processo send_pending_emails; altrimenti E_PERMESSO_NEGATO. La riga si cerca sotto la RLS di chi chiama: quella che non si vede e'' E_EMAIL_LOG_NOT_FOUND. Una mail di sistema e'' E_EMAIL_LOG_DI_SISTEMA: si chiude da config.fn_chiudi_email_sistema. Uno stato che non e'' un esito e'' E_VALIDAZIONE; una riga che ha gia'' un esito finale non lo cambia (E_EMAIL_LOG_ESITO_CHIUSO, dal guard del registro). Con SIMULATA si passa p_inviato_at NULL. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
