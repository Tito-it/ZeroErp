{% include-markdown "it/dbzero/anagrafiche/manual/fn_iscrizione_del_token.md" %}
# ⚙️ Funzione `fn_iscrizione_del_token`

```sql
CREATE FUNCTION fn_iscrizione_del_token(p_token_hash character varying)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_iscrizione_del_token(p_token_hash character varying)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi text := 'anagrafiche.fn_iscrizione_del_token';  -- un nome: nessuna colonna
    v_id  anagrafiche.iscrizioni.id%TYPE;
    -- la decisione della conferma: una riga di una funzione, nessuna colonna
    v_esito record;  -- la riga di una funzione: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dire alla pagina di conferma se chiedere la password,
    --   senza consumare il token p_token_hash.
    --
    -- Regole:
    --   - utente in sessione: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - token che non vale, o domanda non in attesa: E_TOKEN,
    --     la stessa risposta;
    --   - la password serve quando la conferma creera' la
    --     credenziale: esito NUOVO o AGGANCIA, nessuna
    --     credenziale per l'email.
    -- =========================================================
    IF script.fn_utente_di_sessione(v_chi) IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('utente_in_sessione', true),
            NULL::uuid,
            v_chi, 'verbo anonimo chiamato con un utente in sessione');
    END IF;

    SELECT i.id
      INTO v_id
      FROM config.fn_leggi_token(p_token_hash, ARRAY['ISCRIZIONE']) t
      JOIN anagrafiche.iscrizioni i ON i.id = t.iscrizione_id
     WHERE i.stato = 'IN_ATTESA';

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_TOKEN',
            jsonb_build_object('tipi', ARRAY['ISCRIZIONE']),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT e.* INTO v_esito
      FROM anagrafiche.fn_esito_conferma_iscrizione(v_id) e;

    RETURN v_esito.esito IN ('NUOVO', 'AGGANCIA') AND v_esito.auth_user_id IS NULL;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_iscrizione_del_token(p_token_hash character varying)
IS 'Lettura anonima del token di una domanda d''iscrizione, senza consumarlo: risponde se la pagina di conferma deve chiedere la password, cioe'' se la conferma creera'' la credenziale (esito NUOVO o AGGANCIA di anagrafiche.fn_esito_conferma_iscrizione, l''email senza credenziale). Una domanda che passera'' all''operatore non la chiede. Il token che non vale (scaduto, usato, inesistente, di un altro tipo, di una domanda non piu'' in attesa) risponde E_TOKEN, come gli altri rifiuti; con un utente in sessione E_SCRIPT_CHIAMATA_NON_VALIDA. Un suggerimento alla pagina: la conferma rilegge la decisione sotto il suo lucchetto. SECURITY DEFINER, search_path fissato; riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
