{% include-markdown "it/dbzero/vendite/manual/fn_cambia_stato_lotto.md" %}
# ⚙️ Funzione `fn_cambia_stato_lotto`

```sql
CREATE FUNCTION fn_cambia_stato_lotto(p_lotto_id bigint, p_stato character varying)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_cambia_stato_lotto(p_lotto_id bigint, p_stato character varying)
 RETURNS TABLE(lotto_id bigint, stato_da character varying, stato_a character varying)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente      config.user_override_azioni.auth_user_id%TYPE;
    v_stato_da    config.stati_doc_fiscale.codice_interno%TYPE;
    v_stato_da_id vendite.fatturazione_lotti.stato_doc_fiscale_id%TYPE;
    v_stato_a_id  config.stati_doc_fiscale.id%TYPE;
BEGIN
    -- ==========================================================
    -- Scopo: il verbo dei passaggi manuali dello stato fiscale
    --   di un lotto (modello del documento: prima riga comune,
    --   scrittura comune). La matrice la giudica il guard di
    --   transizione, all'UPDATE.
    -- Ritorna: lotto_id, stato_da, stato_a (codice_interno).
    -- rev 2026-10-27 (20261027-08, brief-modello-documento-
    --   vendita §15): nasce.
    -- ==========================================================
    v_utente := script.fn_utente_di_sessione('vendite.fn_cambia_stato_lotto');

    -- 1. Parametri.
    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_cambia_stato_lotto',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_lotto_id', p_lotto_id),
            NULL::uuid, 'vendite.fn_cambia_stato_lotto',
            'p_lotto_id (obbligatorio, maggiore di zero)');
    END IF;

    -- 2. Il lotto FOR UPDATE, nel perimetro (predicato della
    --    policy: DEFINER). Fuori perimetro come inesistente.
    -- La riga si blocca da sola, poi si legge lo stato: in una frase sola, dopo
    -- un'attesa, il join cercherebbe ancora lo stato di prima e non troverebbe
    -- piu' la riga («non esiste» al posto del motivo vero).
    PERFORM 1
       FROM vendite.fatturazione_lotti l
      WHERE l.id = p_lotto_id
        AND script.fn_scope_ef_whitelist_via_lotto(v_utente, l.id)
        FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_cambia_stato_lotto',
            'E_LOTTO_NON_TROVATO', jsonb_build_object('lotto_id', p_lotto_id),
            NULL::uuid, p_lotto_id::text);
    END IF;

    SELECT l.stato_doc_fiscale_id, s.codice_interno
      INTO v_stato_da_id, v_stato_da
      FROM vendite.fatturazione_lotti l
      JOIN config.stati_doc_fiscale s ON s.id = l.stato_doc_fiscale_id
     WHERE l.id = p_lotto_id;

    -- 3. Lo stato chiesto: il codice di uno stato attivo.
    v_stato_a_id := script.fn_doc_stato_id('vendite.fatturazione_lotti'::regclass, p_stato);
    IF v_stato_a_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_cambia_stato_lotto',
            'E_STATO_WORKFLOW_NON_TROVATO',
            jsonb_build_object('p_nuovo_stato', p_stato),
            NULL::uuid,
            COALESCE(p_stato, 'NULL'));
    END IF;

    -- 4. Prima riga comune: lo stato che ha gia', passaggio di
    --    processo, azione.
    PERFORM script.fn_guard_passaggio(v_utente, 'vendite.fatturazione_lotti'::regclass,
                                      v_stato_da_id, v_stato_a_id);

    -- 5. Lo stato, attraverso la porta. Il guard di transizione
    --    giudica la matrice; la coerenza lotto <-> fatture le
    --    fatture.
    PERFORM script.fn_doc_scrivi_stato('vendite.fatturazione_lotti'::regclass,
                                       p_lotto_id, v_stato_a_id);

    RETURN QUERY SELECT p_lotto_id, v_stato_da, p_stato;
END;
$function$

COMMENT ON FUNCTION vendite.fn_cambia_stato_lotto(p_lotto_id bigint, p_stato character varying)
IS 'VERBO dei passaggi manuali dello stato fiscale di un lotto di fatturazione (modello del documento, brief-modello-documento-vendita §15): riporta in bozza (EMESSA -> DRAFT) e annullo della bozza (DRAFT -> ANNULLATA), chiamato in fondo dalle madri vendite.fn_riporta_lotto_a_draft e vendite.fn_annulla_lotto_da_draft, che fanno la pulizia. Numera (EMESSA -> DEFINITIVA) e'' una riga manuale (il pulsante e il permesso), ma lo stato lo scrive il giro della pipeline con vendite.fn_lotto_proietta_stato_step (P-2). Permesso: dalla riga del passaggio (config.stati_doc_fiscale_transizioni.azione_processo_codename: numera_fatture_lotti su numera e riporta in bozza; nessuna azione sull''annullo della bozza) con script.fn_guard_passaggio, prima di ogni scrittura (lo stato che il lotto ha gia'': E_DOC_GIA_NELLO_STATO; un passaggio di processo chiesto a mano: E_DOC_PASSAGGIO_DI_PROCESSO). SECURITY DEFINER con search_path bloccato: il lotto si prende FOR UPDATE col predicato della policy nella WHERE (script.fn_scope_ef_whitelist_via_lotto; fuori perimetro E_LOTTO_NON_TROVATO, no-leak). Lo stato chiesto per codice_interno (script.fn_doc_stato_id; nessuno stato attivo: E_STATO_WORKFLOW_NON_TROVATO). Lo stato lo scrive script.fn_doc_scrivi_stato attraverso la porta (script.trgfn_doc_stato_solo_dal_verbo); il guard di transizione (vendite.trgfn_fatturazione_lotti_guard_stato) giudica la matrice e il fermo, la coerenza lotto <-> fatture (vendite.trgfn_lotto_fatture_guard_stato_coerente) le fatture: chiamato senza la pulizia della madre, un passaggio con le fatture avanti e'' rifiutato. Ritorna lotto_id, stato_da, stato_a (codice_interno). EXECUTE solo all''applicazione. Brief: brief-modello-documento-vendita §15 (M-1, M-3, F-2, Q-F1, Q-F2, Tid 2026-10-24/27).';
```

</div>

---
{% include-markdown "signature-core.md" %}
