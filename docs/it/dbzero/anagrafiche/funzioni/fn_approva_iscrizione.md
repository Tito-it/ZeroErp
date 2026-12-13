{% include-markdown "it/dbzero/anagrafiche/manual/fn_approva_iscrizione.md" %}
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
    --   - livello TUTTO sul cliente, sull'indirizzo e sul
    --     contatto, che nascono con lui, anche quando il
    --     soggetto c'e' gia' (E_PERMESSO_NEGATO);
    --   - domanda che non c'e': E_ISCRIZIONE_NON_TROVATA;
    --   - chi puo' decidere la domanda lo dice
    --     anagrafiche.fn_check_decisione_iscrizione (l'azienda,
    --     E_ISCRIZIONE_ALTRA_AZIENDA; lo stato, in anticipo,
    --     E_ISCRIZIONE_NON_IN_RICHIESTA): se ne solleva il primo
    --     motivo;
    --   - domanda non in richiesta: E_ISCRIZIONE_NON_IN_RICHIESTA
    --     (dalla madre, sotto il lucchetto della riga: e' il
    --     cancello);
    --   - una veste revocata tiene: la domanda chiude RIFIUTATA.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_livello(v_utente, 'anagrafiche', 'cliente', 'TUTTO');
    -- I figli che nascono col cliente: il loro livello, sempre.
    PERFORM script.fn_guard_livello(v_utente, 'anagrafiche', 'indirizzo', 'TUTTO');
    PERFORM script.fn_guard_livello(v_utente, 'anagrafiche', 'contatto', 'TUTTO');

    PERFORM 1
       FROM anagrafiche.iscrizioni i
      WHERE i.id = p_iscrizione_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_NON_TROVATA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id),
            NULL::uuid,
            COALESCE(p_iscrizione_id::text, ''));
    END IF;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche', v_chi,
        anagrafiche.fn_check_decisione_iscrizione(p_iscrizione_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('iscrizione_id', p_iscrizione_id));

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
IS 'Verbo dell''operatore: approva una domanda d''iscrizione in RICHIESTA. Vuole il livello TUTTO sul cliente e, perche'' nascono con lui, sull''indirizzo e sul contatto, anche quando il soggetto c''e'' gia'' (E_PERMESSO_NEGATO); una domanda che non c''e'' e'' E_ISCRIZIONE_NON_TROVATA. Chi puo'' decidere la domanda lo dice anagrafiche.fn_check_decisione_iscrizione, di cui solleva il primo motivo: la domanda dev''essere dell''azienda di chi agisce (E_ISCRIZIONE_ALTRA_AZIENDA) e in richiesta (E_ISCRIZIONE_NON_IN_RICHIESTA, che la madre giudica di nuovo sotto il lucchetto della riga). Crea o aggancia come la conferma, con la stessa madre (anagrafiche.fn_applica_conferma_iscrizione): il soggetto da verificare se non c''e'', il cliente sotto l''azienda, la credenziale, la veste CLIENTE. Con una credenziale nuova la veste nasce spenta e serve_invito chiede al backend l''invito che esiste. Non verifica il soggetto. Una veste revocata tiene: la domanda chiude RIFIUTATA. SECURITY DEFINER, search_path fissato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
