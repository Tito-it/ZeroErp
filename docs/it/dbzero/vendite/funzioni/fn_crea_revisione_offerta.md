{% include-markdown "it/dbzero/vendite/manual/fn_crea_revisione_offerta.md" %}
# ⚙️ Funzione `fn_crea_revisione_offerta`

```sql
CREATE FUNCTION fn_crea_revisione_offerta(p_offerta_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_crea_revisione_offerta(p_offerta_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
-- rev 2026-12-09 (brief-db-righe-documento-posizione-descrizione-note,
--   §12.4, Tid): le note di riga di ogni eccezione copiata passano
--   sull'eccezione nuova, col loro flag di stampa (script.fn_note_righe_copia).
--   La revisione e' la stessa offerta: senza, una nota scritta sulla rev N
--   non arrivava alla N+1, ne' all'ordine generato da quella. Le note di
--   testata restano della rev N, come nella revisione del preventivo.
-- rev 2026-12-01 (brief-db-storico-scrivibile-dall-app §5.7.5, passo 9d;
--   20261129-30): p_user esce dalla firma, e le colonne di audit escono
--   dalle INSERT: user_insert e user_update li scrive il trigger di audit
--   con l'operatore della sessione.
-- rev 2026-10-31 (20261031-21, brief-modello-documento-vendita §17), R-1):
--   l'offerta che non c'e' e' E_OFFERTA_NON_TROVATA (404), non
--   E_PARAMETRO_INVALIDO; lo stato da cui si revisiona e' l'emissione
--   del vocabolario, non 'EMESSA'.
-- rev 2026-10-24 (20261024-18, brief-modello-documento-vendita N-1/P-2):
--   lo stato iniziale non si scrive piu' qui: lo mette il trigger della
--   nascita (script.trgfn_doc_stato_iniziale), letto dal vocabolario.
-- Scopo:
--   Creare una nuova revisione (rev.N+1) in stato BOZZA a partire
--   da un'offerta in stato EMESSA. Copia testata, eccezioni attive
--   coi loro componenti, e utility (1:1). Il trigger z90 revisione (Step 6) marca
--   automaticamente il padre (rev.N) come SUPERATA al momento
--   dell'INSERT della testata rev.N+1.
--
-- Regole:
--   - stato corrente DEVE essere EMESSA
--   - uid e codice OFC-* generati ex novo (default + BEFORE trigger)
--   - revisione_numero = rev.N.revisione_numero + 1
--   - revisione_padre_id = p_offerta_id
--   - eccezioni: solo quelle con attivo IS TRUE; stato approvazione
--     prezzo (stato_approvazione_prezzo + pratica_approvazione_prezzo_id)
--     copiato 1:1 / carry-forward (rev2, 2026-06-01) per preservare
--     l'invariante "prezzo fuori-policy sempre marcato".
--   - componenti delle eccezioni copiate: TUTTI (anche gli opzionali
--     spenti, che sono una scelta), rimappati sull'eccezione nuova;
--     stato e pratica di approvazione 1:1 come sulle eccezioni
--     (rev 2026-10-05: prima non si copiavano)
--   - note di riga delle eccezioni copiate: tutte, col loro flag di
--     stampa (rev 2026-12-09); le note di testata no
--   - utility: copia 1:1 (un record per offerta)
--   - indirizzi: copia 1:1 di tutti gli slot, come la revisione del
--     preventivo (rev 2026-10-11, D-4 di Tid)
--   - timestamp transizione (data_emissione, ...) restano NULL
--   - listino_versione_id NULL: la revisione congela alla sua emissione
--     (rev 2026-10-07, A-D3, brief-db-offerta-emissione-ed-erogazione)
--
-- Parametri:
--   p_offerta_id : ID dell'offerta da revisionare
DECLARE
    v_stato_corrente_cod  config.stati_doc_offerte.codice_interno%TYPE;
    v_emissione           config.stati_doc_offerte.emissione%TYPE;
    v_new_id              vendite.offerte_commerciali.id%TYPE;
    v_ecc                 vendite.offerte_commerciali_eccezioni%ROWTYPE;
    v_new_ecc_id          vendite.offerte_commerciali_eccezioni.id%TYPE;
    -- Le coppie (eccezione della rev N, eccezione della N+1), per la copia
    -- delle note di riga dopo il ciclo.
    v_ecc_rev_n           vendite.offerte_commerciali_eccezioni.id%TYPE[] := '{}';
    v_ecc_rev_nuova       vendite.offerte_commerciali_eccezioni.id%TYPE[] := '{}';
BEGIN
    -- Guard: parametro obbligatorio
    IF p_offerta_id IS NULL OR p_offerta_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_crea_revisione_offerta',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object('param', 'p_offerta_id', 'value', p_offerta_id),
            NULL::uuid,
            'p_offerta_id = ' || COALESCE(p_offerta_id::text, 'NULL')
        );
    END IF;

    -- Recupera stato corrente dell'offerta da revisionare.
    SELECT sdo.codice_interno, sdo.emissione
      INTO v_stato_corrente_cod, v_emissione
      FROM vendite.offerte_commerciali oc
      JOIN config.stati_doc_offerte sdo ON sdo.id = oc.stato_doc_offerta_id
     WHERE oc.id = p_offerta_id;

    -- Guard: offerta non trovata (o fuori perimetro): un 404, come nel
    -- push a contratto e nella generazione dell'ordine.
    IF v_stato_corrente_cod IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_crea_revisione_offerta',
            'E_OFFERTA_NON_TROVATA',
            jsonb_build_object('offerta_id', p_offerta_id),
            NULL::uuid,
            p_offerta_id::text
        );
    END IF;

    -- Guard: revisione ammessa SOLO dallo stato di emissione (EMESSA),
    -- dal vocabolario.
    -- BOZZA si modifica direttamente; ACCETTATA/RIFIUTATA/SUPERATA/ANNULLATA
    -- sono terminali immutabili.
    IF NOT v_emissione THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_crea_revisione_offerta',
            'E_OFFERTA_REVISIONE_STATO_NON_AMMESSO',
            jsonb_build_object(
                'offerta_id',     p_offerta_id,
                'stato_corrente', v_stato_corrente_cod
            ),
            NULL::uuid,
            p_offerta_id::text,
            v_stato_corrente_cod
        );
    END IF;

    -- Guard (rev 2026-09-24): nessuna revisione con un prezzo IN ATTESA.
    --   Le eccezioni si ricopiano con stato e pratica di approvazione (sotto):
    --   una in attesa resterebbe legata alla pratica della rev N, e sulla
    --   rev N+1 l'attesa non finirebbe piu'. Decisione di Tid del 2026-09-24:
    --   prima l'esito, poi la revisione.
    -- ⭐ Il predicato e' script.fn_check_prezzi_in_attesa, lo STESSO con cui
    --   fn_available_actions_offerta spegne «Crea revisione». Approvato e
    --   rifiutato NON bloccano: si ricopiano.
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', 'fn_crea_revisione_offerta',
        script.fn_check_prezzi_in_attesa('vendite.offerte_commerciali'::regclass, p_offerta_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('offerta_id', p_offerta_id));

    -- INSERT testata rev.N+1.
    -- uid: generato da default (uuidv7()) — non incluso nella lista colonne.
    -- codice: generato dal trigger trgfn_offerte_commerciali_gen_codice
    --   (BEFORE INSERT, Step 5) — non incluso; viene posto NULL prima
    --   del trigger, che lo sovrascrive con il prossimo OFC-NNNNNNN.
    -- I timestamp di transizione (data_emissione, data_accettazione,
    --   data_rifiuto, data_annullamento) restano NULL: la rev.N+1 parte
    --   come BOZZA e li acquisisce al momento delle proprie transizioni.
    INSERT INTO vendite.offerte_commerciali (
        emittente_fiscale_id,
        billing_account_id,
        istanza_utility_id,
        utility_id,
        listino_id,
        listino_versione_id,
        listino_versione_bloccata,
        valore_variazione_globale,
        tipo_variazione_globale,
        validita_dal,
        validita_al,
        revisione_numero,
        revisione_padre_id,
        generazione_canone,
        mese_partenza_canone,
        meta
    )
    SELECT
        oc.emittente_fiscale_id,
        oc.billing_account_id,
        oc.istanza_utility_id,
        oc.utility_id,
        oc.listino_id,
        -- ⭐ rev 2026-10-07 (decisione A-D3 di Tid): la revisione NON
        -- eredita la versione congelata del padre. E' una proposta nuova,
        -- mandata in un giorno nuovo: vive sulla versione in vigore e la
        -- congela alla SUA emissione. Con la copia, una revisione su una
        -- versione nel frattempo chiusa non si emetteva piu'.
        NULL,
        oc.listino_versione_bloccata,
        oc.valore_variazione_globale,
        oc.tipo_variazione_globale,
        oc.validita_dal,
        oc.validita_al,
        oc.revisione_numero + 1,
        p_offerta_id,
        oc.generazione_canone,
        oc.mese_partenza_canone,
        oc.meta
    FROM vendite.offerte_commerciali oc
    WHERE oc.id = p_offerta_id
    RETURNING id INTO v_new_id;

    -- Il trigger trg_offerte_commerciali_z90_revisione_ins ha gia'
    -- marcato il padre (p_offerta_id) come SUPERATA al momento
    -- dell'INSERT della testata rev.N+1 (AFTER INSERT, Step 6).

    -- Copia eccezioni rev.N -> rev.N+1 (solo righe attive, 1:1), e per
    -- ciascuna i suoi componenti, rimappati sull'eccezione nuova.
    -- stato_approvazione_prezzo + pratica_approvazione_prezzo_id:
    --   carry-forward 1:1 (rev2), sulle eccezioni e sui componenti.
    --   Vedi header changelog per razionale (invariante "prezzo
    --   fuori-policy sempre marcato").
    -- ⭐ rev 2026-10-05 (brief-db-righe-esclusione-solo-non-si-vende
    --   §8.2 B1): fino a oggi questo blocco diceva «nessun remap
    --   necessario: le eccezioni non hanno tabelle figlie», e non era
    --   vero — offerte_commerciali_eccezioni_componenti e' la figlia.
    --   Una revisione di un'offerta con un bundle nasceva senza
    --   componenti, e il push la portava cosi' nel contratto.
    -- Una riga alla volta, con RETURNING, come fn_push_offerta_a_contratto:
    --   la corrispondenza vecchia -> nuova e' quella dell'INSERT, non un
    --   ordine di assegnazione degli id dato per scontato.
    -- I componenti si copiano TUTTI, attivi e no: un opzionale spento e'
    --   una scelta dell'offerta, e la revisione e' la stessa offerta
    --   (stessa regola del push). I trigger del componente lavorano come
    --   alla nascita: m50 ricalcola la quantita' dalla madre, z90 il
    --   prezzo della madre dai componenti ATTIVI — cioe' lo stesso
    --   prezzo della rev N, che lo stesso trigger aveva calcolato.
    FOR v_ecc IN
        SELECT oce.*
          FROM vendite.offerte_commerciali_eccezioni oce
         WHERE oce.offerta_id = p_offerta_id
           AND oce.attivo IS TRUE
         ORDER BY oce.id
    LOOP
        INSERT INTO vendite.offerte_commerciali_eccezioni (
            offerta_id,
            articolo_id,
            tipo_eccezione,
            tipo_erogazione,
            fonte_quantita_attesa,
            periodicita,
            generazione_canone,
            prezzo_unitario,
            quantita,
            qta_operativa,
            uom_operativa_id,
            factor_to_base,
            ordine,
            attivo,
            meta,
            stato_approvazione_prezzo,
            pratica_approvazione_prezzo_id,
            origine_prezzo,
            listino_versione_id,
            listino_riga_id,
            prezzo_resolver_context
        )
        VALUES (
            v_new_id,
            v_ecc.articolo_id,
            v_ecc.tipo_eccezione,
            v_ecc.tipo_erogazione,
            v_ecc.fonte_quantita_attesa,
            v_ecc.periodicita,
            v_ecc.generazione_canone,
            v_ecc.prezzo_unitario,
            v_ecc.quantita,
            v_ecc.qta_operativa,
            v_ecc.uom_operativa_id,
            v_ecc.factor_to_base,
            v_ecc.ordine,
            v_ecc.attivo,
            v_ecc.meta,
            v_ecc.stato_approvazione_prezzo,
            v_ecc.pratica_approvazione_prezzo_id,
            v_ecc.origine_prezzo,
            v_ecc.listino_versione_id,
            v_ecc.listino_riga_id,
            v_ecc.prezzo_resolver_context
        )
        RETURNING id INTO v_new_ecc_id;

        v_ecc_rev_n     := v_ecc_rev_n     || v_ecc.id;
        v_ecc_rev_nuova := v_ecc_rev_nuova || v_new_ecc_id;

        -- Un componente SPENTO in attesa si copia SENZA marca e senza pratica
        -- (D-3 di Tid, 2026-10-08, brief-db-righe-e-componenti-debiti-residui
        -- §3): la pratica e' della rev N, e sulla rev N+1 non si esiterebbe
        -- mai. Un attivo in attesa qui non arriva (guard di testa). Approvato e
        -- rifiutato si copiano 1:1. ⚠️ La richiesta nuova alla riaccensione e'
        -- dell'L3 dei componenti, che non esiste ancora: debito dichiarato.
        INSERT INTO vendite.offerte_commerciali_eccezioni_componenti (
            eccezione_offerta_id,
            articolo_componente_id,
            componente_id,
            coeff_qta_snapshot,
            quantita,
            uom_operativa_id,
            factor_to_base,
            qta_operativa,
            prezzo_unitario,
            iva_id,
            origine_prezzo,
            listino_versione_id,
            listino_riga_id,
            prezzo_resolver_context,
            stato_approvazione_prezzo,
            pratica_approvazione_prezzo_id,
            meta,
            ordine,
            attivo
        )
        SELECT
            v_new_ecc_id,
            occ.articolo_componente_id,
            occ.componente_id,
            occ.coeff_qta_snapshot,
            occ.quantita,
            occ.uom_operativa_id,
            occ.factor_to_base,
            occ.qta_operativa,
            occ.prezzo_unitario,
            occ.iva_id,
            occ.origine_prezzo,
            occ.listino_versione_id,
            occ.listino_riga_id,
            occ.prezzo_resolver_context,
            CASE WHEN occ.attivo IS NOT TRUE AND occ.stato_approvazione_prezzo = 'PENDING'
                 THEN NULL ELSE occ.stato_approvazione_prezzo END,
            CASE WHEN occ.attivo IS NOT TRUE AND occ.stato_approvazione_prezzo = 'PENDING'
                 THEN NULL ELSE occ.pratica_approvazione_prezzo_id END,
            occ.meta,
            occ.ordine,
            occ.attivo
        FROM vendite.offerte_commerciali_eccezioni_componenti occ
        WHERE occ.eccezione_offerta_id = v_ecc.id
        ORDER BY occ.id;
    END LOOP;

    -- Le note di riga delle eccezioni della rev N sulle eccezioni della N+1,
    -- col loro flag di stampa: il building block delle note di riga. La
    -- rev N+1 e' nello stato iniziale, e il lucchetto delle note la lascia
    -- scrivere.
    PERFORM script.fn_note_righe_copia(
        p_note                 => 'vendite.note'::regclass,
        p_tipo_origine         => 'OFFERTA_COMMERCIALE',
        p_righe_origine        => v_ecc_rev_n,
        p_tipo_destinazione    => 'OFFERTA_COMMERCIALE',
        p_testata_destinazione => v_new_id,
        p_righe_destinazione   => v_ecc_rev_nuova,
        p_una_volta            => false);

    -- Copia utility rev.N -> rev.N+1 (1:1, un solo record per offerta).
    -- La UNIQUE (offerta_id) su offerte_commerciali_utilities garantisce
    -- che la SELECT ritorni al piu' un record.
    INSERT INTO vendite.offerte_commerciali_utilities (
        offerta_id,
        istanza_utility_id,
        utility_id,
        istanza_dati_precontrattuali_id,
        classe_utenza_id,
        tipo_utenza_id,
        param_1_num,
        param_2_txt,
        meta
    )
    SELECT
        v_new_id,
        ocu.istanza_utility_id,
        ocu.utility_id,
        ocu.istanza_dati_precontrattuali_id,
        ocu.classe_utenza_id,
        ocu.tipo_utenza_id,
        ocu.param_1_num,
        ocu.param_2_txt,
        ocu.meta
    FROM vendite.offerte_commerciali_utilities ocu
    WHERE ocu.offerta_id = p_offerta_id;

    -- Copia indirizzi rev.N -> rev.N+1 (rev 2026-10-11, D-4 di Tid,
    -- brief-db-indirizzi-documento-seguono-il-cliente). La revisione e' lo
    -- stesso documento: senza, nasceva senza indirizzi e perdeva Fatturazione,
    -- Fornitura e Residenza scelte sulla rev.N. Stessa forma della gemella
    -- vendite.fn_crea_revisione_preventivo: tutti gli slot, snapshot e
    -- origini 1:1. La testata ha lo stesso cliente (BA, istanza copiati),
    -- quindi il guard d'origine li trova del cliente; la rev.N+1 e' in BOZZA
    -- e il lock dei satelliti lascia scrivere.
    INSERT INTO vendite.offerte_commerciali_indirizzi (
        offerta_id, tipo_indirizzo_id, snapshot,
        origine_indirizzo_id, origine_soggetto_ruolo_id
    )
    SELECT
        v_new_id, oi.tipo_indirizzo_id, oi.snapshot,
        oi.origine_indirizzo_id, oi.origine_soggetto_ruolo_id
    FROM vendite.offerte_commerciali_indirizzi oi
    WHERE oi.offerta_id = p_offerta_id;

    RETURN v_new_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_crea_revisione_offerta(p_offerta_id bigint)
IS 'Crea la revisione N+1 di un''offerta nello stato di emissione del vocabolario (altrimenti E_OFFERTA_REVISIONE_STATO_NON_AMMESSO; E_OFFERTA_NON_TROVATA se l''offerta non c''e'') e ne ritorna l''id. Rifiuta se un prezzo e'' in attesa: il primo motivo di script.fn_check_prezzi_in_attesa, lo stesso con cui la capability spegne «Crea revisione». Copia la testata con il listino, la scelta dei prezzi bloccati e la variazione globale; listino_versione_id nasce NULL e la versione si congela all''emissione della revisione (trgfn_offerte_commerciali_guard_transizione). Copia le eccezioni attive e, per ciascuna, tutti i suoi componenti, anche gli opzionali spenti, rimappati sull''eccezione nuova, e le note di riga di ogni eccezione copiata, col loro flag di stampa (script.fn_note_righe_copia); le note di testata restano della revisione N. Le marche di approvazione prezzo si copiano 1:1; il componente spento in attesa si copia senza marca e senza pratica. Copia le utility e gli indirizzi, tutti gli slot con snapshot e origini. uid e codice nascono nuovi; lo stato iniziale lo mette script.trgfn_doc_stato_iniziale, e il trigger della revisione porta il padre a SUPERATA. Chi crea la revisione lo scrive il trigger di audit, dall''operatore della sessione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
