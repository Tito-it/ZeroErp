# ⚙️ Funzione `fn_approva_iscrizione`

```sql
CREATE FUNCTION fn_approva_iscrizione(p_iscrizione_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_approva_iscrizione(p_iscrizione_id bigint)
 RETURNS TABLE(esito character varying, auth_user_id integer, identita_id bigint, serve_invito boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi     text := 'anagrafiche.fn_approva_iscrizione';  -- un nome: nessuna colonna
    v_utente  anagrafiche.iscrizioni.esito_da_user_id%TYPE;
    v_azienda anagrafiche.iscrizioni.emittente_soggetto_ruolo_id%TYPE;
    -- l'esito della madre: una riga di una funzione, nessuna colonna
    v_app     record;
BEGIN
    -- =========================================================
    -- Scopo:
    --   L'operatore approva la domanda p_iscrizione_id. Rende lo
    --   stato della domanda, la credenziale, la veste e se il
    --   backend deve mandare l'invito.
    --
    -- Regole:
    --   - livello TUTTO sul cliente (E_PERMESSO_NEGATO);
    --   - domanda che non c'e': E_ISCRIZIONE_NON_TROVATA;
    --   - domanda di un'azienda diversa da quella di chi agisce:
    --     E_ISCRIZIONE_ALTRA_AZIENDA;
    --   - domanda non in richiesta: E_ISCRIZIONE_NON_IN_RICHIESTA
    --     (dalla madre, sotto il lucchetto della riga);
    --   - una veste revocata tiene: la domanda chiude RIFIUTATA.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_livello(v_utente, 'anagrafiche', 'cliente', 'TUTTO');

    SELECT i.emittente_soggetto_ruolo_id
      INTO v_azienda
      FROM anagrafiche.iscrizioni i
     WHERE i.id = p_iscrizione_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_NON_TROVATA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id),
            NULL::uuid,
            COALESCE(p_iscrizione_id::text, ''));
    END IF;

    IF script.fn_get_ba_nuovo_emittente_sr_id(v_chi) IS DISTINCT FROM v_azienda THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_ALTRA_AZIENDA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id,
                               'emittente_soggetto_ruolo_id', v_azienda),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT a.* INTO v_app
      FROM anagrafiche.fn_applica_conferma_iscrizione(p_iscrizione_id) a;

    esito        := v_app.esito;
    auth_user_id := v_app.auth_user_id;
    identita_id  := v_app.identita_id;
    serve_invito := v_app.serve_invito;
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_approva_iscrizione(p_iscrizione_id bigint)
IS 'Verbo dell''operatore: approva una domanda d''iscrizione in RICHIESTA. Vuole il livello TUTTO sul cliente e che la domanda sia dell''azienda di chi agisce (script.fn_get_ba_nuovo_emittente_sr_id; altrimenti E_ISCRIZIONE_ALTRA_AZIENDA); una domanda che non c''e'' e'' E_ISCRIZIONE_NON_TROVATA, una non in richiesta E_ISCRIZIONE_NON_IN_RICHIESTA. Crea o aggancia come la conferma, con la stessa madre (anagrafiche.fn_applica_conferma_iscrizione): il soggetto da verificare se non c''e'', il cliente sotto l''azienda, la credenziale, la veste CLIENTE. Con una credenziale nuova la veste nasce spenta e serve_invito chiede al backend l''invito che esiste. Non verifica il soggetto. Una veste revocata tiene: la domanda chiude RIFIUTATA. SECURITY DEFINER, search_path fissato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
