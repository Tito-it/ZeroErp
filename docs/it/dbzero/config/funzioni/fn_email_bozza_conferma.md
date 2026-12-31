{% include-markdown "it/dbzero/config/manual/fn_email_bozza_conferma.md" %}
# ⚙️ Funzione `fn_email_bozza_conferma`

```sql
CREATE FUNCTION fn_email_bozza_conferma(p_email_outbox_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_conferma(p_email_outbox_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «invia»: la bozza passa in invio e nasce la riga del registro,
--   coi suoi allegati. Ritorna l'id della riga, che chi chiama spedisce e chiude.
DECLARE
    v_chi     text := 'config.fn_email_bozza_conferma';  -- un nome: nessuna colonna
    v_utente  config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_bozza   config.email_outbox%ROWTYPE;
    v_account config.email_account.id%TYPE;
    -- NUDO di proposito: il valore di un parametro, nessuna colonna.
    v_attesa  integer;
    v_log_id  config.email_log.id%TYPE;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM config.fn_email_guard_autore(v_utente);

    -- 1) La bozza, bloccata: due «invia» insieme non fanno due mail.
    v_bozza := config.fn_email_bozza_prendi(p_email_outbox_id, v_chi);

    -- 2) Una bozza puo' nascere senza destinatario; una mail no.
    IF v_bozza.destinatario IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_EMAIL_BOZZA_SENZA_DESTINATARIO',
            jsonb_build_object('email_outbox_id', v_bozza.id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 3) L'account da cui parte, risolto ADESSO: quello della bozza e' di
    --    quando e' stata preparata, e puo' essersi spento.
    v_account := (config.fn_resolve_email_account(v_bozza.unita_organizzativa_id) ->> 'id')::integer;

    IF v_account IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_EMAIL_ACCOUNT_NON_CONFIGURATO',
            jsonb_build_object('email_outbox_id', v_bozza.id,
                               'unita_organizzativa_id', v_bozza.unita_organizzativa_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 4) Per quanto la riga resta di chi l'ha confermata.
    v_attesa := script.fn_get_parameter_full('email_invio_attesa_minuti', v_bozza.emittente_fiscale_id)::integer;

    IF v_attesa IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_CONFIG_MANCANTE',
            jsonb_build_object('config', 'config.parameters',
                               'parametro', 'email_invio_attesa_minuti'),
            NULL::uuid,
            'il tempo riservato a chi conferma una mail (email_invio_attesa_minuti)');
    END IF;

    -- 5) La riga del registro: in attesa, mai tentata, col prossimo
    --    tentativo nel futuro. Il processo d'invio la prende solo scaduto
    --    quel termine.
    INSERT INTO config.email_log
           (email_account_id, email_template_id, destinatario, destinatari_cc, oggetto,
            corpo_inviato_html, corpo_inviato_testo, stato, tentativi, prossimo_tentativo,
            contesto_json, ambito, unita_organizzativa_id, pratica_id, auth_user_id,
            email_outbox_id, emittente_fiscale_id, creato_da_user_id, soggetto_ruolo_id,
            rispondi_a)
    VALUES (v_account, v_bozza.email_template_id, v_bozza.destinatario, v_bozza.destinatari_cc,
            v_bozza.oggetto, v_bozza.corpo_html, v_bozza.corpo_testo, 'PENDING', 0,
            now() + make_interval(mins => v_attesa),
            v_bozza.contesto_json, v_bozza.ambito, v_bozza.unita_organizzativa_id,
            v_bozza.pratica_id, v_bozza.auth_user_id,
            v_bozza.id, v_bozza.emittente_fiscale_id, v_bozza.creato_da_user_id,
            v_bozza.soggetto_ruolo_id, v_bozza.rispondi_a)
    RETURNING id INTO v_log_id;

    -- 6) La bozza in invio, che punta alla sua riga.
    UPDATE config.email_outbox o
       SET stato        = 'READY',
           email_log_id = v_log_id
     WHERE o.id = v_bozza.id;

    -- 7) Gli allegati si copiano sulla riga: quelli della bozza restano
    --    suoi. Il guard degli allegati lo ammette solo adesso, sulla riga
    --    mai tentata di una bozza in invio.
    INSERT INTO config.email_allegato
           (email_log_id, nome_file, mime_type, dimensione_bytes, file_path, origine,
            documento_generato_file_id, meta)
    SELECT v_log_id, a.nome_file, a.mime_type, a.dimensione_bytes, a.file_path, a.origine,
           a.documento_generato_file_id, a.meta
      FROM config.email_allegato a
     WHERE a.email_outbox_id = v_bozza.id
     ORDER BY a.id;

    RETURN v_log_id;
END$function$

COMMENT ON FUNCTION config.fn_email_bozza_conferma(p_email_outbox_id bigint)
IS 'Verbo: conferma l''invio di una bozza di mail, e ritorna l''id della riga del registro che nasce. In una transazione: nasce la riga di config.email_log in attesa (PENDING, nessun tentativo) con destinatari, oggetto, corpo, ambito, azienda, autore e controparte della bozza, l''indirizzo a cui si risponde (rispondi_a, che ha la sola mail d''azienda) e l''account da cui parte; la bozza passa a READY (in invio) e punta a quella riga; gli allegati della bozza si copiano sulla riga, e quelli della bozza restano suoi. La riga nasce con prossimo_tentativo fra email_invio_attesa_minuti (parametro, col valore dell''azienda): fino ad allora e'' di chi ha confermato, che spedisce e chiude con config.fn_email_chiudi_esito; scaduto il termine la prende il processo d''invio. L''account si risolve alla conferma (config.fn_resolve_email_account sul reparto della bozza), non e'' quello scritto alla preparazione. Rifiuti: la bozza senza destinatario (E_EMAIL_BOZZA_SENZA_DESTINATARIO), nessun account acceso (E_EMAIL_ACCOUNT_NON_CONFIGURATO), il parametro mancante (E_CONFIG_MANCANTE); l''allegato che cita una stampa che non si puo'' piu'' spedire, perche'' la copia degli allegati sul registro passa dal guard config.trgfn_email_allegato_guard_documento: la stampa superata dopo che la bozza e'' nata (E_EMAIL_DOCUMENTO_SUPERATO) e quella di una fattura non ancora inviata allo SDI (E_EMAIL_FATTURA_NON_INVIATA_SDI), e allora si toglie l''allegato e si conferma di nuovo. Solo in bozza: E_EMAIL_BOZZA_NOT_FOUND, E_EMAIL_NON_BOZZA; una bozza in invio non si conferma di nuovo. Permesso: config.fn_email_guard_autore (l''azione invia_email, oppure l''identita'' viva del processo invia_conferme_negozio). INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
