{% include-markdown "it/dbzero/config/manual/fn_email_bozza_crea.md" %}
# ⚙️ Funzione `fn_email_bozza_crea`

```sql
CREATE FUNCTION fn_email_bozza_crea(p_dati jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_crea(p_dati jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: la nascita di una bozza di mail, dai campi p_dati. Ritorna l'id.
DECLARE
    v_chi     text := 'config.fn_email_bozza_crea';  -- un nome: nessuna colonna
    v_utente  config.user_emittenti_fiscali.auth_user_id%TYPE;
    -- NUDO di proposito: nomi di colonna, nessuna colonna di cui sia il riflesso.
    v_ammesse text[] := ARRAY['ambito', 'emittente_fiscale_id', 'unita_organizzativa_id',
                              'pratica_id', 'soggetto_ruolo_id', 'auth_user_id',
                              'destinatario', 'destinatari_cc', 'oggetto', 'corpo_html',
                              'corpo_testo', 'email_account_id', 'email_template_id',
                              'contesto_json'];
    -- NUDO di proposito: la riga scritta, come la rende il BB di scrittura.
    v_riga    jsonb;
    -- NUDO di proposito: i campi che il verbo scrive da se'.
    v_suoi    jsonb;
    v_azienda anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE;
    v_rispondi config.email_outbox.rispondi_a%TYPE;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM config.fn_email_guard_autore(v_utente);

    -- 1) I campi: lo stato e l'autore non si passano.
    PERFORM script.fn_guard_campi_ammessi(
        p_dati, v_ammesse, 'database', v_chi, '{}'::jsonb);

    -- 2) L'ambito si dichiara: il default della colonna e' SISTEMA, e una
    --    bozza che tace nascerebbe di sistema.
    IF NULLIF(btrim(p_dati ->> 'ambito'), '') IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_VALIDAZIONE',
            jsonb_build_object('campo', 'ambito'),
            NULL::uuid,
            'la bozza dichiara il suo ambito');
    END IF;

    v_suoi := jsonb_build_object('stato', 'DRAFT', 'creato_da_user_id', v_utente);

    -- 3) La mail d'azienda: la prepara il solo processo delle mail del
    --    negozio, e chi la riceve risponde all'azienda. L'indirizzo si legge
    --    dai contatti dell'azienda, non si passa.
    IF btrim(p_dati ->> 'ambito') = 'AZIENDA' THEN
        PERFORM config.fn_email_guard_ambito_azienda(v_utente, v_chi);

        -- L'azienda si dichiara: il parametro che manca.
        IF NULLIF(btrim(p_dati ->> 'emittente_fiscale_id'), '') IS NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', v_chi, 'E_VALIDAZIONE',
                jsonb_build_object('campo', 'emittente_fiscale_id'),
                NULL::uuid,
                'la mail d''azienda dichiara la sua azienda');
        END IF;

        SELECT ef.soggetto_ruolo_id
          INTO v_azienda
          FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.id = (p_dati ->> 'emittente_fiscale_id')::bigint;

        -- L'azienda dichiarata non c'e'. Chi chiama e' il processo, non una
        -- persona: e' un valore sbagliato nel chiamante, col suo codice.
        IF NOT FOUND THEN
            PERFORM script.fn_log_and_raise_error(
                'database', v_chi, 'E_EMAIL_AZIENDA_INESISTENTE',
                jsonb_build_object('emittente_fiscale_id',
                                   (p_dati ->> 'emittente_fiscale_id')::bigint),
                NULL::uuid,
                p_dati ->> 'emittente_fiscale_id');
        END IF;

        v_rispondi := anagrafiche.fn_email_azienda(v_azienda);

        IF v_rispondi IS NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', v_chi, 'E_EMAIL_AZIENDA_SENZA_INDIRIZZO',
                jsonb_build_object('emittente_fiscale_id',
                                   (p_dati ->> 'emittente_fiscale_id')::bigint),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;

        v_suoi := v_suoi || jsonb_build_object('rispondi_a', v_rispondi);
    END IF;

    -- 4) La riga. Perimetro, forma e padri li giudicano la RLS, i CHECK e i
    --    trigger della tabella.
    v_riga := script.fn_scrivi_riga_da_jsonb(
                  'config.email_outbox'::regclass,
                  p_dati || v_suoi);

    RETURN (v_riga ->> 'id')::bigint;
END$function$

COMMENT ON FUNCTION config.fn_email_bozza_crea(p_dati jsonb)
IS 'Verbo: fa nascere la bozza di una mail (config.email_outbox, stato DRAFT) dai campi di p_dati, e ne ritorna l''id. E'' la sola nascita di una bozza: la compongono anche i verbi che la preparano da un documento. Campi ammessi: ambito (obbligatorio: REPARTO, OPERATORE, SISTEMA, oppure AZIENDA per il solo processo delle mail del negozio), emittente_fiscale_id, unita_organizzativa_id, pratica_id, soggetto_ruolo_id (la controparte), auth_user_id (l''utente a cui la mail e'' diretta), destinatario, destinatari_cc, oggetto, corpo_html, corpo_testo, email_account_id, email_template_id, contesto_json; un campo fuori elenco e'' E_CAMPO_NON_AMMESSO. Lo stato e l''autore non si passano: la bozza nasce DRAFT, di chi la crea. Senza ambito: E_VALIDAZIONE. La mail d''azienda (AZIENDA) la prepara il solo processo invia_conferme_negozio (config.fn_email_guard_ambito_azienda; ogni altro E_EMAIL_BOZZA_AMBITO_NON_AMMESSO), dichiara la sua azienda (senza: E_VALIDAZIONE, campo emittente_fiscale_id; un''azienda che non esiste: E_EMAIL_AZIENDA_INESISTENTE) e nasce con rispondi_a, l''indirizzo dell''azienda letto da anagrafiche.fn_email_azienda: non si passa, e se l''azienda non ne ha uno la bozza non nasce (E_EMAIL_AZIENDA_SENZA_INDIRIZZO). Il destinatario puo'' mancare: si scrive dopo, e serve alla conferma. Permesso: config.fn_email_guard_autore (l''azione invia_email, oppure l''identita'' viva del processo invia_conferme_negozio) (E_PERMESSO_NEGATO). INVOKER: il perimetro lo giudica la RLS, la forma i CHECK e i trigger della tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
