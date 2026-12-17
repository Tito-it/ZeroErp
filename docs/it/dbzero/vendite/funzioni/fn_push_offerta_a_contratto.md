{% include-markdown "it/dbzero/vendite/manual/fn_push_offerta_a_contratto.md" %}
# ⚙️ Funzione `fn_push_offerta_a_contratto`

```sql
CREATE FUNCTION fn_push_offerta_a_contratto(p_offerta_id bigint, p_pratica_id bigint, p_chiudi_contratto_esistente boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_push_offerta_a_contratto(p_offerta_id bigint, p_pratica_id bigint, p_chiudi_contratto_esistente boolean DEFAULT false)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
-- rev 2026-11-06 (brief-db-sorgente-documento-e-riga giro T.3): la testata scrive
--   la provenienza con la chiave del key_selector (sorgente_id/sorgente_uid),
--   letta una volta per testata e righe (offerta_id ritirata nel giro T.5, il
--   2026-11-07). L'aggancio alla pratica scrive l'id del contratto, non il suo uid
--   (il tipo CONTRATTO ha chiave id: l'uid lo rifiutava il guard testuale).
-- rev 2026-10-24 (20261024-13, brief-modello-documento-vendita N-1/P-2):
--   lo stato iniziale non si scrive piu' qui: lo mette il trigger della
--   nascita (script.trgfn_doc_stato_iniziale), letto dal vocabolario.
-- rev 2026-10-20 (20261020-57, brief-db-grammatica-unica-documenti, 2d G-6):
--   l'ambito degli indirizzi CONTRATTI diventa CONTRATTO, il codice
--   della sorgente; firma e RETURNS ancorati.
DECLARE
    -- Il BERSAGLIO dei due guard di idempotenza: l'array {tipo,id} dei
    -- documenti gia' generati. ⚠️ `jsonb` esplicito — e' un frammento del
    -- context, non il valore di una colonna.
    v_bersagli jsonb;
    v_offerta               vendite.offerte_commerciali%ROWTYPE;
    v_stato_cod             config.stati_doc_offerte.codice_interno%TYPE;
    v_accettazione          config.stati_doc_offerte.accettazione%TYPE;
    v_contratto_id          vendite.contratti.id%TYPE;
    v_eccezione             vendite.offerte_commerciali_eccezioni%ROWTYPE;
    v_riga_id               vendite.contratti_righe.id%TYPE;
    v_prov_tipo_id          vendite.contratti_righe.sorgente_tipo_id%TYPE;
    v_prov_id               vendite.contratti_righe.sorgente_id%TYPE;
    v_prov_uid              vendite.contratti_righe.sorgente_uid%TYPE;
    v_overlap_id            vendite.contratti.id%TYPE;
    v_overlap_numero        vendite.contratti.numero%TYPE;
    c_ambito        CONSTANT vendite.contratti.ambito%TYPE := 'COMMODITY';
BEGIN
    -- Guard: parametro obbligatorio e valido.
    IF p_offerta_id IS NULL OR p_offerta_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_push_offerta_a_contratto',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object('param', 'p_offerta_id', 'value', p_offerta_id),
            NULL::uuid,
            'p_offerta_id = ' || COALESCE(p_offerta_id::text, 'NULL')
        );
    END IF;

    -- L'offerta, in fila (sotto RLS): il documento vivo si cerca dopo averla
    -- bloccata, qui e in vendite.fn_genera_ordine_da_offerta. Due verbi sulla
    -- stessa offerta si aspettano, e il secondo vede il documento del primo.
    SELECT * INTO v_offerta
      FROM vendite.offerte_commerciali
     WHERE id = p_offerta_id
       FOR UPDATE;

    -- Guard: offerta non trovata.
    -- ⚠️ rev 2026-08-06: qui c'era E_PARAMETRO_INVALIDO. L'operatore leggeva
    --   «Parametro non valido: offerta non trovata: 42» — una frase che
    --   contraddice se' stessa — e il backend rispondeva 400 su una condizione
    --   che e' un 404. Il valore variadico non deve piu' ripetere la frase: il
    --   messaggio di E_OFFERTA_NON_TROVATA la dice gia'. Brief §18.2/§18.5a.
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_push_offerta_a_contratto',
            'E_OFFERTA_NON_TROVATA',
            jsonb_build_object('offerta_id', p_offerta_id),
            NULL::uuid,
            p_offerta_id::text
        );
    END IF;

    -- Recupera codice stato dell'offerta, e se e' l'accettazione.
    SELECT codice_interno, accettazione INTO v_stato_cod, v_accettazione
      FROM config.stati_doc_offerte
     WHERE id = v_offerta.stato_doc_offerta_id;

    -- Guard: push ammesso SOLO dallo stato di accettazione, dal
    -- vocabolario (rev 2026-10-31 (20261031-17, brief-modello-documento-vendita §17)).
    IF v_accettazione IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_push_offerta_a_contratto',
            'E_OFFERTA_PUSH_STATO_NON_AMMESSO',
            jsonb_build_object(
                'offerta_id',     p_offerta_id,
                'stato_corrente', COALESCE(v_stato_cod, 'NULL')
            ),
            NULL::uuid,
            p_offerta_id::text,
            COALESCE(v_stato_cod, 'NULL')
        );
    END IF;

    -- Guard idempotenza: contratto gia' generato per questa offerta?
    --
    -- ⭐ IL BERSAGLIO NON E' L'OFFERTA — ed e' la cosa che questo scaglione ha
    --    insegnato. La frase nomina l'offerta perche' e' il soggetto del
    --    discorso, ma l'operatore l'offerta ce l'ha gia' davanti: quello che
    --    non riesce a raggiungere e' il CONTRATTO che risulta gia' generato.
    --    Il bersaglio e' «dove devi andare», non «di cosa stiamo parlando».
    --
    -- ⚠️ L'EXISTS diventa una raccolta: costa una scansione uguale e porta via
    --    gli id. Sono un array perche' se i contratti fossero piu' d'uno —
    --    l'anomalia che questo guard esiste per fermare — l'operatore deve
    --    poterli vedere tutti, non solo il primo.
    --
    -- ⭐ rev 2026-10-11 (D-3/D-6 di brief-db-annullo-documento-con-legami):
    --    solo i documenti VIVI, dalla sede unica vendite.fn_offerta_documenti_vivi.
    --    Un contratto annullato conserva la provenienza ma non consuma l'offerta.
    SELECT jsonb_agg(jsonb_build_object('tipo', d.tipo, 'id', d.documento_id::text)
                     ORDER BY d.documento_id)
      INTO v_bersagli
      FROM vendite.fn_offerta_documenti_vivi(p_offerta_id) AS d
     WHERE d.tipo = 'CONTRATTO';

    IF v_bersagli IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_push_offerta_a_contratto',
            'E_OFFERTA_CONTRATTO_GIA_GENERATO',
            jsonb_build_object('offerta_id', p_offerta_id,
                               'bersaglio',  v_bersagli),
            NULL::uuid,
            p_offerta_id::text
        );
    END IF;

    -- Guard mutua esclusivita': ordine gia' generato per questa offerta?
    -- Stesso principio del guard qui sopra: si manda l'operatore sull'ORDINE
    -- che esiste, non sull'offerta che ha gia' aperto.
    -- Solo gli ordini VIVI (rev 2026-10-11, come sopra).
    SELECT jsonb_agg(jsonb_build_object('tipo', d.tipo, 'id', d.documento_id::text)
                     ORDER BY d.documento_id)
      INTO v_bersagli
      FROM vendite.fn_offerta_documenti_vivi(p_offerta_id) AS d
     WHERE d.tipo = 'ORDINE_VENDITA';

    IF v_bersagli IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_push_offerta_a_contratto',
            'E_OFFERTA_ORDINE_GIA_GENERATO',
            jsonb_build_object('offerta_id', p_offerta_id,
                               'bersaglio',  v_bersagli),
            NULL::uuid,
            p_offerta_id::text
        );
    END IF;

    -- La provenienza: il tipo e la chiave dell'offerta, per il key_selector del
    -- tipo (script.fn_sorgente_provenienza, che solleva E_SORG_CONF se il tipo
    -- non e' a catalogo). Una volta sola, per la testata e per le righe.
    SELECT p.sorgente_tipo_id, p.sorgente_id, p.sorgente_uid
      INTO v_prov_tipo_id, v_prov_id, v_prov_uid
      FROM script.fn_sorgente_provenienza('OFFERTA_COMMERCIALE', p_offerta_id::text) p;

    -- =====================================================
    -- Successione su overlap (meccanismo generico, brief §3.4)
    -- =====================================================
    PERFORM pg_advisory_xact_lock(
        hashtext('vendite.contratti.overlap'),
        hashtext(v_offerta.billing_account_id::text || ':'
                 || v_offerta.istanza_utility_id::text || ':'
                 || v_offerta.utility_id::text || ':'
                 || c_ambito)
    );

    v_overlap_id := vendite.fn_contratto_sovrapposto(
        v_offerta.billing_account_id,
        v_offerta.istanza_utility_id,
        v_offerta.utility_id,
        c_ambito,
        v_offerta.validita_dal,
        v_offerta.validita_al
    );

    IF v_overlap_id IS NOT NULL THEN
        SELECT numero INTO v_overlap_numero
          FROM vendite.contratti WHERE id = v_overlap_id;

        IF NOT COALESCE(p_chiudi_contratto_esistente, false) THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite', 'fn_push_offerta_a_contratto',
                'E_CONTRATTO_OVERLAP_ESISTENTE',
                jsonb_build_object(
                    'offerta_id',           p_offerta_id,
                    'contratto_overlap_id', v_overlap_id,
                    'numero',               v_overlap_numero,
                    'validita_dal',         v_offerta.validita_dal,
                    'validita_al',          v_offerta.validita_al
                ),
                NULL::uuid,
                COALESCE(v_overlap_numero, v_overlap_id::text)
            );
        ELSE
            PERFORM vendite.fn_chiudi_contratto_per_successione(
                v_overlap_id, v_offerta.validita_dal
            );
        END IF;
    END IF;

    -- INSERT contratto in DRAFT — copia campi business 1:1 dall'offerta.
    BEGIN
        INSERT INTO vendite.contratti (
            billing_account_id,
            istanza_utility_id,
            utility_id,
            listino_id,
            listino_versione_id,
            listino_versione_bloccata,
            valore_variazione_globale,
            tipo_variazione_globale,
            valido_dal,
            valido_al,
            sorgente_tipo_id,
            sorgente_id,
            sorgente_uid,
            emittente_fiscale_id,
            generazione_canone,
            mese_partenza_canone,
            meta
        )
        VALUES (
            v_offerta.billing_account_id,
            v_offerta.istanza_utility_id,
            v_offerta.utility_id,
            v_offerta.listino_id,
            -- A prezzi bloccati il contratto tiene la versione che il cliente
            -- ha firmato; altrimenti segue il listino e non ne porta una.
            CASE WHEN v_offerta.listino_versione_bloccata
                 THEN v_offerta.listino_versione_id END,
            v_offerta.listino_versione_bloccata,
            v_offerta.valore_variazione_globale,
            v_offerta.tipo_variazione_globale,
            v_offerta.validita_dal,
            v_offerta.validita_al,
            v_prov_tipo_id,
            v_prov_id,
            v_prov_uid,
            v_offerta.emittente_fiscale_id,
            v_offerta.generazione_canone,
            v_offerta.mese_partenza_canone,
            COALESCE(v_offerta.meta, '{}'::jsonb)
        )
        RETURNING id INTO v_contratto_id;
    EXCEPTION
        WHEN exclusion_violation THEN
            v_overlap_id := vendite.fn_contratto_sovrapposto(
                v_offerta.billing_account_id,
                v_offerta.istanza_utility_id,
                v_offerta.utility_id,
                c_ambito,
                v_offerta.validita_dal,
                v_offerta.validita_al
            );
            SELECT numero INTO v_overlap_numero
              FROM vendite.contratti WHERE id = v_overlap_id;

            PERFORM script.fn_log_and_raise_error(
                'vendite', 'fn_push_offerta_a_contratto',
                'E_CONTRATTO_OVERLAP_ESISTENTE',
                jsonb_build_object(
                    'offerta_id',           p_offerta_id,
                    'contratto_overlap_id', v_overlap_id,
                    'numero',               v_overlap_numero,
                    'backstop',             true
                ),
                NULL::uuid,
                COALESCE(v_overlap_numero, COALESCE(v_overlap_id::text, '?'))
            );
    END;

    -- Cascata indirizzi (D-1): copia 1:1 gli snapshot dell'offerta
    -- filtrati sui tipi ammessi in ambito CONTRATTI. origine_*
    -- propagati; idempotente (uno-per-tipo).
    INSERT INTO vendite.contratti_indirizzi (
        contratto_id, tipo_indirizzo_id, snapshot,
        origine_indirizzo_id, origine_soggetto_ruolo_id)
    SELECT v_contratto_id, oi.tipo_indirizzo_id, oi.snapshot,
           oi.origine_indirizzo_id, oi.origine_soggetto_ruolo_id
      FROM vendite.offerte_commerciali_indirizzi oi
      JOIN config.tipi_indirizzi_allowed a
        ON a.tipo_indirizzo_id = oi.tipo_indirizzo_id
       AND a.ambito = 'CONTRATTO'
       AND a.attivo IS TRUE
     WHERE oi.offerta_id = p_offerta_id
    ON CONFLICT (contratto_id, tipo_indirizzo_id) DO NOTHING;

    -- Copia eccezioni offerta -> contratti_righe (loop per-eccezione).
    FOR v_eccezione IN
        SELECT *
          FROM vendite.offerte_commerciali_eccezioni
         WHERE offerta_id = p_offerta_id
         ORDER BY id
    LOOP
        INSERT INTO vendite.contratti_righe (
            contratto_id,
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
            prezzo_resolver_context,
            sorgente_tipo_id,
            sorgente_id,
            sorgente_uid,
            sorgente_riga
        )
        VALUES (
            v_contratto_id,
            v_eccezione.articolo_id,
            v_eccezione.tipo_eccezione,
            v_eccezione.tipo_erogazione,
            v_eccezione.fonte_quantita_attesa,
            v_eccezione.periodicita,
            v_eccezione.generazione_canone,
            v_eccezione.prezzo_unitario,
            v_eccezione.quantita,
            v_eccezione.qta_operativa,
            v_eccezione.uom_operativa_id,
            v_eccezione.factor_to_base,
            v_eccezione.ordine,
            v_eccezione.attivo,
            v_eccezione.meta,
            v_eccezione.stato_approvazione_prezzo,
            v_eccezione.pratica_approvazione_prezzo_id,
            v_eccezione.origine_prezzo,
            v_eccezione.listino_versione_id,
            v_eccezione.listino_riga_id,
            v_eccezione.prezzo_resolver_context,
            -- La provenienza: l'offerta e l'eccezione copiata.
            v_prov_tipo_id,
            v_prov_id,
            v_prov_uid,
            v_eccezione.id
        )
        RETURNING id INTO v_riga_id;

        -- Copia componenti dell'eccezione -> contratti_righe_componenti.
        INSERT INTO vendite.contratti_righe_componenti (
            riga_contratto_id,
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
            v_riga_id,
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
            occ.stato_approvazione_prezzo,
            occ.pratica_approvazione_prezzo_id,
            occ.meta,
            occ.ordine,
            occ.attivo
        FROM vendite.offerte_commerciali_eccezioni_componenti occ
        WHERE occ.eccezione_offerta_id = v_eccezione.id;
    END LOOP;

    -- Copia utility offerta -> contratti_utilities (1:1).
    INSERT INTO vendite.contratti_utilities (
        contratto_id,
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
        v_contratto_id,
        ocu.istanza_utility_id,
        ocu.utility_id,
        ocu.istanza_dati_precontrattuali_id,
        ocu.classe_utenza_id,
        ocu.tipo_utenza_id,
        ocu.param_1_num,
        ocu.param_2_txt,
        ocu.meta
    FROM vendite.offerte_commerciali_utilities ocu
    WHERE ocu.offerta_id = p_offerta_id
    ON CONFLICT ON CONSTRAINT uq_contratti_utilities_contratto_id
    DO UPDATE SET
        istanza_utility_id              = EXCLUDED.istanza_utility_id,
        utility_id                      = EXCLUDED.utility_id,
        istanza_dati_precontrattuali_id = EXCLUDED.istanza_dati_precontrattuali_id,
        classe_utenza_id                = EXCLUDED.classe_utenza_id,
        tipo_utenza_id                  = EXCLUDED.tipo_utenza_id,
        param_1_num                     = EXCLUDED.param_1_num,
        param_2_txt                     = EXCLUDED.param_2_txt,
        meta                            = EXCLUDED.meta;

    -- Collegamento pratica (facoltativo).
    IF p_pratica_id IS NOT NULL THEN
        -- Il contratto appena nato, dal BB che scrive: tipo e chiave del
        -- key_selector (E_SORG_CONF se il tipo manca o e' spento).
        INSERT INTO pratiche.pratiche_sorgenti (
            pratica_id,
            sorgente_tipo_id,
            sorgente_id,
            sorgente_uid,
            ruolo_link
        )
        SELECT p_pratica_id,
               c.sorgente_tipo_id,
               c.sorgente_id,
               c.sorgente_uid,
               'COLLEGATO'
          FROM script.fn_sorgente_provenienza('CONTRATTO', v_contratto_id::text) c
        ON CONFLICT ON CONSTRAINT uq_pratiche_sorgenti_pratica_sorgente_ruolo
        DO NOTHING;
    END IF;

    RETURN v_contratto_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_push_offerta_a_contratto(p_offerta_id bigint, p_pratica_id bigint, p_chiudi_contratto_esistente boolean)
IS 'Genera un contratto DRAFT da un''offerta commerciale in uno stato di accettazione. Blocca l''offerta (FOR UPDATE, sotto RLS) prima di cercarne i documenti, come vendite.fn_genera_ordine_da_offerta: i due verbi sulla stessa offerta si mettono in fila. Un''offerta genera al piu'' un documento vivo fra contratto e ordine, letti da vendite.fn_offerta_documenti_vivi (E_OFFERTA_CONTRATTO_GIA_GENERATO, E_OFFERTA_ORDINE_GIA_GENERATO), col bersaglio sul documento gia'' generato, in un array; un documento annullato conserva la provenienza ma non consuma l''offerta. Applica la successione dei contratti (lucchetto di transazione sulla combinazione conto, istanza, utility e ambito, sovrapposizione, instradamento; p_chiudi_contratto_esistente). La testata copia le condizioni dell''offerta, compresa la scelta dei prezzi bloccati (listino_versione_bloccata): se e'' vera porta anche la versione di listino firmata dal cliente, altrimenti listino_versione_id resta NULL e il contratto segue il listino. La testata porta la provenienza: OFFERTA_COMMERCIALE con la chiave dell''offerta da script.fn_sorgente_provenienza (letta una volta per testata e righe). Copia gli indirizzi ammessi per CONTRATTO, le utility, e le eccezioni dell''offerta come righe del contratto, una per eccezione nell''ordine dell''id, coi loro componenti e con le marche di approvazione prezzo 1:1. Ogni riga porta la provenienza: OFFERTA_COMMERCIALE con la chiave dell''offerta da script.fn_sorgente_provenienza, e in sorgente_riga l''eccezione copiata. L''aggancio facoltativo alla pratica (p_pratica_id) scrive il contratto come COLLEGATO in pratiche.pratiche_sorgenti, con la sua chiave testuale: l''id, perche'' il tipo CONTRATTO ha chiave id. Gli indici unici uq_contratti_sorgente_offerta e uq_ordini_v_sorgente_offerta valgono sui soli documenti vivi. SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
