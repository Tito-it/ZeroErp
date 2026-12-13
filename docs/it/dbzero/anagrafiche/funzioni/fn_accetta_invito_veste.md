{% include-markdown "it/dbzero/anagrafiche/manual/fn_accetta_invito_veste.md" %}
# ⚙️ Funzione `fn_accetta_invito_veste`

```sql
CREATE FUNCTION fn_accetta_invito_veste(p_token_hash character varying, p_tipi text[], p_vesti config.ruolo_applicativo[], p_ip inet)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_accetta_invito_veste(p_token_hash character varying, p_tipi text[], p_vesti config.ruolo_applicativo[], p_ip inet)
 RETURNS TABLE(auth_user_id integer, identita_id bigint, tipo character varying)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_veste config.token_monouso.identita_id%TYPE;
    -- il token consumato: una riga di una funzione, nessuna colonna
    v_token record;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il link dell'invito: consumare il token p_token_hash
    --   (di uno dei tipi p_tipi) e accendere la veste per cui e'
    --   stato emesso, se e' fra p_vesti (NULL = qualunque).
    --   Rende la credenziale, la veste e il tipo del token.
    --
    -- Regole:
    --   - token che non vale, senza veste, o veste fuori da
    --     p_vesti: E_TOKEN, la stessa risposta; il consumo si
    --     annulla col rifiuto;
    --   - veste revocata: E_VESTE_REVOCATA dal guard della
    --     tabella, e il consumo si annulla;
    --   - nessun guard di permesso: la richiesta e' anonima, il
    --     permesso e' il token;
    --   - prima il lucchetto sulla veste, poi il token: lo
    --     stesso ordine della revoca e di un invito nuovo.
    -- =========================================================
    SELECT l.identita_id
      INTO v_veste
      FROM config.fn_leggi_token(p_token_hash, p_tipi) l;

    PERFORM 1
       FROM anagrafiche.identita_digitali idg
      WHERE idg.id = v_veste
        FOR UPDATE;

    SELECT c.auth_user_id, c.identita_id, c.tipo
      INTO v_token
      FROM config.fn_consuma_token(p_token_hash, p_tipi, p_ip) c;

    IF NOT FOUND
       OR v_token.identita_id IS NULL
       OR NOT anagrafiche.fn_accendi_veste(v_token.identita_id, v_token.auth_user_id, p_vesti) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_accetta_invito_veste', 'E_TOKEN',
            jsonb_build_object('tipi', p_tipi, 'vesti', p_vesti),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    auth_user_id := v_token.auth_user_id;
    identita_id  := v_token.identita_id;
    tipo         := v_token.tipo;
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_accetta_invito_veste(p_token_hash character varying, p_tipi text[], p_vesti config.ruolo_applicativo[], p_ip inet)
IS 'Verbo del link dell''invito: consuma il token (config.fn_consuma_token, per hash e tipi della porta) e accende la veste per cui e'' stato emesso (anagrafiche.fn_accendi_veste, con le vesti della porta), nella stessa transazione. Credenziale e veste vengono dalle colonne del token, non dal chiamante. Rende credenziale, veste e tipo del token. Il token che non vale (scaduto, usato, inesistente, di un altro tipo), che non porta una veste, o la cui veste non e'' fra quelle della porta: E_TOKEN, la stessa risposta, e il consumo si annulla. Una veste revocata la ferma il guard della tabella (E_VESTE_REVOCATA). Prende il lucchetto sulla veste prima di consumare il token, come anagrafiche.fn_revoca_veste e anagrafiche.fn_emetti_invito_veste. SECURITY DEFINER, search_path fissato, senza guard di permesso: la richiesta e'' anonima e il permesso e'' il token. La password dell''invito resta del backend, nella stessa transazione. Riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
