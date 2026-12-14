{% include-markdown "it/dbzero/anagrafiche/manual/fn_emetti_invito_veste.md" %}
# ⚙️ Funzione `fn_emetti_invito_veste`

```sql
CREATE FUNCTION fn_emetti_invito_veste(p_identita_id bigint, p_token_hash character varying, p_tipo character varying, p_scadenza timestamp with time zone, p_meta jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_emetti_invito_veste(p_identita_id bigint, p_token_hash character varying, p_tipo character varying, p_scadenza timestamp with time zone, p_meta jsonb DEFAULT '{}'::jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi   text := 'anagrafiche.fn_emetti_invito_veste';  -- un nome: nessuna colonna
    v_veste anagrafiche.identita_digitali%ROWTYPE;
    v_check jsonb;  -- la risposta della regola dell'operatore: nessuna colonna
    v_id    config.token_monouso.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Scrivere il token p_token_hash, di tipo p_tipo e valido
    --   fino a p_scadenza, per l'invito della veste
    --   p_identita_id. Rende l'id del token.
    --
    -- Regole:
    --   - argomenti mancanti, scadenza passata, tipo che non e'
    --     un invito (config.tipi_token_monouso.invito):
    --     E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - veste assente: E_VESTE_NON_TROVATA;
    --   - permesso, azienda e porta:
    --     anagrafiche.fn_togli_revoca_veste;
    --   - veste che non si invita: E_INVITO_OPERATORE,
    --     E_INVITO_PORTALE;
    --   - prima il lucchetto sulla veste, poi i token.
    -- =========================================================
    IF p_identita_id IS NULL OR p_identita_id <= 0
       OR NULLIF(btrim(p_token_hash), '') IS NULL
       OR NULLIF(btrim(p_tipo), '') IS NULL
       OR NOT EXISTS (SELECT 1
                        FROM config.tipi_token_monouso tt
                       WHERE tt.codice_interno = p_tipo
                         AND tt.invito)
       OR p_scadenza IS NULL OR p_scadenza <= now() THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('identita_id',    p_identita_id,
                               'token_presente', NULLIF(btrim(p_token_hash), '') IS NOT NULL,
                               'tipo',           p_tipo,
                               'scadenza',       p_scadenza),
            NULL::uuid,
            v_chi, 'veste, hash del token, tipo di un invito e scadenza futura obbligatori');
    END IF;

    SELECT *
      INTO v_veste
      FROM anagrafiche.identita_digitali idg
     WHERE idg.id = p_identita_id
       FOR UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_VESTE_NON_TROVATA',
            jsonb_build_object('identita_id', p_identita_id),
            NULL::uuid,
            p_identita_id::text);
    END IF;

    -- Il permesso, la porta e il segno della revoca.
    PERFORM anagrafiche.fn_togli_revoca_veste(p_identita_id);

    IF v_veste.ruolo_applicativo = 'OPERATORE' THEN
        v_check := script.fn_check_operatore_invitabile(v_veste.auth_user_id);
        IF NOT (v_check ->> 'invitabile')::boolean THEN
            PERFORM script.fn_log_and_raise_error(
                'anagrafiche', v_chi, 'E_INVITO_OPERATORE',
                jsonb_build_object('identita_id', p_identita_id,
                                   'reason',      v_check ->> 'reason',
                                   'reason_key',  v_check ->> 'reason_key'),
                NULL::uuid,
                VARIADIC ARRAY[]::text[]);
        END IF;
    ELSIF v_veste.attivo THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_INVITO_PORTALE',
            jsonb_build_object('identita_id', p_identita_id,
                               'reason',      'VESTE_GIA_ATTIVA'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    PERFORM config.fn_spegni_token_pendenti(v_veste.auth_user_id, p_identita_id);

    INSERT INTO config.token_monouso (token_hash, tipo, auth_user_id, identita_id, scadenza, meta)
    VALUES (btrim(p_token_hash), p_tipo, v_veste.auth_user_id, p_identita_id, p_scadenza,
            COALESCE(p_meta, '{}'::jsonb))
    RETURNING id INTO v_id;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_emetti_invito_veste(p_identita_id bigint, p_token_hash character varying, p_tipo character varying, p_scadenza timestamp with time zone, p_meta jsonb)
IS 'Verbo: l''amministratore emette il link dell''invito della veste p_identita_id. Toglie il segno della revoca (anagrafiche.fn_togli_revoca_veste, che chiede il permesso sul tipo e sull''azienda e la porta principale da cui parte il link), spegne gli inviti pendenti di quella veste e scrive il nuovo token, col tipo che sceglie la porta. La veste resta spenta: la accende il link (anagrafiche.fn_accetta_invito_veste). Una veste gia'' accesa non si invita. Per l''operatore decide script.fn_check_operatore_invitabile, la regola che spegne anche il pulsante: E_INVITO_OPERATORE, col motivo nel contesto (reason, reason_key). Per le altre vesti: E_INVITO_PORTALE. L''invito di una veste non spegne quello di un''altra della stessa credenziale. Veste assente: E_VESTE_NON_TROVATA; argomenti mancanti, scadenza passata, o un tipo che config.tipi_token_monouso non dice invito (il reset e la domanda hanno i loro verbi): E_SCRIPT_CHIAMATA_NON_VALIDA. Rende l''id del token. SECURITY DEFINER, search_path fissato; riceve l''hash, mai il token in chiaro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
