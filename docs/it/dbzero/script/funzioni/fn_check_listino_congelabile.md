{% include-markdown "it/dbzero/script/manual/fn_check_listino_congelabile.md" %}
# ⚙️ Funzione `fn_check_listino_congelabile`

```sql
CREATE FUNCTION fn_check_listino_congelabile(p_documento character varying, p_listino_id bigint, p_listino_versione_id bigint, p_decorrenza date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_listino_congelabile(p_documento character varying, p_listino_id bigint, p_listino_versione_id bigint, p_decorrenza date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$

-- ⚠️ p_documento e' il codice della sorgente (OFFERTA_COMMERCIALE |
--   CONTRATTO), ancorato a config.sorgenti.codice_interno (grammatica
--   unica dei tipi di documento, lotto 1).
DECLARE
    v_versione vendite.listini_versioni.id%TYPE;
    v_iniziale config.stati_doc_listino_versioni.iniziale%TYPE;
    v_valido_al vendite.listini_versioni.valido_al%TYPE;
    v_stato    config.stati_doc_listino_versioni.codice_interno%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dire perche' un documento NON ha una versione di listino con cui
    --   partire: l'offerta all'emissione, il contratto all'attivazione. '[]' = puo'. Non solleva: sollevare e'
    --   mestiere dei guard di transizione, che la CHIAMANO, come le
    --   capability che spengono il pulsante (linee-guida-sql §12.5.2).
    --
    --   La versione giudicata e' vendite.fn_listino_versione_operativa: la
    --   fissata, altrimenti quella in vigore alla piu' tarda fra oggi e
    --   p_decorrenza (l'inizio del contratto). La congelano l'offerta e il
    --   contratto a prezzi bloccati.
    --
    -- Motivi (il primo e' quello che il guard solleva):
    --   1. nessuna versione in vigore quel giorno (OFFERTA_COMMERCIALE, CONTRATTO);
    --   2. la versione fissata e' in bozza o e' finita (solo
    --      OFFERTA_COMMERCIALE: il contratto tiene la versione che
    --      l'offerta accettata gli ha portato, anche se nel frattempo e'
    --      finita). Una versione futura si congela.
    --   Senza listino (negoziato puro del contratto): nessun motivo,
    --   lo giudica il guard del negoziato puro.
    -- =========================================================

    IF p_documento IS NULL OR p_documento NOT IN ('OFFERTA_COMMERCIALE', 'CONTRATTO') THEN
        -- Errore di CHIAMANTE, non di dato: lo stesso codice del
        -- risolutore delle righe.
        PERFORM script.fn_log_and_raise_error(
            'vendite',
            'script.fn_check_listino_congelabile',
            'E_DOC_TIPO_NON_GESTITO',
            jsonb_build_object('documento', p_documento),
            NULL::uuid,
            COALESCE(p_documento, '<null>'));
    END IF;

    IF p_listino_id IS NULL THEN
        RETURN jsonb_build_array();
    END IF;

    v_versione := vendite.fn_listino_versione_operativa(p_listino_id, p_listino_versione_id, p_decorrenza);

    -- 1. Nessuna versione in vigore oggi: offerta.
    IF v_versione IS NULL AND p_documento = 'OFFERTA_COMMERCIALE' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_OFFERTA_EMISSIONE_SENZA_VERSIONE_LISTINO',
            'reason',     'LISTINO_SENZA_VERSIONE_IN_VIGORE',
            'reason_key', 'vendite.offerte.azione_reason.listino_senza_versione_in_vigore',
            'dettaglio',  jsonb_build_object('listino_id', p_listino_id, 'data', (SELECT script.fn_data_operativa())),
            -- Frase chiusa: niente da infilare nei segnaposto.
            'valori',     jsonb_build_array()));
    END IF;

    -- 1. Nessuna versione in vigore oggi, o all'inizio del contratto se
    --    deve ancora cominciare. Vale anche per il contratto che segue il
    --    listino: non congela niente, ma senza versione non ha prezzi.
    IF v_versione IS NULL AND p_documento = 'CONTRATTO' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO',
            'reason',     'LISTINO_SENZA_VERSIONE_IN_VIGORE',
            'reason_key', 'vendite.contratti.azione_reason.listino_senza_versione_in_vigore',
            'dettaglio',  jsonb_build_object('listino_id', p_listino_id, 'data', greatest((SELECT script.fn_data_operativa()), p_decorrenza)),
            'valori',     jsonb_build_array()));
    END IF;

    IF p_documento = 'CONTRATTO' THEN
        RETURN jsonb_build_array();
    END IF;

    -- 2. Offerta: la versione che congelerebbe e' fuori dalla bozza e
    --    non e' finita. Quella in vigore oggi lo e' per costruzione; qui
    --    risponde la versione FISSATA prima dell'emissione.
    SELECT s.iniziale, lv.valido_al, s.codice_interno
      INTO v_iniziale, v_valido_al, v_stato
      FROM vendite.listini_versioni lv
      JOIN config.stati_doc_listino_versioni s ON s.id = lv.stato_doc_listino_versione_id
     WHERE lv.id = v_versione;
    IF NOT FOUND OR v_iniziale OR script.fn_validita_finita(v_valido_al) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA',
            'reason',     'LISTINO_VERSIONE_NON_ATTIVA',
            'reason_key', 'vendite.offerte.azione_reason.listino_versione_non_attiva',
            'dettaglio',  jsonb_build_object('listino_id', p_listino_id,
                                             'listino_versione_id', v_versione,
                                             'stato_versione', v_stato,
                                             'valido_al', v_valido_al),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN jsonb_build_array();
END;
$function$

COMMENT ON FUNCTION script.fn_check_listino_congelabile(p_documento character varying, p_listino_id bigint, p_listino_versione_id bigint, p_decorrenza date)
IS 'Perche'' un documento con eccezioni NON ha una versione di listino con cui partire: l''offerta all''emissione (p_documento = OFFERTA_COMMERCIALE), il contratto all''attivazione (CONTRATTO). p_documento e'' il codice della sorgente (config.sorgenti.codice_interno). Jsonb array di motivi (codice, reason, reason_key, dettaglio, valori), il primo e'' quello che si solleva; ''[]'' = puo''. Giudica vendite.fn_listino_versione_operativa (la fissata, altrimenti quella in vigore alla piu'' tarda fra oggi e p_decorrenza, l''inizio del contratto; senza p_decorrenza, oggi): la congelano l''offerta e il contratto a prezzi bloccati, gli altri contratti seguono il listino ma senza una versione non hanno prezzi. Sui valori della testata: la chiamano anche i guard BEFORE ROW. Motivi, in ordine: 1. nessuna versione in vigore quel giorno, E_OFFERTA_EMISSIONE_SENZA_VERSIONE_LISTINO o E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO (LISTINO_SENZA_VERSIONE_IN_VIGORE, reason_key vendite.offerte.azione_reason.listino_senza_versione_in_vigore o vendite.contratti.azione_reason.listino_senza_versione_in_vigore); 2. solo per l''offerta, la versione fissata e'' in bozza (lo stato iniziale del vocabolario config.stati_doc_listino_versioni) o e'' finita (script.fn_validita_finita della sua fine): E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA (LISTINO_VERSIONE_NON_ATTIVA, reason_key vendite.offerte.azione_reason.listino_versione_non_attiva). Una versione futura si congela. Il contratto a prezzi bloccati tiene la versione che l''offerta gli ha portato anche se nel frattempo e'' finita. Senza listino nessun motivo (negoziato puro, lo giudica vendite.trgfn_contratti_freeze_listino_versione). Altro p_documento: E_DOC_TIPO_NON_GESTITO. Lettori: vendite.trgfn_offerte_commerciali_guard_transizione e vendite.trgfn_contratti_freeze_listino_versione (sollevano il primo motivo), script.fn_available_actions_offerta e script.fn_available_actions_contratto (spengono «Emetti» e «Attiva» col motivo): pulsanti e guard non possono dissentire. Non solleva. SECURITY INVOKER, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
