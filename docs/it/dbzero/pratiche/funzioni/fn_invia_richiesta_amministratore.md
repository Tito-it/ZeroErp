{% include-markdown "it/dbzero/pratiche/manual/fn_invia_richiesta_amministratore.md" %}
# ⚙️ Funzione `fn_invia_richiesta_amministratore`

```sql
CREATE FUNCTION fn_invia_richiesta_amministratore(p_target_tipo text, p_target_chiave text, p_codice_rifiuto text, p_campo text, p_modifica_voluta jsonb, p_nota text, p_data_scadenza date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_invia_richiesta_amministratore(p_target_tipo text, p_target_chiave text, p_codice_rifiuto text, p_campo text DEFAULT NULL::text, p_modifica_voluta jsonb DEFAULT NULL::jsonb, p_nota text DEFAULT NULL::text, p_data_scadenza date DEFAULT NULL::date)
 RETURNS TABLE(pratica_id bigint, gia_aperta boolean)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    v_chi CONSTANT text := 'pratiche.fn_invia_richiesta_amministratore';
    v_utente       pratiche.pratiche.richiedente_auth_user_id%TYPE;
    v_emittente_id pratiche.pratiche.emittente_fiscale_id%TYPE;
    v_oggi         pratiche.pratiche.data_scadenza%TYPE := script.fn_data_operativa();
    v_campo        pratiche.richieste_amministratore.campo%TYPE := nullif(btrim(p_campo), '');
    v_tipo_id      pratiche.tipi_prestazione.id%TYPE;
    v_pratica_id   pratiche.pratiche.id%TYPE;
    v_step_id      pratiche.template_flussi.id%TYPE;
    v_stato_id     config.stati_flussi_pratiche.id%TYPE;
    -- Il parametro sbagliato, per il log e per la frase: nessuna colonna.
    v_parametro    text;
    v_frase        text;
BEGIN
    -- 1. Chi chiede: una sessione di operatore, con un'azienda di lavoro.
    v_utente := script.fn_utente_di_sessione(v_chi);
    IF v_utente IS NULL
       OR script.fn_sessione_di_altra_veste('OPERATORE'::config.ruolo_applicativo, v_chi) THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PERMESSO_NEGATO',
            jsonb_build_object('richiesto', 'OPERATORE', 'auth_user_id', v_utente),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;
    PERFORM script.fn_guard_azienda_di_lavoro(v_chi, 'pratiche.pratiche');
    v_emittente_id := script.fn_resolve_emittente_for_user(v_utente);

    -- 2. Che cosa chiede.
    IF NOT EXISTS (SELECT 1 FROM config.tipi_entita te
                    WHERE te.codice = p_target_tipo
                      AND NOT script.fn_e_obsoleto(te.obsoleto_dal)) THEN
        v_parametro := 'target_tipo';     v_frase := 'il tipo dell''oggetto della richiesta';
    ELSIF nullif(btrim(p_target_chiave), '') IS NULL THEN
        v_parametro := 'target_chiave';   v_frase := 'l''oggetto della richiesta';
    ELSIF (p_codice_rifiuto ~ '^E_[A-Z0-9_]+$') IS NOT TRUE THEN
        v_parametro := 'codice_rifiuto';  v_frase := 'il rifiuto che ha fermato la modifica';
    ELSIF p_modifica_voluta IS NOT NULL AND jsonb_typeof(p_modifica_voluta) <> 'object' THEN
        v_parametro := 'modifica_voluta'; v_frase := 'la modifica voluta';
    ELSIF p_data_scadenza < v_oggi THEN
        v_parametro := 'data_scadenza';   v_frase := 'la scadenza è già passata';
    END IF;
    IF v_parametro IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('campo', v_parametro, 'target_tipo', p_target_tipo,
                               'target_chiave', p_target_chiave,
                               'codice_rifiuto', p_codice_rifiuto,
                               'data_scadenza', p_data_scadenza),
            NULL::uuid,
            v_frase);
    END IF;

    -- 3. La stessa richiesta, se e' ancora aperta. La chiave del lucchetto e'
    --    tutto cio' che la ricerca confronta.
    PERFORM pg_advisory_xact_lock(
        hashtext(v_chi),
        hashtext(jsonb_build_array(v_utente, v_emittente_id, p_target_tipo, btrim(p_target_chiave),
                                   p_codice_rifiuto, v_campo)::text));

    SELECT r.pratica_id
      INTO v_pratica_id
      FROM pratiche.richieste_amministratore r
      JOIN pratiche.pratiche p ON p.id = r.pratica_id
     WHERE p.richiedente_auth_user_id = v_utente
       AND p.emittente_fiscale_id = v_emittente_id
       AND r.target_tipo = p_target_tipo
       AND r.target_chiave = btrim(p_target_chiave)
       AND r.codice_rifiuto = p_codice_rifiuto
       AND r.campo IS NOT DISTINCT FROM v_campo
       AND EXISTS (SELECT 1 FROM config.transizioni_stati_pratiche t
                    WHERE t.stato_da_id = p.stato_id AND t.attivo)
     ORDER BY r.id
     LIMIT 1;
    IF FOUND THEN
        RETURN QUERY SELECT v_pratica_id, true;
        RETURN;
    END IF;

    -- 4. La pratica, il suo step e la richiesta.
    SELECT tp.id
      INTO v_tipo_id
      FROM pratiche.tipi_prestazione tp
     WHERE tp.codice_interno = 'RICHIESTA_AMMINISTRATORE';
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_CONFIG_MANCANTE',
            jsonb_build_object('config', 'pratiche.tipi_prestazione.RICHIESTA_AMMINISTRATORE'),
            NULL::uuid,
            'il tipo di pratica della richiesta all''amministratore');
    END IF;

    v_pratica_id := pratiche.fn_crea_pratica(
        p_emittente_fiscale_id := v_emittente_id,
        p_tipo_prestazione_id  := v_tipo_id,
        p_descrizione          := 'Richiesta all''amministratore');

    UPDATE pratiche.pratiche p
       SET data_scadenza = coalesce(p_data_scadenza, v_oggi)
     WHERE p.id = v_pratica_id;

    SELECT tf.id
      INTO v_step_id
      FROM pratiche.pratiche p
      JOIN pratiche.template_flussi tf ON tf.definizione_id = p.definizione_id
     WHERE p.id = v_pratica_id
       AND tf.attivo
     ORDER BY tf.sequenza, tf.id
     LIMIT 1;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_CONFIG_MANCANTE',
            jsonb_build_object('config', 'pratiche.template_flussi del tipo RICHIESTA_AMMINISTRATORE'),
            NULL::uuid,
            'lo step della richiesta all''amministratore');
    END IF;

    SELECT sf.id
      INTO v_stato_id
      FROM config.stati_flussi_pratiche sf
     WHERE sf.codice_interno = 'DA_ESEGUIRE';

    INSERT INTO pratiche.flussi (pratica_id, template_flusso_id, stato_id)
    VALUES (v_pratica_id, v_step_id, v_stato_id);

    INSERT INTO pratiche.richieste_amministratore
           (pratica_id, target_tipo, target_chiave, codice_rifiuto, campo, modifica_voluta, nota)
    VALUES (v_pratica_id, p_target_tipo, btrim(p_target_chiave), p_codice_rifiuto, v_campo,
            coalesce(p_modifica_voluta, '{}'::jsonb), nullif(btrim(p_nota), ''));

    RETURN QUERY SELECT v_pratica_id, false;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_invia_richiesta_amministratore(p_target_tipo text, p_target_chiave text, p_codice_rifiuto text, p_campo text, p_modifica_voluta jsonb, p_nota text, p_data_scadenza date)
IS 'VERBO: un operatore fermato da un rifiuto chiede a un amministratore. Crea nella stessa transazione la pratica RICHIESTA_AMMINISTRATORE dell''azienda di lavoro di chi chiede, il suo step da eseguire e la riga di pratiche.richieste_amministratore. Scadenza: p_data_scadenza, altrimenti oggi (script.fn_data_operativa). Rende la pratica e gia_aperta: vero se la stessa persona ha gia'' una richiesta aperta sullo stesso oggetto, per lo stesso rifiuto e lo stesso campo, e allora rende quella senza cambiarla. Rifiuti: E_PERMESSO_NEGATO senza una sessione di operatore; E_EMITTENTE_NON_RISOLTO senza un''azienda di lavoro; E_PARAMETRO_INVALIDO, col campo, su oggetto, rifiuto, modifica voluta o scadenza passata; E_CONFIG_MANCANTE se manca il tipo o il suo step. Non chiede permessi sulle pratiche. Non verifica che l''oggetto esista. SECURITY DEFINER: l''applicazione legge soltanto la tabella delle richieste.';
```

</div>

---
{% include-markdown "signature-core.md" %}
