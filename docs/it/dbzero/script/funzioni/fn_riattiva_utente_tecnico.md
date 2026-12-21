{% include-markdown "it/dbzero/script/manual/fn_riattiva_utente_tecnico.md" %}
# ⚙️ Funzione `fn_riattiva_utente_tecnico`

```sql
CREATE FUNCTION fn_riattiva_utente_tecnico(p_processo_codice text, p_emittente_codice character varying)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_riattiva_utente_tecnico(p_processo_codice text, p_emittente_codice character varying)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_username     text;
    v_auth_user_id integer;   -- ⚠️ niente %TYPE su django.*
    v_processo     dbops.processi%ROWTYPE;
    v_emittente    anagrafiche.emittenti_fiscali%ROWTYPE;
    v_emit_perim   anagrafiche.emittenti_fiscali.id%TYPE;
    v_utente       anagrafiche.identita_digitali.revocata_da_user_id%TYPE;
    v_veste_id     anagrafiche.identita_digitali.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Riaccendere un utente tecnico che ESISTE ed e' spento.
    --   ⛔ Non crea niente: se manca un pezzo, la coppia non e'
    --   «da riattivare», e' rotta — e va guardata da una persona.
    --
    -- ⭐ Perche' esiste: lo username degli utenti tecnici e'
    --   deterministico (processo@emittente) e il suo UNIQUE non
    --   ha condizioni. Disattivare il legame — la via che il
    --   brief documenta per sostituire l'utente di un processo —
    --   non libera lo username, quindi la fabbrica non puo'
    --   rifarlo. Senza questo verbo quella strada e' chiusa.
    -- =========================================================

    -- Guard 0: e' il gesto dell'amministratore (toglie anche la
    -- revoca): solo SUPER_ADMIN, dalla sessione.
    v_utente := script.fn_utente_di_sessione('script.fn_riattiva_utente_tecnico');
    PERFORM script.fn_guard_super_admin(v_utente);

    -- Guard 1: il processo deve esistere. «Non c'e'» e «non e'
    -- eleggibile» sono due cose diverse.
    SELECT * INTO v_processo
      FROM dbops.processi
     WHERE codice = p_processo_codice;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_riattiva_utente_tecnico',
            'E_PROCESSO_NON_TROVATO',
            jsonb_build_object('processo_codice', p_processo_codice),
            NULL::uuid, p_processo_codice);
    END IF;

    -- La stessa regola della creazione: riaccendere l'utente di un
    -- processo ritirato, o passato a un canale con una persona,
    -- ridarebbe un'identita' a chi non la deve avere.
    IF NOT script.fn_processo_ammette_utente_tecnico(
               v_processo.classe, v_processo.canale, v_processo.obsoleto_dal) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_riattiva_utente_tecnico',
            'E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO',
            jsonb_build_object('processo_codice', p_processo_codice),
            NULL::uuid, p_processo_codice);
    END IF;

    SELECT * INTO v_emittente
      FROM anagrafiche.emittenti_fiscali
     WHERE codice = script.fn_codice_normalizzato(p_emittente_codice);

    IF NOT FOUND OR NOT v_emittente.attivo THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_riattiva_utente_tecnico',
            'E_UTENTE_TECNICO_EMITTENTE_NON_VALIDO',
            jsonb_build_object('emittente_codice', p_emittente_codice),
            NULL::uuid, p_emittente_codice);
    END IF;

    -- Guard 2: c'e' qualcosa da riattivare?
    -- Col codice SALVATO dell'emittente, come lo compone la fabbrica.
    v_username := p_processo_codice || '@' || v_emittente.codice;

    SELECT au.id INTO v_auth_user_id
      FROM django.auth_user au
     WHERE au.username = v_username;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_riattiva_utente_tecnico',
            'E_UTENTE_TECNICO_NON_TROVATO',
            jsonb_build_object('processo_codice',  p_processo_codice,
                               'emittente_codice', p_emittente_codice,
                               'username',         v_username),
            NULL::uuid, p_processo_codice, p_emittente_codice);
    END IF;

    -- ⛔ Guard 3: IL PERIMETRO NON SI SPOSTA.
    --   config.user_emittenti_fiscali e' 1-a-1 e l'emittente e'
    --   immutabile. Se quell'utente aveva un'altra azienda,
    --   riaccenderlo lo farebbe lavorare per l'azienda sbagliata:
    --   un guasto silenzioso. Meglio fermarsi e farlo guardare.
    SELECT uef.emittente_fiscale_id INTO v_emit_perim
      FROM config.user_emittenti_fiscali uef
     WHERE uef.auth_user_id = v_auth_user_id;

    IF v_emit_perim IS DISTINCT FROM v_emittente.id THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_riattiva_utente_tecnico',
            'E_UTENTE_TECNICO_NON_TROVATO',
            jsonb_build_object(
                'detail', 'utente presente ma con perimetro diverso o assente',
                'username',              v_username,
                'emittente_atteso',      v_emittente.id,
                'emittente_del_perimetro', v_emit_perim),
            NULL::uuid, p_processo_codice, p_emittente_codice);
    END IF;

    -- ⛔ Guard 4: i pezzi ci sono tutti. Senza la veste tecnica o senza
    --   il legame col processo le UPDATE qui sotto non troverebbero
    --   righe, e il verbo risponderebbe «fatto» su un utente che resta
    --   inerte.
    IF NOT EXISTS (SELECT 1
                     FROM anagrafiche.identita_digitali idg
                    WHERE idg.auth_user_id = v_auth_user_id
                      AND idg.tecnica)
       OR NOT EXISTS (SELECT 1
                        FROM dbops.processi_identita pi
                       WHERE pi.auth_user_id = v_auth_user_id
                         AND pi.processo_id  = v_processo.id) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_riattiva_utente_tecnico',
            'E_UTENTE_TECNICO_NON_TROVATO',
            jsonb_build_object(
                'detail', 'utente presente ma senza veste tecnica o senza legame col processo',
                'username',        v_username,
                'processo_codice', p_processo_codice),
            NULL::uuid, p_processo_codice, p_emittente_codice);
    END IF;

    -- La revoca si toglie col suo verbo, prima di riaccendere:
    -- con il segno il guard della tabella rifiuta l'accensione.
    FOR v_veste_id IN
        SELECT idg.id
          FROM anagrafiche.identita_digitali idg
         WHERE idg.auth_user_id = v_auth_user_id
           AND idg.tecnica
           AND idg.revocata_at IS NOT NULL
         ORDER BY idg.id
    LOOP
        PERFORM anagrafiche.fn_togli_revoca_veste(v_veste_id);
    END LOOP;

    -- ⭐ I TRE LIVELLI, e si riaccendono INSIEME: spegnerne uno
    --   solo basta a fermare l'utente, quindi riaccenderne uno
    --   solo lo lascerebbe inerte in un modo che non si vede.
    UPDATE django.auth_user
       SET is_active = true
     WHERE id = v_auth_user_id
       AND is_active IS DISTINCT FROM true;

    UPDATE anagrafiche.identita_digitali
       SET attivo = true
     WHERE auth_user_id = v_auth_user_id
       AND tecnica
       AND attivo IS DISTINCT FROM true;

    UPDATE dbops.processi_identita
       SET attivo = true
     WHERE auth_user_id = v_auth_user_id
       AND processo_id = v_processo.id
       AND attivo IS DISTINCT FROM true;

    RETURN v_auth_user_id;
END
$function$

COMMENT ON FUNCTION script.fn_riattiva_utente_tecnico(p_processo_codice text, p_emittente_codice character varying)
IS 'Riaccende un utente tecnico che ESISTE ed e'' spento, per la coppia (processo, emittente): il legame in dbops.processi_identita, l''identita'' in anagrafiche.identita_digitali e l''utente in django.auth_user. Ritorna l''auth_user_id. E'' un gesto dell''amministratore: chiede SUPER_ADMIN all''utente della sessione (script.fn_guard_super_admin, E_PERMESSO_NEGATO) e toglie il segno della revoca dalle vesti tecniche con anagrafiche.fn_togli_revoca_veste prima di riaccenderle. Per questo la sessione del migratore, che non ha un utente, non riattiva: e'' una scelta. Il processo deve essere eleggibile come alla creazione (script.fn_processo_ammette_utente_tecnico, E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO). Esiste perche'' lo username degli utenti tecnici e'' deterministico (processo@emittente) e il suo UNIQUE non ha condizioni: disattivare il legame non libera lo username, quindi la fabbrica non puo'' rifare l''utente. Non ricostruisce niente: non crea soggetti, non tocca il perimetro, non assegna profili; se manca un pezzo (l''utente, la veste tecnica, il legame col processo, il perimetro sull''emittente) la coppia e'' rotta e si ferma con E_UTENTE_TECNICO_NON_TROVATO, prima di scrivere. L''emittente si cerca con script.fn_codice_normalizzato, e lo username si compone col codice salvato dell''emittente, come in script.fn_crea_utente_tecnico, la sua compagna: quella crea cio'' che non c''e'', questa riaccende cio'' che c''e''. SECURITY DEFINER, search_path fissato: l''applicazione non scrive identita_digitali direttamente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
