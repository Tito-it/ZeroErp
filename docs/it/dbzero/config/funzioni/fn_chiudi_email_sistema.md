# ⚙️ Funzione `fn_chiudi_email_sistema`

```sql
CREATE FUNCTION fn_chiudi_email_sistema(p_email_log_id bigint, p_stato character varying, p_errore text, p_inviato_at timestamp with time zone, p_email_account_id integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_chiudi_email_sistema(p_email_log_id bigint, p_stato character varying, p_errore text DEFAULT NULL::text, p_inviato_at timestamp with time zone DEFAULT NULL::timestamp with time zone, p_email_account_id integer DEFAULT NULL::integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ambito config.email_log.ambito%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Scrivere l'ESITO dell'invio di una email di SISTEMA, dal
    --   percorso che non ha un utente in sessione.
    --
    -- ⛔ Tocca SOLO righe di ambito SISTEMA e SOLO i campi
    --   dell'esito. Non e' una porta di servizio per aggiornare
    --   una email qualunque: le mail delle aziende hanno la loro
    --   porta, config.fn_email_chiudi_esito.
    --
    -- ⭐ LE TRE GUARDIE HANNO TRE CODICI: ognuna manda a guardare
    --   un posto diverso.
    --     la riga non esiste               -> l'ID passato;
    --     la riga non e' di sistema        -> la PORTA scelta;
    --     p_stato fuori dai valori ammessi -> il PARAMETRO (lo dice
    --                                         la scrittura comune).
    -- =========================================================

    -- ⚠️ Si legge PRIMA di scrivere, per distinguere i due modi in
    --   cui la riga puo' non essere quella giusta. Un UPDATE che
    --   non trova niente e' muto.
    SELECT l.ambito INTO v_ambito
      FROM config.email_log l
     WHERE l.id = p_email_log_id;

    IF NOT FOUND THEN
        -- ⭐ TECNICO, non DATO_ERRATO ne' NON_TROVATO: questo id non
        --   arriva da una persona, e' quello che il chiamante ha
        --   scritto un istante prima.
        PERFORM script.fn_log_and_raise_error(
            'config', 'fn_chiudi_email_sistema', 'E_EMAIL_LOG_INESISTENTE',
            jsonb_build_object('email_log_id', p_email_log_id),
            NULL::uuid,
            p_email_log_id::text);
    END IF;

    -- ⛔ IL CASO PERICOLOSO: qualcuno usa la porta di sistema per
    --   una email che appartiene a un'azienda.
    IF v_ambito <> 'SISTEMA' THEN
        PERFORM script.fn_log_and_raise_error(
            'config', 'fn_chiudi_email_sistema', 'E_EMAIL_LOG_NON_DI_SISTEMA',
            jsonb_build_object('email_log_id', p_email_log_id,
                               'ambito', v_ambito),
            NULL::uuid,
            p_email_log_id::text, v_ambito::text);
    END IF;

    PERFORM config.fn_email_log_scrivi_esito(
        'fn_chiudi_email_sistema',
        p_email_log_id, p_stato, p_errore, p_inviato_at, p_email_account_id);

    RETURN true;
END
$function$

COMMENT ON FUNCTION config.fn_chiudi_email_sistema(p_email_log_id bigint, p_stato character varying, p_errore text, p_inviato_at timestamp with time zone, p_email_account_id integer)
IS 'Scrive l''esito dell''invio di una email di ambito SISTEMA, dal percorso che non ha un utente in sessione: stato (SENT, FAILED, RETRY, SIMULATA), errore, inviato_at, tentativi + 1 e, se passato, l''account da cui l''invio e'' partito. E'' la meta'' che chiude config.fn_accoda_email_sistema: una mail di sistema parte subito, e dopo l''INSERT il backend ne scrive l''esito da qui, perche'' la policy rls_email_log_ambito rifiuta l''UPDATE diretto. Non e'' una porta di servizio: tocca solo righe di ambito SISTEMA e solo i campi dell''esito; le mail delle aziende si chiudono da config.fn_email_chiudi_esito. Tre rifiuti, tre codici: la riga non esiste (E_EMAIL_LOG_INESISTENTE), la riga non e'' di sistema (E_EMAIL_LOG_NON_DI_SISTEMA), lo stato non e'' un esito (E_VALIDAZIONE, dalla scrittura comune config.fn_email_log_scrivi_esito, che tiene anche la lista degli stati ammessi). p_email_account_id e'' l''account da cui la mail e'' partita in questo tentativo; NULL lascia la colonna com''e'', come p_inviato_at. SECURITY DEFINER: la policy del registro non lascia scrivere le righe di sistema a chi non e'' super admin.';
```

</div>

---
{% include-markdown "signature-core.md" %}
