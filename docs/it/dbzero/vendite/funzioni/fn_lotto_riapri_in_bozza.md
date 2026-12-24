{% include-markdown "it/dbzero/vendite/manual/fn_lotto_riapri_in_bozza.md" %}
# ⚙️ Funzione `fn_lotto_riapri_in_bozza`

```sql
CREATE FUNCTION fn_lotto_riapri_in_bozza(p_lotto_id bigint, p_motivo_annullo text, p_event_code text, p_payload jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_lotto_riapri_in_bozza(p_lotto_id bigint, p_motivo_annullo text, p_event_code text, p_payload jsonb)
 RETURNS TABLE(updated_lotti integer, annullati_task_run integer, stato_precedente character varying)
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_draft_id           config.stati_doc_fiscale.id%TYPE;
    v_stato_da_id        vendite.fatturazione_lotti.stato_doc_fiscale_id%TYPE;
    v_stato_precedente   config.stati_doc_fiscale.codice_interno%TYPE;
    v_updated_lotti      integer := 0;
    v_annullati_task_run integer := 0;
BEGIN
    -- =========================================================
    -- Scopo: lasciare un lotto pronto a ripartire dalla bozza.
    --   Qui vive lo stato del LOTTO: stato di esecuzione, stato
    --   fiscale, stato operativo, riaperto_il, e l'atto nel
    --   giornale. Le fatture le sistema chi chiama, PRIMA.
    -- ⚠️ Non chiede permessi e non controlla il perimetro: e' una
    --   primitiva riservata, dentro verbi DEFINER che l'hanno
    --   gia' fatto e che tengono il lotto FOR UPDATE.
    -- =========================================================
    IF p_lotto_id IS NULL OR p_lotto_id <= 0
       OR p_motivo_annullo IS NULL OR btrim(p_motivo_annullo) = ''
       OR p_event_code IS NULL OR btrim(p_event_code) = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_lotto_riapri_in_bozza',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_lotto_id',       p_lotto_id,
                               'p_motivo_annullo', p_motivo_annullo,
                               'p_event_code',     p_event_code),
            NULL::uuid,
            'vendite.fn_lotto_riapri_in_bozza',
            'il lotto, il motivo dell''annullo delle corse e il codice dell''evento, tutti obbligatori');
    END IF;

    -- ⚠️ LEFT JOIN e non INNER: lo stato fiscale del lotto si
    --   legge anche quando non si risolve nel vocabolario.
    SELECT fl.stato_doc_fiscale_id, sdf.codice_interno
      INTO v_stato_da_id, v_stato_precedente
      FROM vendite.fatturazione_lotti fl
      LEFT JOIN config.stati_doc_fiscale sdf ON sdf.id = fl.stato_doc_fiscale_id
     WHERE fl.id = p_lotto_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_lotto_riapri_in_bozza', 'E_LOTTO_NON_TROVATO',
            jsonb_build_object('lotto_id', p_lotto_id),
            NULL::uuid, p_lotto_id::text);
    END IF;

    -- Lo stato iniziale dal vocabolario, non dal letterale.
    v_draft_id := script.fn_doc_stato_iniziale_id('vendite.fatturazione_lotti'::regclass);
    IF v_draft_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_lotto_riapri_in_bozza', 'E_CONFIG_MANCANTE',
            jsonb_build_object('stati_doc_fiscale', 'iniziale'), NULL::uuid, 'stato iniziale del vocabolario fiscale non configurato');
    END IF;

    -- 🔴 Lo stato di esecuzione del lotto.
    -- fn_resolve_lotto_task_execution_mode legge l'ULTIMO task_run per
    -- (lotto, task, stato_doc): COMPLETATO -> SKIP, ANNULLATO -> RUN.
    -- Senza questo passo il lotto riaperto rilancia e i task vengono
    -- saltati tutti, in silenzio: nessun errore, nessun task_run nuovo,
    -- e il giro sembra riuscito.
    -- ⚠️ NON basta `attivo = false`: quella SELECT non filtra su
    -- `attivo`. La leva e' l'ESITO, e la funzione per scriverlo esiste
    -- gia'.
    -- ⚠️ Si annullano le corse di TUTTI gli step: il lotto risalira'
    -- l'intera catena, e cio' che quelle corse avevano prodotto non
    -- c'e' piu'.
    WITH da_annullare AS (
      SELECT r.id
        FROM vendite.fatturazione_lotti_task_runs r
       WHERE r.lotto_id = p_lotto_id
         AND r.attivo IS TRUE
         AND r.task_stato IS DISTINCT FROM 'ANNULLATO'
    ), annullati AS (
      SELECT vendite.fn_cancel_lotto_task_run(
               d.id,
               jsonb_build_object('motivo', p_motivo_annullo, 'lotto_id', p_lotto_id)
             )
        FROM da_annullare d
    )
    SELECT count(*)::INTEGER INTO v_annullati_task_run FROM annullati;

    -- Lo stato fiscale, attraverso la porta «solo dal verbo»: la
    -- matrice la giudica il guard di transizione del lotto. Su un
    -- lotto gia' in bozza non c'e' passaggio.
    IF v_stato_da_id IS DISTINCT FROM v_draft_id THEN
        PERFORM script.fn_doc_scrivi_stato('vendite.fatturazione_lotti'::regclass,
                                           p_lotto_id, v_draft_id);
    END IF;

    -- stato_operativo torna APERTO: il lotto ha di nuovo lavoro da
    -- fare. stato_lotto NON si tocca: la sua macchina a stati da
    -- COMPLETATO come da ERRORE ammette solo IN_ESECUZIONE, che e'
    -- quello che fara' il giro successivo.
    UPDATE vendite.fatturazione_lotti
       SET stato_operativo      = 'APERTO',
           riaperto_il          = now(),
           data_update          = now(),
           user_update          = current_user
     WHERE id = p_lotto_id;
    GET DIAGNOSTICS v_updated_lotti = ROW_COUNT;

    -- 🔴 L'atto entra nel GIORNALE, dopo l'UPDATE: solo adesso i
    -- contatori sono definitivi.
    -- ⚠️ severity WARN, non INFO: vw_giornale_entita mappa gia'
    -- TASK_RUN ANNULLATO -> WARN, e la causa non puo' stare piu' in
    -- basso del proprio effetto.
    -- ⚠️ correlation_id resta NULL: e' un atto dell'operatore, non un
    -- passo di un giro di pipeline.
    -- ⛔ Il registro e' event_log anche per un motivo di
    -- COMPORTAMENTO: le segnalazioni si compongono da fatture_log
    -- UNION fatturazione_lotti_log, e da event_log si legge solo
    -- l'ancora PIPELINE_STARTED. Un atto registrato non deve
    -- diventare un atto che blocca.
    PERFORM vendite.fn_log_event(
        p_entity_type    => 'LOTTO',
        p_entity_id      => p_lotto_id,
        p_event_code     => p_event_code,
        p_severity       => 'WARN',
        p_correlation_id => NULL::uuid,
        p_payload        => jsonb_build_object(
                                'stato_precedente',   v_stato_precedente,
                                'annullati_task_run', v_annullati_task_run)
                            || COALESCE(p_payload, '{}'::jsonb)
    );

    RETURN QUERY SELECT v_updated_lotti, v_annullati_task_run, v_stato_precedente;
END;
$function$

COMMENT ON FUNCTION vendite.fn_lotto_riapri_in_bozza(p_lotto_id bigint, p_motivo_annullo text, p_event_code text, p_payload jsonb)
IS 'Nucleo comune che lascia un lotto pronto a ripartire dalla bozza: lo chiamano vendite.fn_riporta_lotto_a_draft e vendite.fn_recupera_numeri_fatture, dopo aver sistemato le fatture. Chiude ad ANNULLATO tutte le corse attive dei task del lotto (vendite.fn_cancel_lotto_task_run, col motivo dato nel meta): fn_resolve_lotto_task_execution_mode legge l''ultima corsa e su COMPLETATO risponde SKIP, quindi senza questo passo il lotto riaperto rilancerebbe a vuoto. Porta lo stato fiscale allo stato iniziale del vocabolario con la scrittura comune script.fn_doc_scrivi_stato (su un lotto gia'' in bozza non c''e'' passaggio): la matrice la giudica il guard di transizione vendite.trgfn_fatturazione_lotti_guard_stato. Scrive stato_operativo APERTO e riaperto_il; stato_lotto non si tocca. Registra l''atto in vendite.event_log (entita'' LOTTO, severity WARN) col codice dato e un payload che porta stato_precedente e annullati_task_run piu'' le chiavi di chi chiama. Non chiede permessi e non controlla il perimetro: lo fanno i verbi SECURITY DEFINER che la chiamano, col lotto FOR UPDATE. Ritorna lotti aggiornati, corse annullate, stato fiscale di partenza. Riservata al proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
