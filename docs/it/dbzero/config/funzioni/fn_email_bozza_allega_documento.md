{% include-markdown "it/dbzero/config/manual/fn_email_bozza_allega_documento.md" %}
# ⚙️ Funzione `fn_email_bozza_allega_documento`

```sql
CREATE FUNCTION fn_email_bozza_allega_documento(p_email_outbox_id bigint, p_documento_generato_file_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_allega_documento(p_email_outbox_id bigint, p_documento_generato_file_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il file di una stampa emessa fra gli allegati di una bozza.
DECLARE
    v_chi    text := 'config.fn_email_bozza_allega_documento';  -- un nome: nessuna colonna
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_bozza  config.email_outbox%ROWTYPE;
    v_nome   documenti.documenti_generati_file.file_name%TYPE;
    v_mime   documenti.documenti_generati_file.mime_type%TYPE;
    v_peso   documenti.documenti_generati_file.file_size_bytes%TYPE;
    v_id     config.email_allegato.id%TYPE;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM config.fn_email_guard_autore(v_utente);

    -- 1) La bozza, bloccata.
    v_bozza := config.fn_email_bozza_prendi(p_email_outbox_id, v_chi);

    -- 2) Il file della stampa, sotto la RLS di chi chiama: quello che non
    --    si vede non c'e'.
    SELECT f.file_name, f.mime_type, f.file_size_bytes
      INTO v_nome, v_mime, v_peso
      FROM documenti.documenti_generati_file f
     WHERE f.id = p_documento_generato_file_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_EMAIL_FILE_STAMPA_NON_TROVATO',
            jsonb_build_object('email_outbox_id', v_bozza.id,
                               'documento_generato_file_id', p_documento_generato_file_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 3) Lo stesso file c'e' gia': la risposta e' la riga che c'e'.
    SELECT a.id INTO v_id
      FROM config.email_allegato a
     WHERE a.email_outbox_id = v_bozza.id
       AND a.documento_generato_file_id = p_documento_generato_file_id
     ORDER BY a.id
     LIMIT 1;

    IF FOUND THEN
        RETURN v_id;
    END IF;

    -- 4) I limiti, gli stessi di un file caricato.
    PERFORM config.fn_email_bozza_guard_limiti_allegati(
                v_bozza.id, v_bozza.emittente_fiscale_id, v_nome, v_peso, v_chi);

    -- 5) La riga: indica il file, non lo copia. Azienda, controparte e
    --    formato li giudicano i guard della tabella.
    INSERT INTO config.email_allegato
           (email_outbox_id, nome_file, mime_type, dimensione_bytes, origine,
            documento_generato_file_id)
    VALUES (v_bozza.id, v_nome, v_mime, v_peso, 'DOCUMENTO',
            p_documento_generato_file_id)
    RETURNING id INTO v_id;

    RETURN v_id;
END$function$

COMMENT ON FUNCTION config.fn_email_bozza_allega_documento(p_email_outbox_id bigint, p_documento_generato_file_id bigint)
IS 'Verbo: allega a una bozza di mail il file di una stampa emessa (origine DOCUMENTO), e ritorna l''id dell''allegato. La riga indica il file dove la stampa lo conserva, senza copiarlo; nome, tipo MIME e peso sono quelli del file. Il file si cerca sotto la RLS di chi chiama: quello che non esiste o non si vede e'' E_EMAIL_FILE_STAMPA_NON_TROVATO. Lo stesso file gia'' allegato alla bozza: ritorna la riga che c''e'', senza aggiungerne un''altra. I limiti di numero e di peso li giudica config.fn_email_bozza_guard_limiti_allegati; l''azienda e la controparte del documento (E_EMAIL_ALLEGATO_ALTRA_AZIENDA, E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE) e il formato i guard della tabella. Solo in bozza: E_EMAIL_BOZZA_NOT_FOUND, E_EMAIL_NON_BOZZA. Permesso: config.fn_email_guard_autore (l''azione invia_email, oppure l''identita'' viva del processo invia_conferme_negozio). INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
