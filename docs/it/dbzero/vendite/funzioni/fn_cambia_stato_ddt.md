{% include-markdown "it/dbzero/vendite/manual/fn_cambia_stato_ddt.md" %}
# ⚙️ Funzione `fn_cambia_stato_ddt`

```sql
CREATE FUNCTION fn_cambia_stato_ddt(p_ddt_id bigint, p_stato character varying)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_cambia_stato_ddt(p_ddt_id bigint, p_stato character varying)
 RETURNS TABLE(movimento_id bigint, prelievo_id bigint, qta numeric)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
-- Scopo: portare una bolla in un nuovo stato e, se il passaggio tocca il
--   registro di una bolla che muove merce, scrivere i movimenti nella
--   stessa transazione. Vedi l'intestazione del changeSet.
-- Ritorna: i movimenti scritti (uscite, entrate o storni); nessuna riga
--   se il passaggio non tocca il registro.
-- rev 2026-10-25 (20261025-16, brief-modello-documento-vendita §7): il
--   permesso dalla riga del passaggio (script.fn_guard_passaggio), lo
--   stato dalla scrittura comune (script.fn_doc_scrivi_stato).
DECLARE
    v_utente       config.user_override_azioni.auth_user_id%TYPE;
    v_ddt          vendite.ddt%ROWTYPE;
    v_da           config.stati_doc_ddt.codice_interno%TYPE;
    v_stato_a_id   config.stati_doc_ddt.id%TYPE;
    v_causale      config.causali_trasporto.causale_magazzino%TYPE;
    v_muove        boolean;
    v_emissione    boolean;
    v_emesso_id    config.stati_doc_ddt.id%TYPE;
    v_annullo      boolean;
    v_consegna_tr  boolean;
    v_sorgente_id  config.sorgenti.id%TYPE;
BEGIN
    v_utente := script.fn_utente_di_sessione('vendite.fn_cambia_stato_ddt');

    -- Guard di parametro: forme che nessuna interfaccia produce.
    IF p_ddt_id IS NULL OR p_ddt_id <= 0 OR p_stato IS NULL OR btrim(p_stato) = '' THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'vendite.fn_cambia_stato_ddt',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'bolla maggiore di zero e stato di destinazione obbligatorio',
                               'p_ddt_id', p_ddt_id, 'p_stato', p_stato),
            NULL::uuid, 'vendite.fn_cambia_stato_ddt',
            'p_ddt_id (obbligatorio, maggiore di zero), p_stato (codice dello stato di destinazione)');
    END IF;

    -- La testata, FOR UPDATE, nel perimetro (predicato della policy: DEFINER).
    SELECT d.* INTO v_ddt
      FROM vendite.ddt d
     WHERE d.id = p_ddt_id
       AND script.fn_scope_ef_via(v_utente, 'ddt', d.id)
       FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'vendite.fn_cambia_stato_ddt',
            'E_DDT_NOT_FOUND', jsonb_build_object('ddt_id', p_ddt_id), NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT s.codice_interno INTO v_da FROM config.stati_doc_ddt s WHERE s.id = v_ddt.stato_doc_ddt_id;
    -- rev 2026-10-25 (20261025-44): codice -> id dal lettore comune.
    -- rev 2026-10-26 (20261026-02): lo stato sconosciuto come i gemelli
    -- (fn_cambia_stato_ordine, fn_cambia_stato_preventivo).
    v_stato_a_id := script.fn_doc_stato_id('vendite.ddt'::regclass, p_stato);
    IF v_stato_a_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'vendite.fn_cambia_stato_ddt',
            'E_STATO_WORKFLOW_NON_TROVATO',
            jsonb_build_object('codice', p_stato),
            NULL::uuid,
            COALESCE(p_stato, 'NULL'));
    END IF;

    -- Il permesso del passaggio, prima di scrivere qualunque cosa: dalla
    -- sua riga della matrice (M-3). Un passaggio di processo chiesto qui
    -- (CONSEGNATO <-> RESO, dei verbi del reso) si ferma qui, e cosi' lo
    -- stato che la bolla ha gia' (rev 2026-10-26, 20261026-01).
    PERFORM script.fn_guard_passaggio(v_utente, 'vendite.ddt'::regclass,
                                      v_ddt.stato_doc_ddt_id, v_stato_a_id);

    v_causale     := vendite.fn_ddt_causale_magazzino(v_ddt);
    v_muove       := vendite.fn_ddt_muove_merce(v_ddt);
    -- rev 2026-10-25 (20261025-44): lo stato di emissione dal
    -- vocabolario, non dal letterale (l'emissione si raggiunge solo
    -- dalla bozza: lo dice la matrice).
    v_emesso_id   := script.fn_stato_emissione_id('vendite.ddt'::regclass);
    v_emissione   := v_stato_a_id = v_emesso_id;
    -- rev 2026-10-25 (20261025-78): lo stato d'annullo dal vocabolario.
    -- Ogni annullo: che cosa c'e' da stornare lo dice il registro, piu' sotto.
    v_annullo     := v_stato_a_id = script.fn_stato_abortito_id('vendite.ddt'::regclass);
    v_consegna_tr := p_stato = 'CONSEGNATO' AND v_causale = 'TRASF_OUT' AND v_muove;

    -- Il permesso dell'operazione di magazzino dentro il passaggio: la
    -- consegna di un trasferimento scrive gli arrivi (T-4 di Tid).
    IF v_consegna_tr THEN
        PERFORM script.fn_guard_azione(v_utente, 'registra_magazzino');
    END IF;

    -- All'emissione di una bolla che muove merce: la conferma che parla,
    -- poi i prelievi automatici, finche' la bolla e' in bozza.
    IF v_emissione AND v_muove THEN
        -- Il magazzino d'arrivo si tiene fermo: da qui i prelievi si congelano
        -- con la sua grana (con o senza ubicazioni), e chi la cambia deve
        -- vedere questa bolla, o passare prima.
        PERFORM 1 FROM magazzino.magazzini m WHERE m.id = v_ddt.magazzino_arrivo_id FOR SHARE;

        PERFORM script.fn_raise_primo_motivo_se_presente(
            'vendite', 'vendite.fn_cambia_stato_ddt',
            script.fn_check_ddt_merce(v_ddt), NULL, NULL::uuid,
            jsonb_build_object('ddt_id', p_ddt_id));

        INSERT INTO vendite.ddt_righe_prelievi (ddt_riga_id, ddt_riga_componente_id, qta)
        SELECT m.ddt_riga_id, m.ddt_riga_componente_id, m.qta
          FROM vendite.fn_ddt_merce_da_movimentare(v_ddt) m
         WHERE m.prelevata = 0
           AND m.automatico;
    END IF;

    -- Lo stato, dalla scrittura comune: la porta si apre per QUESTA bolla,
    -- e i guard di sempre girano.
    PERFORM script.fn_doc_scrivi_stato('vendite.ddt'::regclass, p_ddt_id, v_stato_a_id);

    -- I movimenti.
    IF v_emissione AND v_muove THEN
        RETURN QUERY
            SELECT pd.movimento_id, pd.prelievo_id, pd.qta
              FROM vendite.fn_posta_ddt(p_ddt_id, 'USCITA') pd;
    ELSIF v_consegna_tr THEN
        RETURN QUERY
            SELECT pd.movimento_id, pd.prelievo_id, pd.qta
              FROM vendite.fn_posta_ddt(p_ddt_id, 'ARRIVO') pd;
    ELSIF v_annullo THEN
        -- Lo storno per DOCUMENTO: i movimenti della bolla, tutti (righe NULL).
        -- Decide il REGISTRO: una bolla mai emessa, o che non ha mosso merce,
        -- non ha movimenti e non si scrive niente. «Muove merce» qui non si
        -- chiede: risponde sulla configurazione di OGGI (la causale di
        -- trasporto, l'articolo gestito), che dall'emissione puo' essere
        -- cambiata, e un annullo che non storna lascia la giacenza falsa.
        -- ⛔ Il tipo che manca non e' «niente da stornare»: e' una configurazione
        --    rotta, e un annullo che non storna lascerebbe la giacenza falsa.
        SELECT s.id INTO v_sorgente_id
          FROM config.sorgenti s
         WHERE s.codice_interno = 'DDT_VENDITA';
        IF v_sorgente_id IS NULL THEN
            PERFORM script.fn_log_and_raise_error('vendite', 'vendite.fn_cambia_stato_ddt',
                'E_CONFIG_MANCANTE',
                jsonb_build_object('config', 'config.sorgenti.DDT_VENDITA'),
                NULL::uuid, VARIADIC ARRAY['sorgente DDT_VENDITA (config.sorgenti)']);
        END IF;
        RETURN QUERY
            SELECT st.movimento_id, NULL::bigint, st.qta
              FROM magazzino.fn_storna_movimenti_sorgente(
                       v_sorgente_id, NULL::bigint[], p_sorgente_id => p_ddt_id) st;
    END IF;

    RETURN;
END;
$function$

COMMENT ON FUNCTION vendite.fn_cambia_stato_ddt(p_ddt_id bigint, p_stato character varying)
IS 'VERBO di ogni cambio di stato manuale di una bolla. Il permesso e'' quello della riga del passaggio (config.transizioni_stati_ddt), controllato con script.fn_guard_passaggio prima di ogni scrittura; un passaggio di processo (CONSEGNATO e RESO, dei verbi del reso) chiesto qui e'' E_DOC_PASSAGGIO_DI_PROCESSO, e la consegna di una bolla di trasferimento che muove merce vuole in piu'' registra_magazzino. SECURITY DEFINER con search_path bloccato: la testata si prende FOR UPDATE nel perimetro di chi agisce (E_DDT_NOT_FOUND). Uno stato che il vocabolario non ha, o ha spento, e'' E_STATO_WORKFLOW_NON_TROVATO; quello che la bolla ha gia'' lo rifiuta E_DOC_GIA_NELLO_STATO. Lo stato lo scrive script.fn_doc_scrivi_stato, con la matrice e tutti i guard. All''EMISSIONE di una bolla che muove merce: solleva il primo motivo di script.fn_check_ddt_merce, crea i prelievi automatici e scrive le uscite (vendite.fn_posta_ddt, USCITA). Alla CONSEGNA di un trasferimento: scrive gli arrivi (ARRIVO). All''ANNULLO: storna tutti i movimenti che la bolla ha a registro (magazzino.fn_storna_movimenti_sorgente), da qualunque stato e senza chiedere se oggi la bolla muove merce; nessun movimento, niente da stornare. Un tipo di sorgente DDT_VENDITA assente e'' E_CONFIG_MANCANTE, non uno storno saltato. Una transazione. Ritorna (movimento_id, prelievo_id, qta) per ogni movimento scritto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
