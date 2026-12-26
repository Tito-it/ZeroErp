{% include-markdown "it/dbzero/vendite/manual/fn_riporta_lotto_a_draft.md" %}
# ⚙️ Funzione `fn_riporta_lotto_a_draft`

```sql
CREATE FUNCTION fn_riporta_lotto_a_draft(p_lotto_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_riporta_lotto_a_draft(p_lotto_id bigint)
 RETURNS TABLE(updated_lotti integer, updated_attivita integer, deleted_fatture integer, deleted_righe integer, riemesse_attivita integer, annullati_task_run integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Lo stato del lotto (corse dei task, stato fiscale, stato operativo,
--   riaperto_il, giornale) lo scrive il nucleo comune
--   vendite.fn_lotto_riapri_in_bozza, DOPO la pulizia; il permesso del
--   passaggio si chiede qui, dalla riga della matrice (numera_fatture_lotti).
--   Su un lotto gia' nello stato iniziale non c'e' passaggio: si fa la
--   pulizia e basta.
-- Scopo: rollback di un lotto PRE-FISCALE verso DRAFT — delega la
--        pulizia alla primitiva, azzera lo STATO DI ESECUZIONE del
--        lotto (task_run ad ANNULLATO), lo marca come riaperto e
--        REGISTRA L'ATTO NEL GIORNALE.
--        Il lotto resta vivo e ripartira' dallo step DRAFT.
-- Perimetro (RD-1): si torna indietro per QUALSIASI motivo.
--        MASSIVO **e** GIORNALIERO, su lotti DRAFT o EMESSA.
-- RD-4:  il ripristino delle TABELLE non si scrive qui, e' della
--        primitiva. Qui vive lo stato del LOTTO — stato fiscale,
--        stato operativo, riaperto_il e stato di esecuzione.
-- RD-6:  🔴 i task_run si chiudono ad ANNULLATO, altrimenti
--        fn_resolve_lotto_task_execution_mode li vede COMPLETATO e
--        risponde SKIP: il lotto riaperto rilancia A VUOTO.
-- RD-7 (rev 2026-08-31): 🔴 l'atto entra in vendite.event_log.
--        Prima si leggeva solo DI RIMBALZO dai task_run ANNULLATO.
-- rev 2026-08-04: le precondizioni NON si scrivono piu' qui.
--        Arrivano da script.fn_check_lotto_riportabile_a_draft, la
--        stessa che alimenta enabled/reasons di
--        script.fn_available_actions_lotto.
DECLARE
    v_utente               config.user_override_azioni.auth_user_id%TYPE;
    v_stato_da_id          vendite.fatturazione_lotti.stato_doc_fiscale_id%TYPE;
    v_lock_batch_id        vendite.fatturazione_lotti.lock_batch_id%TYPE;
    v_motivi               jsonb;
    v_fatture_ids          BIGINT[];
    -- id di vendite.fatture: quelle da svuotare e tenere nel lotto
    v_da_conservare        BIGINT[];
    v_updated_lotti        INTEGER := 0;
    v_updated_attivita     INTEGER := 0;
    v_deleted_fatture      INTEGER := 0;
    v_deleted_righe        INTEGER := 0;
    v_riemesse_attivita    INTEGER := 0;
    v_annullati_task_run   INTEGER := 0;
BEGIN
    -- ⭐ rev 2026-11-25 (brief-db-porte-aperte-dalla-sola-guc, giro 1-7): SECURITY DEFINER.
    --   L'ordine e' utente, parametri, lotto nel perimetro, permesso,
    --   motivi. Il permesso dipende dallo stato del lotto (la riga del
    --   passaggio verso lo stato iniziale), quindi prima si legge il lotto: e'
    --   lo stesso ordine di vendite.fn_cambia_stato_lotto.
    v_utente := script.fn_utente_di_sessione('vendite.fn_riporta_lotto_a_draft');

    -- Le GUC che dentro un verbo DEFINER aprirebbero una porta si
    -- spengono all'ingresso: quella del reset del lotto (la riaccende
    -- solo la pulizia, e solo mentre lavora) e quella delle righe
    -- contabili del fondo.
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    -- E quella della procedura di recupero dei numeri: questo verbo non la usa,
    -- e l'app non deve poterla portare accesa dentro un verbo del proprietario.
    PERFORM set_config('zeroerp.recupero_numeri_fatture', '', true);

    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_riporta_lotto_a_draft', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_lotto_id', 'valore', p_lotto_id), NULL::uuid, 'p_lotto_id obbligatorio e > 0');
    END IF;

    -- Il perimetro, una volta, all'ingresso, sul lotto: la regola della
    -- policy di vendite.fatturazione_lotti, rimessa qui perche' il verbo
    -- legge da proprietario. Fuori perimetro il lotto «non c'e'», come un
    -- lotto che non esiste, e prima di dire qualunque cosa sul suo stato.
    IF NOT script.fn_scope_ef_via(v_utente, 'lotto', p_lotto_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_riporta_lotto_a_draft', 'E_LOTTO_NON_TROVATO',
            jsonb_build_object('detail', 'lotto inesistente o fuori perimetro', 'lotto_id', p_lotto_id),
            NULL::uuid, p_lotto_id::text);
    END IF;

    -- ⭐ E sulle sue fatture (D-Y a): il modello non lega la fattura
    -- all'azienda del lotto (nessun vincolo su fatturazione_lotti_fatture),
    -- e la pulizia le cancella tutte. Una sola fuori perimetro e il lotto
    -- «non c'e'»: fail-closed, senza dire che cosa contiene.
    IF EXISTS (SELECT 1
                 FROM vendite.fatturazione_lotti_fatture lf
                WHERE lf.lotto_id = p_lotto_id
                  AND NOT script.fn_scope_ef_via(v_utente, 'fattura', lf.fattura_id)) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_riporta_lotto_a_draft', 'E_LOTTO_NON_TROVATO',
            jsonb_build_object('detail', 'lotto con fatture fuori perimetro', 'lotto_id', p_lotto_id),
            NULL::uuid, p_lotto_id::text);
    END IF;

    -- Il lotto, col lucchetto, e il suo stato: da qui il permesso.
    SELECT l.stato_doc_fiscale_id INTO v_stato_da_id
      FROM vendite.fatturazione_lotti l
     WHERE l.id = p_lotto_id
       FOR UPDATE;

    -- Il permesso che l'endpoint controlla (D-X a): l'azione della riga del
    -- passaggio, o il livello TUTTO sull'area vendite.
    PERFORM vendite.fn_guard_passaggio_lotto(v_utente, v_stato_da_id, script.fn_doc_stato_iniziale_id('vendite.fatturazione_lotti'::regclass));

    -- PRECONDIZIONI — sede unica. Il check verifica anche
    -- l'esistenza del lotto (E_LOTTO_NON_TROVATO) e solleva il
    -- codice del PRIMO motivo; il context porta l'elenco completo.
    -- ⚠️ Fra i motivi c'e' il guard sul NUMERO della fattura, che
    -- e' ridondante rispetto allo stato e va tenuto lo stesso: il
    -- danno sarebbe irreversibile, quindi si guarda il fatto e non
    -- lo stato che dovrebbe implicarlo.
    v_motivi := script.fn_check_lotto_riportabile_a_draft(p_lotto_id);
    -- ⭐ Il primo motivo lo solleva l'helper, con i suoi `valori`: il
    --   contesto resta quello di sempre (le chiavi qui sotto, poi `motivi`).
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', 'fn_riporta_lotto_a_draft', v_motivi,
        p_context_extra => jsonb_build_object('lotto_id', p_lotto_id));

    -- Il marchio del giro: la pulizia libera con lui anche le attivita'
    -- agganciate al lotto che non sono mai diventate riga.
    SELECT fl.lock_batch_id
      INTO v_lock_batch_id
      FROM vendite.fatturazione_lotti fl
     WHERE fl.id = p_lotto_id;

    SELECT array_agg(lf.fattura_id) INTO v_fatture_ids
      FROM vendite.fatturazione_lotti_fatture lf WHERE lf.lotto_id = p_lotto_id;
    IF v_fatture_ids IS NULL THEN v_fatture_ids := ARRAY[]::BIGINT[]; END IF;

    -- Concorrenza (punto E): dopo TUTTE le guard, com'e' convenzione —
    -- una chiamata invalida non deve serializzare gli altri. Forma a
    -- DUE argomenti, entrambi int4 (unico overload a due esistente):
    -- la chiave passa da hashtext e non da un cast, che esploderebbe
    -- oltre i 2 miliardi.
    PERFORM pg_advisory_xact_lock(
        hashtext('vendite.fn_riporta_lotto_a_draft'),
        hashtext(p_lotto_id::text)
    );

    -- ⭐ Le fatture recuperate con soli PDF superati non si cancellano. Il
    --   lotto resta vivo, quindi restano dove sono, vuote, come dopo il
    --   recupero: la rigenerazione le ritrova e le riempie, e quella che non
    --   ritrova esce quando il lotto lascia la bozza
    --   (vendite.fn_lotto_proietta_stato_step).
    v_da_conservare := vendite.fn_fatture_da_conservare(v_fatture_ids);

    -- Pulizia: tutta della primitiva (RD-4). Il lock_batch_id SI passa,
    -- perche' e' un reset GLOBALE del lotto — e' il per-fattura che deve
    -- passare NULL (C-22).
    SELECT c.deleted_fatture, c.deleted_righe, c.updated_attivita, c.riemesse_attivita
      INTO v_deleted_fatture, v_deleted_righe, v_updated_attivita, v_riemesse_attivita
      FROM vendite.fn_cleanup_fatture_conservando(v_fatture_ids, v_lock_batch_id, v_da_conservare) AS c;

    -- Lo stato del LOTTO: corse dei task ad ANNULLATO (RD-6), stato fiscale
    -- iniziale, stato operativo APERTO, riaperto_il e l'atto nel giornale
    -- (RD-7). E' il nucleo comune vendite.fn_lotto_riapri_in_bozza, lo stesso
    -- della procedura di recupero dei numeri: le ragioni di ogni passo stanno li'.
    -- ⚠️ Lo stato lo scrive la scrittura comune, dopo la pulizia; il permesso
    --   del passaggio e' gia' stato chiesto sopra (fn_guard_passaggio_lotto).
    -- ⭐ Il payload porta i numeri della pulizia, e sono la ragione della riga:
    --   «riaperto» da solo e' deducibile dalle corse ANNULLATO, «riaperto, e ha
    --   cancellato N fatture e M righe» no.
    SELECT r.updated_lotti, r.annullati_task_run
      INTO v_updated_lotti, v_annullati_task_run
      FROM vendite.fn_lotto_riapri_in_bozza(
               p_lotto_id,
               'ritorno_a_draft',
               'LOTTO_RIAPERTO',
               jsonb_build_object(
                   'deleted_fatture',   v_deleted_fatture,
                   'deleted_righe',     v_deleted_righe,
                   'updated_attivita',  v_updated_attivita,
                   'riemesse_attivita', v_riemesse_attivita,
                   'fatture_svuotate',  cardinality(v_da_conservare))) AS r;

    RETURN QUERY SELECT v_updated_lotti, v_updated_attivita, v_deleted_fatture,
                        v_deleted_righe, v_riemesse_attivita, v_annullati_task_run;
END;
$function$

COMMENT ON FUNCTION vendite.fn_riporta_lotto_a_draft(p_lotto_id bigint)
IS 'Verbo SECURITY DEFINER: riporta in bozza un lotto PRE-FISCALE (DRAFT o EMESSA), MASSIVO o GIORNALIERO, per qualsiasi motivo. Legge il lotto nel perimetro, e con lui tutte le sue fatture (fuori: E_LOTTO_NON_TROVATO, come un lotto che non esiste), poi chiede il permesso del passaggio verso lo stato iniziale con vendite.fn_guard_passaggio_lotto (l''azione della riga della matrice, o il livello TUTTO sull''area vendite: lo stesso controllo dell''endpoint). Sul lotto gia'' in bozza non c''e'' passaggio: conta il livello sull''area e si fa la sola pulizia. Spegne all''ingresso le GUC delle porte (reset del lotto, righe contabili del fondo, procedura di recupero dei numeri). Le precondizioni arrivano da script.fn_check_lotto_riportabile_a_draft, la stessa che alimenta enabled e reasons di script.fn_available_actions_lotto: pulsante e funzione non possono divergere. Rifiuta se una sola fattura e'' gia'' numerata (E_LOTTO_FATTURE_NUMERATE): i numeri li libera solo vendite.fn_recupera_numeri_fatture. Delega la pulizia delle tabelle a vendite.fn_cleanup_fatture_conservando, col marchio del giro: le fatture si cancellano, tranne quelle di vendite.fn_fatture_da_conservare (liberate da un recupero dei numeri, con soli PDF superati), che restano nel lotto, vuote, e la rigenerazione le riempie; e lo stato del lotto al nucleo comune vendite.fn_lotto_riapri_in_bozza: corse dei task chiuse ad ANNULLATO, stato fiscale iniziale, stato_operativo APERTO, riaperto_il, e l''atto LOTTO_RIAPERTO in vendite.event_log (severity WARN) con lo stato di partenza e i contatori della pulizia. Il pg_advisory_xact_lock resta dopo le validazioni: una chiamata invalida non serializza gli altri. Ritorna lotti aggiornati, attivita'' liberate, fatture cancellate (le svuotate non contano; il loro numero e'' nel giornale, fatture_svuotate) e righe cancellate, attivita'' di commessa rimesse in coda, corse annullate. Sorella di vendite.fn_annulla_lotto_da_draft, che invece chiude il lotto portandolo ad ANNULLATA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
