{% include-markdown "it/dbzero/script/manual/fn_check_invia_email_documento.md" %}
# ⚙️ Funzione `fn_check_invia_email_documento`

```sql
CREATE FUNCTION fn_check_invia_email_documento(p_documento_generato_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_invia_email_documento(p_documento_generato_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: questa stampa si puo' spedire per email, da chi sta guardando? '[]' se
--   si', altrimenti il motivo. La chiamano il verbo config.fn_email_bozza_da_documento,
--   che ne solleva il motivo, e la superficie documenti.vw_documenti_generati_azioni.
-- ⭐ Il permesso invia_email non e' un motivo: chi non lo ha non vede il gesto.
DECLARE
    v_chi       text := 'script.fn_check_invia_email_documento';  -- un nome: nessuna colonna
    v_emittente documenti.documenti_generati.emittente_fiscale_id%TYPE;
    v_titolo    documenti.documenti_generati.titolo%TYPE;
BEGIN
    IF p_documento_generato_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('documento_generato_id', p_documento_generato_id),
            NULL::uuid,
            v_chi,
            'documento mancante');
    END IF;

    SELECT d.emittente_fiscale_id, d.titolo
      INTO v_emittente, v_titolo
      FROM documenti.documenti_generati d
     WHERE d.id = p_documento_generato_id;

    IF NOT FOUND THEN
        RETURN '[]'::jsonb;   -- documento inesistente o invisibile: decide il chiamante
    END IF;

    -- Chi guarda lavora dentro l'azienda del documento? La posta si prepara
    -- e si legge dentro un'azienda scelta: senza, il documento si vede e la
    -- sua mail no.
    IF NOT script.fn_scope_email_azienda_scelta(
               script.fn_get_emittenti_scope_pk_ids(script.fn_utente_di_sessione(v_chi)),
               v_emittente) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_EMAIL_AZIENDA_NON_SCELTA',
            'reason',     'AZIENDA_NON_SCELTA',
            'reason_key', 'documenti.generati.invia_email_reason.azienda_non_scelta',
            'dettaglio',  jsonb_build_object('documento_generato_id', p_documento_generato_id,
                                             'emittente_fiscale_id', v_emittente),
            'valori',     jsonb_build_array()));
    END IF;

    -- La stampa ha il suo file principale: e' cio' che la mail allega.
    IF NOT EXISTS (SELECT 1
                     FROM documenti.documenti_generati_file f
                    WHERE f.documento_generato_id = p_documento_generato_id
                      AND f.is_principale) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_EMAIL_DOCUMENTO_SENZA_FILE',
            'reason',     'SENZA_FILE',
            'reason_key', 'documenti.generati.invia_email_reason.senza_file',
            'dettaglio',  jsonb_build_object('documento_generato_id', p_documento_generato_id),
            'valori',     jsonb_build_array(v_titolo)));
    END IF;

    RETURN '[]'::jsonb;
END
$function$

COMMENT ON FUNCTION script.fn_check_invia_email_documento(p_documento_generato_id bigint)
IS 'Check a motivi del gesto «invia per email» su un documento stampato: ''[]'' se chi guarda lo puo'' spedire, altrimenti il primo motivo (codice, reason, reason_key, dettaglio, valori). AZIENDA_NON_SCELTA (E_EMAIL_AZIENDA_NON_SCELTA): chi guarda non lavora dentro l''azienda del documento, secondo script.fn_scope_email_azienda_scelta; e'' il super admin senza un''azienda scelta, che vede il documento ma non la sua posta. SENZA_FILE (E_EMAIL_DOCUMENTO_SENZA_FILE): la stampa non ha il file principale. Il permesso invia_email non e'' un motivo: nasconde il gesto. Il documento che non esiste o che chi chiama non vede: ''[]'', decide il chiamante. La sollevano config.fn_email_bozza_da_documento e la legge documenti.vw_documenti_generati_azioni: e'' la capability dell''azione INVIA_EMAIL_DOCUMENTO in config.azioni_riga. STABLE, INVOKER. Documento NULL: E_SCRIPT_CHIAMATA_NON_VALIDA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
