{% include-markdown "it/dbzero/config/manual/fn_email_bozza_modifica.md" %}
# ⚙️ Funzione `fn_email_bozza_modifica`

```sql
CREATE FUNCTION fn_email_bozza_modifica(p_email_outbox_id bigint, p_dati jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_modifica(p_email_outbox_id bigint, p_dati jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «correggi la bozza»: il delta p_dati su destinatari, oggetto,
--   corpo e ambito. Ritorna l'id.
DECLARE
    v_chi     text := 'config.fn_email_bozza_modifica';  -- un nome: nessuna colonna
    v_utente  config.user_emittenti_fiscali.auth_user_id%TYPE;
    -- NUDO di proposito: nomi di colonna, nessuna colonna di cui sia il riflesso.
    v_ammesse text[] := ARRAY['destinatario', 'destinatari_cc', 'oggetto', 'corpo_html',
                              'corpo_testo', 'ambito'];
    v_bozza   config.email_outbox%ROWTYPE;
    -- NUDO di proposito: il delta da scrivere.
    v_dati    jsonb := p_dati;
    v_ambito  config.email_outbox.ambito%TYPE;
    v_uo      config.email_outbox.unita_organizzativa_id%TYPE;
    v_account config.email_outbox.email_account_id%TYPE;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_azione(v_utente, 'invia_email');

    -- 1) I campi.
    PERFORM script.fn_guard_campi_ammessi(
        p_dati, v_ammesse, 'database', v_chi,
        jsonb_build_object('email_outbox_id', p_email_outbox_id));

    -- 2) La bozza, bloccata.
    v_bozza := config.fn_email_bozza_prendi(p_email_outbox_id, v_chi);

    -- 3) Un destinatario vuoto e' un destinatario che non c'e' ancora.
    IF jsonb_exists(v_dati, 'destinatario')
       AND NULLIF(btrim(v_dati ->> 'destinatario'), '') IS NULL THEN
        v_dati := v_dati || jsonb_build_object('destinatario', NULL);
    END IF;

    -- 4) L'ambito: chi vede la bozza. Lo stesso di prima non e' un cambio, per
    --    nessuno; uno diverso lo sceglie solo chi l'ha scritta, perche' passarla
    --    a personale la toglie dagli occhi del reparto.
    IF jsonb_exists(v_dati, 'ambito') THEN
        IF v_dati ->> 'ambito' IS DISTINCT FROM v_bozza.ambito THEN
            -- Una mail di sistema non diventa la bozza di una persona.
            IF v_bozza.ambito = 'SISTEMA' THEN
                PERFORM script.fn_log_and_raise_error(
                    'database', v_chi, 'E_EMAIL_BOZZA_AMBITO_NON_AMMESSO',
                    jsonb_build_object('email_outbox_id', v_bozza.id,
                                       'ambito',          v_bozza.ambito),
                    NULL::uuid,
                    v_bozza.ambito);
            END IF;

            SELECT a.ambito, a.unita_organizzativa_id, a.email_account_id
              INTO v_ambito, v_uo, v_account
              FROM config.fn_email_ambito_bozza(
                       v_utente, v_dati ->> 'ambito', v_chi,
                       jsonb_build_object('email_outbox_id', v_bozza.id)) a;

            IF v_bozza.creato_da_user_id IS DISTINCT FROM v_utente THEN
                PERFORM script.fn_log_and_raise_error(
                    'database', v_chi, 'E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE',
                    jsonb_build_object('email_outbox_id', v_bozza.id,
                                       'ambito',          v_ambito),
                    NULL::uuid,
                    VARIADIC ARRAY[]::text[]);
            END IF;
        END IF;

        -- Chi non ha un reparto e lo chiede riceve OPERATORE: se la bozza lo e'
        -- gia', non si muove niente, account compreso.
        IF v_ambito IS NULL OR v_ambito = v_bozza.ambito THEN
            v_dati := v_dati - 'ambito';
        ELSE
            v_dati := v_dati || jsonb_build_object(
                'ambito',                 v_ambito,
                'unita_organizzativa_id', v_uo,
                'email_account_id',       v_account);
        END IF;
    END IF;

    -- 5) Il delta; se non e' rimasto niente, il building block non scrive.
    PERFORM script.fn_scrivi_riga_da_jsonb(
                'config.email_outbox'::regclass, v_dati,
                jsonb_build_object('id', v_bozza.id));

    RETURN v_bozza.id;
END
$function$

COMMENT ON FUNCTION config.fn_email_bozza_modifica(p_email_outbox_id bigint, p_dati jsonb)
IS 'Verbo: corregge una bozza di mail col delta p_dati, e ne ritorna l''id. Campi ammessi: destinatario, destinatari_cc, oggetto, corpo_html, corpo_testo, ambito; un campo fuori elenco e'' E_CAMPO_NON_AMMESSO; quelli assenti restano come sono. Un destinatario vuoto diventa NULL: la bozza puo'' non averlo ancora. L''ambito dice chi vede la bozza (REPARTO il reparto, OPERATORE l''autore; il super admin tutte e due) e lo cambia solo chi l''ha scritta, nemmeno il super admin al suo posto (E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE); reparto e account lo seguono, con la regola di config.fn_email_ambito_bozza, e chi non ha un reparto resta OPERATORE. Lo stesso ambito di prima non muove niente, per nessuno. SISTEMA non si sceglie e una bozza di sistema non cambia ambito (E_EMAIL_BOZZA_AMBITO_NON_AMMESSO). Solo in bozza: E_EMAIL_BOZZA_NOT_FOUND se non c''e'' o non si vede, E_EMAIL_NON_BOZZA se la mail e'' in invio, partita o annullata. Permesso: l''azione invia_email. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
