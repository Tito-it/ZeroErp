{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_gestione_veste.md" %}
# ⚙️ Funzione `fn_guard_gestione_veste`

```sql
CREATE FUNCTION fn_guard_gestione_veste(p_auth_user_id integer, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_gestione_veste(p_auth_user_id integer, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_codice anagrafiche.emittenti_fiscali.codice%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: chi agisce (p_auth_user_id, letto dalla sessione
    --   dal chiamante) puo' gestire la veste di tipo
    --   p_ruolo_applicativo sull'azienda
    --   p_emittente_soggetto_ruolo_id? No -> E_PERMESSO_NEGATO
    --   (il livello) o E_SCOPE_EMITTENTE (l'azienda).
    -- =========================================================
    IF p_ruolo_applicativo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_guard_gestione_veste', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('auth_user_id', p_auth_user_id),
            NULL::uuid,
            'anagrafiche.fn_guard_gestione_veste',
            'tipo di veste mancante');
    END IF;

    CASE p_ruolo_applicativo
        WHEN 'CLIENTE' THEN
            -- La veste del cliente e' per azienda: senza l'azienda non
            --   c'e' una veste da giudicare.
            IF p_emittente_soggetto_ruolo_id IS NULL THEN
                PERFORM script.fn_log_and_raise_error(
                    'anagrafiche', 'anagrafiche.fn_guard_gestione_veste', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
                    jsonb_build_object('auth_user_id', p_auth_user_id,
                                       'ruolo_applicativo', p_ruolo_applicativo),
                    NULL::uuid,
                    'anagrafiche.fn_guard_gestione_veste',
                    'azienda mancante per la veste CLIENTE');
            END IF;
            PERFORM script.fn_guard_livello(p_auth_user_id, 'anagrafiche', 'cliente', 'TUTTO');
            -- Il perimetro canonico dell'operatore; NULL vale no.
            IF NOT coalesce(script.fn_scope_ef_whitelist_via_sr(
                                p_auth_user_id, p_emittente_soggetto_ruolo_id), false) THEN
                SELECT ef.codice INTO v_codice
                  FROM anagrafiche.emittenti_fiscali ef
                 WHERE ef.soggetto_ruolo_id = p_emittente_soggetto_ruolo_id;
                PERFORM script.fn_log_and_raise_error(
                    'anagrafiche', 'anagrafiche.fn_guard_gestione_veste', 'E_SCOPE_EMITTENTE',
                    jsonb_build_object('campo',                       'emittente_soggetto_ruolo_id',
                                       'auth_user_id',                p_auth_user_id,
                                       'emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id),
                    NULL::uuid,
                    coalesce(v_codice::text, p_emittente_soggetto_ruolo_id::text));
            END IF;
        WHEN 'FORNITORE_PORTALE' THEN
            PERFORM script.fn_guard_livello(p_auth_user_id, 'anagrafiche', 'fornitore', 'TUTTO');
        ELSE
            -- OPERATORE, e ogni veste senza una porta di gestione
            PERFORM script.fn_guard_super_admin(p_auth_user_id);
    END CASE;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_gestione_veste(p_auth_user_id integer, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint)
IS 'Guard: chi agisce (p_auth_user_id, dalla sessione del chiamante) puo'' gestire la veste di tipo p_ruolo_applicativo sull''azienda p_emittente_soggetto_ruolo_id (crearla con l''invito, revocarla, toglierne la revoca, segnarne l''invito)? CLIENTE: livello TUTTO su anagrafiche.cliente (script.fn_guard_livello) e l''azienda della veste nel perimetro di chi agisce (script.fn_scope_ef_whitelist_via_sr, il controllo canonico dello scope emittente: E_SCOPE_EMITTENTE); azienda NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. FORNITORE_PORTALE: livello TUTTO su anagrafiche.fornitore, senza azienda. OPERATORE e ogni altro tipo: SUPER_ADMIN (script.fn_guard_super_admin). Livello mancante o utente NULL: E_PERMESSO_NEGATO. Tipo NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. Prende la terna e non l''id: l''invito la chiama prima che la veste nasca. INVOKER: la chiamano i verbi DEFINER della veste.';
```

</div>

---
{% include-markdown "signature-core.md" %}
