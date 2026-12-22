{% include-markdown "it/dbzero/config/manual/fn_email_bozza_allega_file.md" %}
# ⚙️ Funzione `fn_email_bozza_allega_file`

```sql
CREATE FUNCTION fn_email_bozza_allega_file(p_email_outbox_id bigint, p_nome_file text, p_mime_type character varying, p_dimensione_bytes bigint, p_file_path character varying, p_origine character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_allega_file(p_email_outbox_id bigint, p_nome_file text, p_mime_type character varying, p_dimensione_bytes bigint, p_file_path character varying, p_origine character varying DEFAULT 'UPLOAD'::character varying)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: la riga di un file caricato (o del template) fra gli allegati di una bozza.
DECLARE
    v_chi    text := 'config.fn_email_bozza_allega_file';  -- un nome: nessuna colonna
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_bozza  config.email_outbox%ROWTYPE;
    v_id     config.email_allegato.id%TYPE;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_azione(v_utente, 'invia_email');

    -- 1) Da qui entra un file con un percorso: la stampa ha la sua strada.
    IF p_origine IS NULL OR p_origine = 'DOCUMENTO' OR NULLIF(btrim(p_file_path), '') IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_VALIDAZIONE',
            jsonb_build_object('email_outbox_id', p_email_outbox_id,
                               'origine', p_origine,
                               'file_path', p_file_path),
            NULL::uuid,
            'un file caricato ha il suo percorso e un''origine che non e'' DOCUMENTO');
    END IF;

    -- 2) La bozza, bloccata, e i suoi limiti.
    v_bozza := config.fn_email_bozza_prendi(p_email_outbox_id, v_chi);

    PERFORM config.fn_email_bozza_guard_limiti_allegati(
                v_bozza.id, v_bozza.emittente_fiscale_id, p_nome_file, p_dimensione_bytes, v_chi);

    -- 3) La riga. Il formato lo giudica il guard della tabella.
    INSERT INTO config.email_allegato
           (email_outbox_id, nome_file, mime_type, dimensione_bytes, file_path, origine)
    VALUES (v_bozza.id, p_nome_file, p_mime_type, p_dimensione_bytes, p_file_path, p_origine)
    RETURNING id INTO v_id;

    RETURN v_id;
END
$function$

COMMENT ON FUNCTION config.fn_email_bozza_allega_file(p_email_outbox_id bigint, p_nome_file text, p_mime_type character varying, p_dimensione_bytes bigint, p_file_path character varying, p_origine character varying)
IS 'Verbo: aggiunge a una bozza di mail la riga di un file caricato, e ne ritorna l''id. Il file sullo storage lo scrive chi chiama: qui entrano nome, tipo MIME, peso e percorso. p_origine: UPLOAD (il default) o TEMPLATE; il file di una stampa si allega con config.fn_email_bozza_allega_documento, e DOCUMENTO o un percorso vuoto qui sono E_VALIDAZIONE. I limiti di numero e di peso li giudica config.fn_email_bozza_guard_limiti_allegati; il formato il guard della tabella (E_EMAIL_FORMATO_NON_AMMESSO). Solo in bozza: E_EMAIL_BOZZA_NOT_FOUND, E_EMAIL_NON_BOZZA. Permesso: l''azione invia_email. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
