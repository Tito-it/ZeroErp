{% include-markdown "it/dbzero/anagrafiche/manual/fn_conferma_iscrizione.md" %}
# ⚙️ Funzione `fn_conferma_iscrizione`

```sql
CREATE FUNCTION fn_conferma_iscrizione(p_token_hash character varying, p_password_hash text, p_ip inet)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_conferma_iscrizione(p_token_hash character varying, p_password_hash text, p_ip inet)
 RETURNS TABLE(esito character varying, auth_user_id integer, identita_id bigint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi text := 'anagrafiche.fn_conferma_iscrizione';  -- un nome: nessuna colonna
    v_id  config.token_monouso.iscrizione_id%TYPE;
    -- l'esito della madre: una riga di una funzione, nessuna colonna
    v_app record;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il link della mail d'iscrizione: consumare il token
    --   p_token_hash e applicare la conferma della sua domanda.
    --   Rende lo stato della domanda (CONFERMATA, RICHIESTA,
    --   RIFIUTATA), la credenziale e la veste.
    --
    -- Regole:
    --   - utente in sessione: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - token che non vale, o non di una domanda: E_TOKEN, la
    --     stessa risposta; il consumo si annulla col rifiuto;
    --   - il resto lo dice la madre, coi suoi codici.
    -- =========================================================
    IF script.fn_utente_di_sessione(v_chi) IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('utente_in_sessione', true),
            NULL::uuid,
            v_chi, 'verbo anonimo chiamato con un utente in sessione');
    END IF;

    SELECT c.iscrizione_id
      INTO v_id
      FROM config.fn_consuma_token(p_token_hash, ARRAY['ISCRIZIONE'], p_ip) c;

    IF v_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_TOKEN',
            jsonb_build_object('tipi', ARRAY['ISCRIZIONE']),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT a.* INTO v_app
      FROM anagrafiche.fn_applica_conferma_iscrizione(v_id, p_password_hash) a;

    esito        := v_app.esito;
    auth_user_id := CASE WHEN v_app.esito = 'CONFERMATA' THEN v_app.auth_user_id END;
    identita_id  := v_app.identita_id;
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_conferma_iscrizione(p_token_hash character varying, p_password_hash text, p_ip inet)
IS 'Verbo anonimo del link della mail d''iscrizione: consuma il token della domanda (config.fn_consuma_token, tipo ISCRIZIONE) e applica la conferma (anagrafiche.fn_applica_conferma_iscrizione), nella stessa transazione. Rende lo stato della domanda (CONFERMATA, RICHIESTA: passa all''operatore, RIFIUTATA: la veste era revocata), la credenziale e la veste quando la domanda e'' confermata. La password, gia'' cifrata dal backend, serve solo a una credenziale nuova (E_ISCRIZIONE_PASSWORD_MANCANTE). Il token che non vale (scaduto, usato, inesistente, di un altro tipo) risponde E_TOKEN, la stessa risposta, e un rifiuto annulla anche il consumo. Con un utente in sessione E_SCRIPT_CHIAMATA_NON_VALIDA. SECURITY DEFINER, search_path fissato; riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
