{% include-markdown "it/dbzero/vendite/manual/fn_genera_ordine_da_offerta.md" %}
# ⚙️ Funzione `fn_genera_ordine_da_offerta`

```sql
CREATE FUNCTION fn_genera_ordine_da_offerta(p_offerta_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_genera_ordine_da_offerta(p_offerta_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
-- rev 2026-11-06 (brief-db-sorgente-documento-e-riga giro T.3): la testata scrive
--   la provenienza (sorgente_*), letta una volta per testata e righe.
-- rev 2026-10-24 (20261024-19, brief-modello-documento-vendita N-1/P-2):
--   lo stato iniziale non si scrive piu' qui: lo mette il trigger della
--   nascita (script.trgfn_doc_stato_iniziale), letto dal vocabolario.
-- =========================================================
-- VERBO (brief-db-offerta-emissione-ed-erogazione §I.2, I-D2 di Tid,
--   2026-10-21): genera un ordine DRAFT da un'offerta ACCETTATA, in UNA
--   transazione. Gemello di vendite.fn_push_offerta_a_contratto: fino a
--   oggi lo orchestrava il backend in Python
--   (ordini_service.crea_ordine_da_offerta), che si ritira e chiama questo.
--
-- I passi, nell'ordine del Python che sostituisce:
--   1. l'offerta, bloccata FOR UPDATE: due «genera» concorrenti (o un
--      genera e un push) si mettono in fila, e il secondo vede il primo
--      fra i documenti vivi;
--   2. lo stato: solo ACCETTATA (E_ORD_ORIGINE_NON_CONVERTIBILE);
--   3. i documenti VIVI nati dall'offerta (vendite.fn_offerta_documenti_vivi,
--      la sede del push e della capability): un ordine vivo
--      (E_ORD_OFFERTA_GIA_CONVERTITA) o un contratto vivo
--      (E_OFFERTA_CONTRATTO_GIA_GENERATO), col bersaglio;
--   4. le righe: il primo motivo di script.fn_check_righe_offerta_in_ordine,
--      lo stesso che spegne «Genera ordine» nella capability — prima di
--      scrivere. Il guard delle righe d'ordine resta la rete;
--   5. la testata: cliente, emittente, valuta dall'offerta; la provenienza
--      (OFFERTA_COMMERCIALE, id) nella stessa INSERT. Data, utility, ruolo
--      e numero li scrivono default e trigger dell'ordine;
--   6. l'indirizzo di default dall'anagrafica del cliente
--      (vendite.fn_doc_indirizzo_default), come per ogni ordine nuovo;
--   7. le righe espanse (vendite.fn_offerta_righe_espanse), una per una nel
--      loro ordine, coi prezzi NEGOZIATI: il non composito col suo prezzo;
--      il composito a 0, perche' il prezzo del padre lo ricalcola il DB dai
--      componenti, che nascono da vendite.fn_ordine_riga_componenti_init
--      coi prezzi dell'offerta come override. Riga e componenti portano la
--      provenienza del prezzo che l'espansione da' loro: la riga la copia,
--      il componente la passa come override-oggetto (vendite.fn_componente_override).
--
-- ⚠️ Override a zero: fn_ordine_riga_componenti_init rifiuta un override
--   0 su un componente obbligatorio. Come faceva il Python, un componente
--   negoziato a 0 non va negli override e ricade sul resolver.
-- =========================================================
DECLARE
    v_offerta       vendite.offerte_commerciali%ROWTYPE;
    v_stato_cod     config.stati_doc_offerte.codice_interno%TYPE;
    v_accettazione  config.stati_doc_offerte.accettazione%TYPE;
    v_ordine_id     vendite.ordini.id%TYPE;
    v_ordine_data   vendite.ordini.data%TYPE;
    v_emittente_fiscale_id vendite.ordini.emittente_fiscale_id%TYPE;
    v_emittente_sr_id      anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE;
    v_riga_id       vendite.ordini_righe.id%TYPE;
    -- Le eccezioni dell'offerta e le righe d'ordine nate da loro, nello stesso
    -- ordine: le coppie della copia delle note di riga (la riga del solo
    -- listino non ha eccezione, e non ha note di riga).
    v_righe_eccezione vendite.offerte_commerciali_eccezioni.id%TYPE[] := '{}';
    v_righe_ordine    vendite.ordini_righe.id%TYPE[]                  := '{}';
    v_prov_tipo_id   vendite.ordini_righe.sorgente_tipo_id%TYPE;
    v_prov_id        vendite.ordini_righe.sorgente_id%TYPE;
    v_prov_uid       vendite.ordini_righe.sorgente_uid%TYPE;
    -- Nudi DICHIARATI: l'array {tipo, id} dei documenti vivi e gli
    -- override dei componenti sono frammenti jsonb composti; v_riga e' una
    -- riga di vendite.fn_offerta_righe_espanse con la sua posizione.
    v_bersagli      jsonb;
    v_overrides     jsonb;
    v_riga          record;
BEGIN
    IF p_offerta_id IS NULL OR p_offerta_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_genera_ordine_da_offerta',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object('param', 'p_offerta_id', 'value', p_offerta_id),
            NULL::uuid,
            'p_offerta_id = ' || COALESCE(p_offerta_id::text, 'NULL'));
    END IF;

    -- 1. L'offerta, in fila (sotto RLS: un'offerta che non si vede non c'e').
    SELECT * INTO v_offerta
      FROM vendite.offerte_commerciali
     WHERE id = p_offerta_id
       FOR UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_genera_ordine_da_offerta',
            'E_OFFERTA_NON_TROVATA',
            jsonb_build_object('offerta_id', p_offerta_id),
            NULL::uuid,
            p_offerta_id::text);
    END IF;

    -- 2. Solo dallo stato di accettazione, dal vocabolario
    --    (rev 2026-10-31 (20261031-18, brief-modello-documento-vendita §17)).
    SELECT codice_interno, accettazione INTO v_stato_cod, v_accettazione
      FROM config.stati_doc_offerte
     WHERE id = v_offerta.stato_doc_offerta_id;

    IF v_accettazione IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_genera_ordine_da_offerta',
            'E_ORD_ORIGINE_NON_CONVERTIBILE',
            jsonb_build_object('offerta_id',     p_offerta_id,
                               'stato_corrente', COALESCE(v_stato_cod, 'NULL')),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 3. Gia' trasformata? Solo i documenti VIVI. Il bersaglio e' il
    --    documento che blocca la strada, non l'offerta (come nel push).
    SELECT jsonb_agg(jsonb_build_object('tipo', d.tipo, 'id', d.documento_id::text)
                     ORDER BY d.documento_id)
      INTO v_bersagli
      FROM vendite.fn_offerta_documenti_vivi(p_offerta_id) AS d
     WHERE d.tipo = 'ORDINE_VENDITA';

    IF v_bersagli IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_genera_ordine_da_offerta',
            'E_ORD_OFFERTA_GIA_CONVERTITA',
            jsonb_build_object('offerta_id', p_offerta_id,
                               'bersaglio',  v_bersagli),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT jsonb_agg(jsonb_build_object('tipo', d.tipo, 'id', d.documento_id::text)
                     ORDER BY d.documento_id)
      INTO v_bersagli
      FROM vendite.fn_offerta_documenti_vivi(p_offerta_id) AS d
     WHERE d.tipo = 'CONTRATTO';

    IF v_bersagli IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_genera_ordine_da_offerta',
            'E_OFFERTA_CONTRATTO_GIA_GENERATO',
            jsonb_build_object('offerta_id', p_offerta_id,
                               'bersaglio',  v_bersagli),
            NULL::uuid,
            COALESCE(v_offerta.codice, p_offerta_id::text));
    END IF;

    -- 4. Le righe, prima di scrivere: lo stesso motivo della capability.
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', 'fn_genera_ordine_da_offerta',
        script.fn_check_righe_offerta_in_ordine(p_offerta_id),
        'articolo_id',
        NULL::uuid,
        jsonb_build_object('offerta_id', p_offerta_id,
                           'codice',     v_offerta.codice));

    -- 5. La testata, con la provenienza: il tipo e la chiave dell'offerta, per il
    --    key_selector del tipo (script.fn_sorgente_provenienza), letti una volta per
    --    la testata e per le righe.
    --    Lo stato non si scrive: DRAFT lo mette trg_ordini_a05_stato_iniziale_ins.
    SELECT p.sorgente_tipo_id, p.sorgente_id, p.sorgente_uid
      INTO v_prov_tipo_id, v_prov_id, v_prov_uid
      FROM script.fn_sorgente_provenienza('OFFERTA_COMMERCIALE', p_offerta_id::text) p;

    INSERT INTO vendite.ordini (
        billing_account_id,
        emittente_fiscale_id,
        valuta_id,
        sorgente_tipo_id,
        sorgente_id,
        sorgente_uid)
    VALUES (
        v_offerta.billing_account_id,
        v_offerta.emittente_fiscale_id,
        v_offerta.valuta_id,
        v_prov_tipo_id,
        v_prov_id,
        v_prov_uid)
    RETURNING id, data, emittente_fiscale_id
         INTO v_ordine_id, v_ordine_data, v_emittente_fiscale_id;

    -- 6. L'indirizzo di default dall'anagrafica del cliente.
    PERFORM vendite.fn_doc_indirizzo_default('ORDINE_VENDITA', v_ordine_id);

    -- 7. Le righe espanse. L'emittente dei componenti e' il soggetto-ruolo
    --    dell'emittente fiscale dell'ordine (non la sua PK), la data quella
    --    dell'ordine.
    SELECT ef.soggetto_ruolo_id INTO v_emittente_sr_id
      FROM anagrafiche.emittenti_fiscali ef
     WHERE ef.id = v_emittente_fiscale_id;

    FOR v_riga IN
        -- Le colonne per nome, nell'ordine dell'espansione: la posizione
        -- sull'ordine la assegna il database in coda
        -- (script.trgfn_righe_default_posizione_descrizione).
        SELECT r.*
          FROM vendite.fn_offerta_righe_espanse(p_offerta_id) WITH ORDINALITY AS r
         ORDER BY r.ordinality
    LOOP
        -- La provenienza del prezzo la dice l'espansione (dal listino dell'offerta,
        -- dall'eccezione; nessuna sul kit, che la scrive COMPONENTI la somma).
        INSERT INTO vendite.ordini_righe (
            ordine_id, articolo_id, descrizione,
            quantita, qta_operativa, uom_operativa_id, factor_to_base,
            prezzo_unitario, sconto_percentuale, iva_id,
            origine_prezzo, listino_versione_id, listino_riga_id, prezzo_resolver_context,
            sorgente_tipo_id, sorgente_id, sorgente_uid, sorgente_riga)
        VALUES (
            v_ordine_id, v_riga.articolo_id, v_riga.descrizione,
            v_riga.quantita, v_riga.qta_operativa, v_riga.uom_operativa_id, v_riga.factor_to_base,
            CASE WHEN v_riga.is_composito THEN 0 ELSE v_riga.prezzo_unitario END,
            v_riga.sconto_percentuale, v_riga.iva_id,
            v_riga.origine_prezzo, v_riga.listino_versione_id, v_riga.listino_riga_id,
            v_riga.prezzo_resolver_context,
            -- La provenienza: l'offerta e l'eccezione da cui la riga viene
            -- (NULL per la riga del solo listino: la provenienza e' l'offerta).
            v_prov_tipo_id, v_prov_id, v_prov_uid, v_riga.eccezione_id)
        RETURNING id INTO v_riga_id;

        IF v_riga.eccezione_id IS NOT NULL THEN
            v_righe_eccezione := v_righe_eccezione || v_riga.eccezione_id;
            v_righe_ordine    := v_righe_ordine    || v_riga_id;
        END IF;

        IF v_riga.is_composito IS TRUE THEN
            -- L'override e' l'elemento intero: prezzo e provenienza
            -- (vendite.fn_componente_override legge le sue chiavi).
            SELECT jsonb_object_agg(c ->> 'componente_id', c)
              INTO v_overrides
              FROM jsonb_array_elements(
                       CASE WHEN jsonb_typeof(v_riga.componenti) = 'array'
                            THEN v_riga.componenti ELSE '[]'::jsonb END) AS c
             WHERE c ->> 'componente_id' IS NOT NULL
               AND c ->> 'prezzo' IS NOT NULL
               AND (c ->> 'prezzo')::numeric <> 0;

            PERFORM vendite.fn_ordine_riga_componenti_init(
                v_riga_id, v_emittente_sr_id, v_ordine_data, v_overrides);
        END IF;
    END LOOP;

    -- Le note di riga dell'eccezione sulla riga dell'ordine che ne nasce, col
    -- loro flag di stampa (D-RD-14): il building block delle note di riga.
    PERFORM script.fn_note_righe_copia(
        p_note                 => 'vendite.note'::regclass,
        p_tipo_origine         => 'OFFERTA_COMMERCIALE',
        p_righe_origine        => v_righe_eccezione,
        p_tipo_destinazione    => 'ORDINE_VENDITA',
        p_testata_destinazione => v_ordine_id,
        p_righe_destinazione   => v_righe_ordine,
        p_una_volta            => false);

    RETURN v_ordine_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_genera_ordine_da_offerta(p_offerta_id bigint)
IS 'Genera un ordine DRAFT da un''offerta in uno stato di accettazione, in una transazione, e ne restituisce l''id. Gemello di vendite.fn_push_offerta_a_contratto. Passi: l''offerta FOR UPDATE, sotto RLS (assente: E_OFFERTA_NON_TROVATA); solo da uno stato di accettazione del vocabolario (E_ORD_ORIGINE_NON_CONVERTIBILE); i documenti vivi da vendite.fn_offerta_documenti_vivi, un ordine (E_ORD_OFFERTA_GIA_CONVERTITA) o un contratto (E_OFFERTA_CONTRATTO_GIA_GENERATO), col bersaglio nel contesto; il primo motivo di script.fn_check_righe_offerta_in_ordine (E_DOC_RIGA_NON_AMMESSA), lo stesso della capability, prima di scrivere; la testata con cliente, emittente e valuta dell''offerta e la provenienza nella stessa INSERT: OFFERTA_COMMERCIALE con la chiave dell''offerta da script.fn_sorgente_provenienza (letta una volta per testata e righe); l''indirizzo di default (vendite.fn_doc_indirizzo_default); le righe di vendite.fn_offerta_righe_espanse nel loro ordine (la posizione sull''ordine la assegna il database in coda), coi prezzi negoziati e la provenienza del prezzo che l''espansione da'' loro (origine, versione e riga di listino, contesto), ognuna con la sua provenienza documentale: OFFERTA_COMMERCIALE con la chiave dell''offerta da script.fn_sorgente_provenienza, e in sorgente_riga l''eccezione da cui viene, NULL per la riga del solo listino. Il composito nasce a 0 e prende il prezzo dai componenti, che crea vendite.fn_ordine_riga_componenti_init coi prezzi dell''offerta come override, ciascuno con la sua provenienza (esclusi quelli a 0, che la init rifiuta). Le note di riga dell''eccezione passano sulla riga dell''ordine che ne nasce, col loro flag di stampa (script.fn_note_righe_copia); la riga del solo listino non ne ha. SECURITY INVOKER: sotto RLS e coi guard dell''ordine, come se scrivesse l''operatore. L''unicita'' la tiene uq_ordini_v_sorgente_offerta, sulla provenienza.';
```

</div>

---
{% include-markdown "signature-core.md" %}
