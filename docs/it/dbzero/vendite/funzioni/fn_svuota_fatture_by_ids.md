{% include-markdown "it/dbzero/vendite/manual/fn_svuota_fatture_by_ids.md" %}
# ⚙️ Funzione `fn_svuota_fatture_by_ids`

```sql
CREATE FUNCTION fn_svuota_fatture_by_ids(p_fatture_ids bigint[], p_lock_batch_ids uuid[], p_regola text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_svuota_fatture_by_ids(p_fatture_ids bigint[], p_lock_batch_ids uuid[], p_regola text)
 RETURNS TABLE(deleted_righe integer, updated_attivita integer, riemesse_attivita integer)
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_righe_ids         bigint[];
  v_af_ids            bigint[];
  v_deleted_righe     integer := 0;
  v_updated_attivita  integer := 0;
  v_riemesse_attivita integer := 0;
  v_motivi            jsonb;
  v_non_pronte        integer;
BEGIN
  -- =========================================================
  -- Scopo:
  --   Svuotare un gruppo di fatture e ripristinare per intero
  --   cio' che avevano consumato: attivita_fatturabili
  --   (sblocco), commesse_attivita (ritorno in coda di
  --   emissione), fondi, arrotondamento. La testata NON si
  --   cancella qui.
  --
  -- Regole:
  --   - ⛔ SI RIPRISTINA PRIMA DI CANCELLARE (D-1' del
  --     2026-08-26): il motivo sta nel blocco marcato sotto;
  --   - la porta del reset si accende qui e si spegne prima di
  --     uscire;
  --   - p_regola = PULIZIA: chi chiama cancella poi la testata,
  --     e i satelliti in cascata vanno via con lei;
  --   - p_regola = RECUPERO: la testata resta. Si cancellano
  --     qui anche i satelliti in cascata e si azzerano gli
  --     importi: la fattura torna come appena nata;
  --   - p_regola = CORREZIONE: come RECUPERO, ma la fattura
  --     tiene il suo numero e le note di testata, che nessuna
  --     generazione riscrive. Vuole una correzione aperta.
  -- =========================================================
  IF p_regola IS NULL OR p_regola NOT IN ('PULIZIA', 'RECUPERO', 'CORREZIONE') THEN
    PERFORM script.fn_log_and_raise_error(
      'database', 'vendite.fn_svuota_fatture_by_ids',
      'E_VENDITE_CHIAMATA_NON_VALIDA',
      jsonb_build_object('p_regola', p_regola),
      NULL::uuid,
      'vendite.fn_svuota_fatture_by_ids',
      'la regola, PULIZIA, RECUPERO o CORREZIONE');
  END IF;

  p_fatture_ids    := COALESCE(p_fatture_ids, ARRAY[]::bigint[]);
  p_lock_batch_ids := COALESCE(array_remove(p_lock_batch_ids, NULL), ARRAY[]::uuid[]);

  -- L'uscita anticipata vale solo se non c'e' niente da fare: ne'
  -- fatture, ne' un giro da liberare. Un lotto fermo PRIMA di
  -- generare le righe non ha fatture, ma ha attivita' agganciate.
  IF array_length(p_fatture_ids, 1) IS NULL
     AND array_length(p_lock_batch_ids, 1) IS NULL THEN
    RETURN QUERY SELECT 0, 0, 0;
    RETURN;
  END IF;

  -- ══ GUARD FAIL-LOUD — i legami che fermano ═══════════════════
  -- E' l'unico punto che tutte le porte attraversano: senza, un
  -- legame che non si toglie darebbe una violazione di chiave
  -- esterna grezza (23503) a meta' del lavoro.
  -- Chi ferma lo dice il vocabolario vendite.tipi_legami_fattura
  -- (chi_disfa), letto dalla check della regola: per la pulizia
  -- ferma anche cio' che solo il recupero sa togliere (numero,
  -- plafond, tentativo SDI, PDF).
  -- ⚠️ INVOKER: dentro i verbi DEFINER legge da proprietario, e il
  --   perimetro lo rimette il verbo.
  IF p_regola = 'PULIZIA' THEN
    v_motivi := script.fn_check_fatture_legami_fermano_pulizia(p_fatture_ids);
  ELSIF p_regola = 'CORREZIONE' THEN
    -- I motivi propri della correzione li ha gia' giudicati il verbo,
    -- prima di aprirla: qui resta la rete sui legami.
    v_motivi := script.fn_motivo_fatture_legami_fermano(
      p_fatture_ids, 'RECUPERO', NULL::text[],
      'vendite.fatture.correzione_reason.legami_fermano');
    v_motivi := CASE WHEN v_motivi IS NULL THEN '[]'::jsonb
                     ELSE jsonb_build_array(v_motivi) END;
  ELSE
    v_motivi := script.fn_check_fatture_recuperabili(p_fatture_ids);
  END IF;

  -- Il codice lo porta il motivo: l'helper solleva il primo coi
  -- suoi `valori`; il contesto e' detail, fatture_ids, motivi.
  PERFORM script.fn_raise_primo_motivo_se_presente(
    'vendite', 'fn_svuota_fatture_by_ids', v_motivi,
    p_context_extra => jsonb_build_object(
      'detail',      CASE p_regola
                       WHEN 'PULIZIA' THEN 'Legami che fermano la pulizia: pulizia rifiutata'
                       WHEN 'CORREZIONE' THEN 'Legami che fermano la correzione: svuotamento rifiutato'
                       ELSE 'Legami che fermano il recupero: svuotamento rifiutato'
                     END,
      'fatture_ids', to_jsonb(p_fatture_ids)));

  -- ══ RECUPERO: le fatture arrivano gia' pronte ════════════════
  -- Numero, tentativo SDI e plafond per la regola RECUPERO non
  -- fermano: li toglie la procedura. Qui si pretende che li
  -- abbia gia' tolti, e che la fattura sia in bozza: a porta
  -- aperta il congelamento non protegge, e questo nucleo
  -- svuoterebbe una fattura numerata lasciandole il numero.
  -- ⚠️ Errore TECNICO: non e' una situazione dell'operatore, e'
  --   il verbo che chiama a essere rotto. Il plafond non si
  --   ricontrolla: la sua chiave esterna ferma la DELETE delle
  --   righe.
  IF p_regola = 'RECUPERO' THEN
    SELECT count(*)
      INTO v_non_pronte
      FROM vendite.fatture f
      LEFT JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
     WHERE f.id = ANY (p_fatture_ids)
       AND (f.numero IS NOT NULL
            OR s.iniziale IS NOT TRUE
            OR EXISTS (SELECT 1
                         FROM vendite.fatture_sdi t
                        WHERE t.fattura_id = f.id));

    IF v_non_pronte > 0 THEN
      PERFORM script.fn_log_and_raise_error(
        'database', 'vendite.fn_svuota_fatture_by_ids',
        'E_VENDITE_CHIAMATA_NON_VALIDA',
        jsonb_build_object(
          'detail',      'regola RECUPERO: fatture ancora numerate, con un tentativo SDI o non in bozza',
          'quante',      v_non_pronte,
          'fatture_ids', to_jsonb(p_fatture_ids)),
        NULL::uuid,
        'vendite.fn_svuota_fatture_by_ids',
        'fatture senza numero, senza tentativi SDI e in bozza (regola RECUPERO)');
    END IF;
  END IF;

  -- ══ CORREZIONE: la fattura arriva gia' pronta ════════════════
  -- Tiene il numero e, se e' stata scartata, i tentativi SDI. Si
  -- pretende che sia in bozza e che una correzione sia aperta: e'
  -- quella riga a conservare cio' che qui si cancella.
  -- ⚠️ Errore TECNICO, come per il recupero: e' il verbo a essere rotto.
  IF p_regola = 'CORREZIONE' THEN
    SELECT count(*)
      INTO v_non_pronte
      FROM vendite.fatture f
      LEFT JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
     WHERE f.id = ANY (p_fatture_ids)
       AND (s.iniziale IS NOT TRUE
            OR NOT EXISTS (SELECT 1
                             FROM vendite.correzioni_fatture c
                            WHERE c.fattura_id = f.id
                              AND c.chiusa_il IS NULL));

    IF v_non_pronte > 0 THEN
      PERFORM script.fn_log_and_raise_error(
        'database', 'vendite.fn_svuota_fatture_by_ids',
        'E_VENDITE_CHIAMATA_NON_VALIDA',
        jsonb_build_object(
          'detail',      'regola CORREZIONE: fatture non in bozza o senza una correzione aperta',
          'quante',      v_non_pronte,
          'fatture_ids', to_jsonb(p_fatture_ids)),
        NULL::uuid,
        'vendite.fn_svuota_fatture_by_ids',
        'fatture in bozza e con una correzione aperta (regola CORREZIONE)');
    END IF;
  END IF;

  -- ⭐ LA PORTA DEL RESET: si accende qui e si SPEGNE prima di
  --   uscire. Le funzioni di trigger la leggono da
  --   vendite.fn_porta_reset_lotto_aperta, che chiede anche il
  --   proprietario: si apre solo dentro i verbi DEFINER, mai
  --   all'app. In errore la riporta indietro il rollback.
  PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', 'on', true);

  -- Le fatture si bloccano prima di leggerne il contributo, come fa il
  -- ricalcolo dei totali: fattura, poi ambito. Senza, un ricalcolo in
  -- corso cambierebbe il contributo dopo che lo storno l'ha letto.
  PERFORM 1
     FROM vendite.fatture f
    WHERE f.id = ANY(p_fatture_ids)
    ORDER BY f.id
      FOR UPDATE;

  -- ── Storno dell'arrotondamento, prima di ogni cancellazione ──
  -- In testa perche' legge le fatture INTATTE. UPDATE e non
  -- upsert: se la riga d'ambito non c'e', quella fattura non ha
  -- mai contribuito e non c'e' niente da togliere.
  -- IS NOT DISTINCT FROM sulle due colonne nullable: con `=` le
  -- fatture senza modalita' non troverebbero il proprio ambito.
  WITH storno AS (
    SELECT f.billing_account_id,
           f.utility_id,
           f.tipo_doc_fiscale_id,
           f.emittente_soggetto_ruolo_id,
           f.valuta_id,
           f.termine_pagamento_id,
           f.modalita_pagamento_id,
           SUM(vendite.fn_contributo_arrotondamento(
                 f.arrotondamento_precedente, f.arrotondamento_attuale)) AS quota
      FROM vendite.fatture f
     WHERE f.id = ANY(p_fatture_ids)
       AND vendite.fn_contributo_arrotondamento(
             f.arrotondamento_precedente, f.arrotondamento_attuale) <> 0
     GROUP BY f.billing_account_id, f.utility_id, f.tipo_doc_fiscale_id,
              f.emittente_soggetto_ruolo_id, f.valuta_id,
              f.termine_pagamento_id, f.modalita_pagamento_id
  )
  UPDATE vendite.fatture_arrotondamenti_scope s
     SET saldo_arrotondamento = s.saldo_arrotondamento - st.quota
    FROM storno st
   WHERE s.billing_account_id          = st.billing_account_id
     AND s.utility_id                  = st.utility_id
     AND s.tipo_doc_fiscale_id         = st.tipo_doc_fiscale_id
     AND s.emittente_soggetto_ruolo_id = st.emittente_soggetto_ruolo_id
     AND s.valuta_id                   = st.valuta_id
     AND s.termine_pagamento_id  IS NOT DISTINCT FROM st.termine_pagamento_id
     AND s.modalita_pagamento_id IS NOT DISTINCT FROM st.modalita_pagamento_id;

  PERFORM vendite.fn_reset_fondi_fattura(f_id)
    FROM unnest(p_fatture_ids) AS f_id;

  SELECT array_agg(r.id)
    INTO v_righe_ids
    FROM vendite.fatture_righe r
   WHERE r.fattura_id = ANY(p_fatture_ids);

  IF v_righe_ids IS NULL THEN
    v_righe_ids := ARRAY[]::bigint[];
  END IF;

  -- ══ RIPRISTINO PRIMA DELLA CANCELLAZIONE (D-1', 2026-08-26) ══
  -- ⛔ L'ORDINE E' PORTANTE, non una preferenza di stile. La chiave
  --    dell'attivita' verso la riga non ha azione: a valle, la DELETE
  --    delle righe si fermerebbe su un'attivita' ancora agganciata. E
  --    il predicato qui sotto cerca le attivita' DALLA riga: senza le
  --    righe non ne troverebbe.
  -- ⚠️ CHI AGGIUNGE UN PASSO non lo metta fra questo blocco e i
  --    DELETE.
  -- ⚠️ Il primo ramo prende TUTTE le attivita' dei giri dati: e'
  --    voluto nel reset di un lotto (libera anche quelle
  --    agganciate che non sono mai diventate riga), ed e' il
  --    motivo per cui il reset PER-FATTURA non passa marchi.
  -- ⭐ Il terzo ramo: le attivita' EMESSE dal giro e NON ANCORA
  --    LOCKATE (fra il pull, che scrive `emit_batch_id`, e la
  --    select, che scrive `lock_batch_id`). Un lucchetto ALTRUI
  --    non si tocca; una riga gia' in fattura passa dal secondo
  --    ramo.
  -- ⭐ Il predicato si valuta UNA VOLTA SOLA: l'insieme e' uno
  --    ed e' un array di id.
  SELECT array_agg(af.id)
    INTO v_af_ids
    FROM vendite.attivita_fatturabili af
   WHERE af.lock_batch_id = ANY (p_lock_batch_ids)
      OR af.fattura_riga_id = ANY(v_righe_ids)
      OR (af.emit_batch_id = ANY (p_lock_batch_ids)
          AND af.lock_batch_id IS NULL
          AND af.fattura_riga_id IS NULL);

  IF v_af_ids IS NULL THEN
    v_af_ids := ARRAY[]::bigint[];
  END IF;

  -- «Attivita' liberata» e «commessa_attivita di nuovo
  -- NON_EMESSA» sono UN fatto solo su due livelli: la primitiva
  -- condivisa li scrive insieme.
  SELECT l.updated_attivita, l.riemesse_attivita
    INTO v_updated_attivita, v_riemesse_attivita
    FROM vendite.fn_libera_attivita_fatturabili(v_af_ids) AS l;

  DELETE FROM vendite.note
   WHERE target_tipo = 'FATTURA'
     AND target_riga_id = ANY(v_righe_ids);

  -- ⚠️ Correggendo, le note di testata restano: le scrive l'operatore, e
  --   nessuna generazione le rimetterebbe.
  DELETE FROM vendite.note
   WHERE target_tipo = 'FATTURA'
     AND target_id = ANY(p_fatture_ids)
     AND (p_regola <> 'CORREZIONE' OR anchor_tipo IN ('RIGA', 'KIT'));

  DELETE FROM vendite.fatture_riepiloghi_iva
   WHERE fattura_id = ANY(p_fatture_ids);

  DELETE FROM vendite.fatture_righe
   WHERE fattura_id = ANY(p_fatture_ids);
  GET DIAGNOSTICS v_deleted_righe = ROW_COUNT;

  DELETE FROM vendite.fatture_log
   WHERE fattura_id = ANY(p_fatture_ids);

  -- ══ RECUPERO e CORREZIONE: la testata resta ══════════════════
  -- Cio' che la DELETE della testata porterebbe via in cascata
  -- si cancella qui, e gli importi tornano vuoti come alla
  -- nascita: il passo di bozza ritrova la testata per chiave
  -- (vendite.fn_get_or_create_fattura_header) e la riempie.
  -- ⚠️ I due arrotondamenti in particolare: lo storno dal
  --   saldo d'ambito e' gia' fatto qui sopra, e una seconda
  --   pulizia della stessa testata lo rifarebbe.
  -- ⚠️ Gli atti DOPO le righe: una riga puo' nominare un atto.
  IF p_regola IN ('RECUPERO', 'CORREZIONE') THEN
    DELETE FROM vendite.fatture_scadenze
     WHERE fattura_id = ANY(p_fatture_ids);

    DELETE FROM vendite.fatture_indirizzi
     WHERE fattura_id = ANY(p_fatture_ids);

    DELETE FROM vendite.fatture_atti
     WHERE fattura_id = ANY(p_fatture_ids);

    DELETE FROM vendite.fatture_rettifiche
     WHERE fattura_id = ANY(p_fatture_ids)
        OR rettificata_id = ANY(p_fatture_ids);

    DELETE FROM vendite.fatture_stampa_coda
     WHERE sorgente_id = ANY(p_fatture_ids);

    UPDATE vendite.fatture f
       SET imponibile_tot            = NULL,
           imposta_tot               = NULL,
           bollo_applicato           = NULL,
           bollo_importo             = NULL,
           arrotondamento_precedente = NULL,
           arrotondamento_attuale    = NULL,
           totale_doc                = NULL,
           totale_a_pagare           = NULL,
           minimo                    = FALSE
     WHERE f.id = ANY(p_fatture_ids);
  END IF;

  -- La porta si richiude: dopo lo svuotamento nessuna scrittura la attraversa.
  PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

  RETURN QUERY
  SELECT v_deleted_righe, v_updated_attivita, v_riemesse_attivita;
END;
$function$

COMMENT ON FUNCTION vendite.fn_svuota_fatture_by_ids(p_fatture_ids bigint[], p_lock_batch_ids uuid[], p_regola text)
IS 'Nucleo comune della pulizia e del ritorno in bozza delle fatture: svuota un gruppo di fatture e ripristina per intero cio'' che avevano consumato, senza cancellare la testata. Blocca le fatture, storna dall''ambito di compensazione il loro contributo (vendite.fn_contributo_arrotondamento), resetta i fondi (vendite.fn_reset_fondi_fattura), libera le attivita'' fatturabili e rimette in coda le attivita'' di commessa (vendite.fn_libera_attivita_fatturabili), poi cancella note, riepiloghi IVA, righe e diario. L''ordine e'' portante: il ripristino avviene prima di ogni cancellazione, perche'' la chiave delle attivita'' verso la riga ferma la cancellazione di una riga ancora agganciata. p_lock_batch_ids: i marchi dei giri da liberare per intero (vuoto nel reset di una fattura sola). p_regola sceglie il guard e che cosa resta. PULIZIA: fermano i legami di script.fn_check_fatture_legami_fermano_pulizia; la testata la cancella chi chiama, e i satelliti in cascata vanno via con lei. RECUPERO: fermano i motivi di script.fn_check_fatture_recuperabili; la testata resta, quindi si cancellano qui anche rate, indirizzi, atti, elenco delle rettifiche e coda di stampa, e gli importi della testata tornano vuoti; le fatture devono arrivare senza numero, senza tentativi SDI e in bozza, o E_VENDITE_CHIAMATA_NON_VALIDA. CORREZIONE: come RECUPERO, ma la fattura tiene numero, tentativi SDI partiti e note di testata; deve essere in bozza e avere una correzione aperta in vendite.correzioni_fatture, o E_VENDITE_CHIAMATA_NON_VALIDA, e fermano i legami che fermano il recupero. Il primo motivo si solleva col suo codice, invece del 23503 grezzo sulle chiavi senza azione. La porta del reset (zeroerp.maintenance_reset_lotto_draft) si accende prima del lavoro e si spegne prima di uscire. Ritorna righe cancellate, attivita'' liberate, attivita'' di commessa rimesse in coda. Riservata al proprietario: la chiamano vendite.fn_cleanup_fatture_by_ids (PULIZIA), vendite.fn_riporta_fatture_in_bozza (RECUPERO) e vendite.fn_apri_correzione_fattura (CORREZIONE), dentro verbi SECURITY DEFINER che rimettono perimetro e permesso.';
```

</div>

---
{% include-markdown "signature-core.md" %}
