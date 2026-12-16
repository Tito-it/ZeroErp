{% include-markdown "it/dbzero/script/manual/fn_check_versione_listino_chiudibile.md" %}
# ⚙️ Funzione `fn_check_versione_listino_chiudibile`

```sql
CREATE FUNCTION fn_check_versione_listino_chiudibile(p_versione_id bigint, p_valido_al date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_versione_listino_chiudibile(p_versione_id bigint, p_valido_al date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_versione vendite.listini_versioni%ROWTYPE;
    v_iniziale config.stati_doc_listino_versioni.iniziale%TYPE;
    v_oggi     vendite.listini_versioni.valido_al%TYPE;
    v_articolo catalogo.articoli.codice%TYPE;
    -- Il motivo di una riga: un elemento jsonb di una fn_check_*, nessuna
    -- colonna dietro.
    v_motivo   jsonb;
BEGIN
    -- =========================================================
    -- Scopo: dire perche' la fine di una versione di listino NON
    --   si porta a p_valido_al (NULL: se il pulsante si accende,
    --   o la fine si toglie). '[]' = si puo'. Non solleva:
    --   sollevare e' del verbo, che la chiama, come la superficie
    --   della lista (linee-guida-sql §12.5.2). L'ordine dei
    --   motivi e' il contratto.
    -- =========================================================
    SELECT lv.* INTO v_versione
      FROM vendite.listini_versioni lv
     WHERE lv.id = p_versione_id;
    IF NOT FOUND THEN
        RETURN jsonb_build_array();
    END IF;

    SELECT s.iniziale INTO v_iniziale
      FROM config.stati_doc_listino_versioni s
     WHERE s.id = v_versione.stato_doc_listino_versione_id;

    -- 1. In bozza la fine si decide con le altre date.
    IF v_iniziale THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_LISTINO_VERSIONE_NON_CHIUDIBILE',
            'reason',     'VERSIONE_NON_ATTIVA',
            'reason_key', 'vendite.listini.azione_reason.versione_non_attiva',
            'dettaglio',  jsonb_build_object('listino_versione_id', v_versione.id,
                                             'listino_id', v_versione.listino_id),
            'valori',     jsonb_build_array(v_versione.codice_versione, 'in bozza')));
    END IF;

    -- 2. Finita, e il listino ha gia' una versione dopo: e' storia.
    --    La reason_key e' sua: versione_chiusa e' delle righe.
    IF vendite.fn_listino_versione_ferma(v_versione.id) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_LISTINO_VERSIONE_NON_CHIUDIBILE',
            'reason',     'VERSIONE_CHIUSA',
            'reason_key', 'vendite.listini.azione_reason.versione_chiusa_con_successiva',
            'dettaglio',  jsonb_build_object('listino_versione_id', v_versione.id,
                                             'listino_id', v_versione.listino_id,
                                             'valido_al', v_versione.valido_al),
            'valori',     jsonb_build_array(v_versione.codice_versione,
                                            'finita, e il listino ha una versione successiva')));
    END IF;

    -- 3. La fine non sta nel passato: i documenti gia' datati
    --    dopo quella fine perderebbero il prezzo.
    v_oggi := script.fn_data_operativa();
    IF p_valido_al < v_oggi THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_LISTINO_VERSIONE_FINE_NEL_PASSATO',
            'reason',     'FINE_NEL_PASSATO',
            'reason_key', 'vendite.listini.azione_reason.fine_nel_passato',
            'dettaglio',  jsonb_build_object('listino_versione_id', v_versione.id,
                                             'listino_id', v_versione.listino_id,
                                             'valido_al', p_valido_al,
                                             'oggi', v_oggi),
            'valori',     jsonb_build_array(v_versione.codice_versione,
                                            to_char(p_valido_al, 'DD/MM/YYYY'),
                                            to_char(v_oggi, 'DD/MM/YYYY'))));
    END IF;

    -- 4. Una versione finita si riapre. Mentre era finita le sue
    --    righe non erano vive, e la struttura di un articolo puo'
    --    essere cambiata: si rifa' la domanda dei guard di riga.
    --    Le unita' di misura le giudica il guard del periodo
    --    (vendite.trgfn_listini_versioni_guard_uom_periodo).
    IF script.fn_validita_finita(v_versione.valido_al) THEN
        SELECT a.codice, m.motivo
          INTO v_articolo, v_motivo
          FROM vendite.listini_righe r
          JOIN catalogo.articoli a ON a.id = r.articolo_id
         CROSS JOIN LATERAL (
               SELECT script.fn_check_riga_documento_su_contesto(
                          script.fn_articolo_riga_contesto('LISTINO_VERSIONE', v_versione.id, NULL),
                          r.articolo_id, NULL, NULL, NULL) -> 0 AS motivo) m
         WHERE r.listino_versione_id = v_versione.id
           AND r.attivo IS TRUE
           AND m.motivo IS NOT NULL
         ORDER BY a.codice, r.id
         LIMIT 1;
        IF FOUND THEN
            RETURN jsonb_build_array(jsonb_build_object(
                'codice',     'E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA',
                'reason',     'RIGA_NON_AMMESSA',
                'reason_key', 'vendite.listini.azione_reason.riapertura_riga_non_ammessa',
                'dettaglio',  jsonb_build_object('listino_versione_id', v_versione.id,
                                                 'listino_id', v_versione.listino_id,
                                                 'articolo', v_articolo,
                                                 'motivo', v_motivo),
                'valori',     jsonb_build_array(v_versione.codice_versione, v_articolo)));
        END IF;
    END IF;

    RETURN jsonb_build_array();
END;
$function$

COMMENT ON FUNCTION script.fn_check_versione_listino_chiudibile(p_versione_id bigint, p_valido_al date)
IS 'Perche'' la fine di una versione di listino NON si porta alla data p_valido_al: jsonb array di motivi (codice, reason, reason_key, dettaglio, valori), il primo e'' quello che si solleva; ''[]'' = si puo''. p_valido_al NULL: se il pulsante si accende, e la rimozione della fine. Motivi, in ordine: 1. E_LISTINO_VERSIONE_NON_CHIUDIBILE (VERSIONE_NON_ATTIVA, reason_key vendite.listini.azione_reason.versione_non_attiva: in bozza, lo stato iniziale del vocabolario config.stati_doc_listino_versioni, la fine si decide con le altre date); 2. E_LISTINO_VERSIONE_NON_CHIUDIBILE (VERSIONE_CHIUSA, reason_key vendite.listini.azione_reason.versione_chiusa_con_successiva: finita, e il listino ha una versione successiva, vendite.fn_listino_versione_ferma); 3. E_LISTINO_VERSIONE_FINE_NEL_PASSATO (FINE_NEL_PASSATO: p_valido_al precede la data operativa, script.fn_data_operativa; oggi e'' ammesso); 4. E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA (RIGA_NON_AMMESSA, reason_key vendite.listini.azione_reason.riapertura_riga_non_ammessa: la versione e'' finita, si riaprirebbe, e una sua riga attiva oggi non sarebbe ammessa, script.fn_check_riga_documento_su_contesto; il dettaglio porta l''articolo e il motivo della riga). Una versione finita e ultima del listino si riapre: la fine si sposta o si toglie. Le unita'' di misura del periodo che si allarga le giudica vendite.trgfn_listini_versioni_guard_uom_periodo; una fine prima dell''inizio il guard comune delle date. Versione inesistente o fuori perimetro: ''[]''. Non solleva. La chiamano il verbo vendite.fn_programma_chiusura_versione_listino e la superficie vendite.vw_listini_versioni_azioni (registro config.azioni_riga, CHIUDI_VERSIONE_LISTINO). Non sta nel guard per stato: l''attivazione chiude la precedente anche nel passato. SECURITY INVOKER, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
