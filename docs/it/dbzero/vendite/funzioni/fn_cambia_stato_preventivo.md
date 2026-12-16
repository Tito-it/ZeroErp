{% include-markdown "it/dbzero/vendite/manual/fn_cambia_stato_preventivo.md" %}
# ⚙️ Funzione `fn_cambia_stato_preventivo`

```sql
CREATE FUNCTION fn_cambia_stato_preventivo(p_preventivo_id bigint, p_stato character varying)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_cambia_stato_preventivo(p_preventivo_id bigint, p_stato character varying)
 RETURNS TABLE(preventivo_id bigint, stato_precedente character varying, stato_nuovo character varying)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente      config.user_override_azioni.auth_user_id%TYPE;
    v_stato_da    config.stati_doc_preventivi.codice_interno%TYPE;
    v_stato_da_id vendite.preventivi.stato_doc_preventivo_id%TYPE;
    v_stato_a_id  config.stati_doc_preventivi.id%TYPE;
BEGIN
    -- ==========================================================
    -- Scopo: il verbo di ogni cambio di stato manuale di un
    --   preventivo (modello del documento: prima riga comune,
    --   scrittura comune). Matrice, condizioni dell'emissione,
    --   prezzi all'accettazione, annullabilita' e legami li
    --   giudicano i guard della tabella, all'UPDATE.
    -- Ritorna: preventivo_id, stato_precedente, stato_nuovo
    --   (codice_interno).
    -- ==========================================================
    v_utente := script.fn_utente_di_sessione('vendite.fn_cambia_stato_preventivo');

    -- 1. Parametri.
    IF p_preventivo_id IS NULL OR p_preventivo_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_cambia_stato_preventivo',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object('param', 'p_preventivo_id', 'value', p_preventivo_id),
            NULL::uuid,
            'p_preventivo_id = ' || COALESCE(p_preventivo_id::text, 'NULL'));
    END IF;

    -- 2. La testata FOR UPDATE, nel perimetro (predicato della
    --    policy: DEFINER). Fuori perimetro come inesistente.
    -- La riga si blocca da sola, poi si legge lo stato: in una frase sola, dopo
    -- un'attesa, il join cercherebbe ancora lo stato di prima e non troverebbe
    -- piu' la riga («non esiste» al posto del motivo vero).
    PERFORM 1
       FROM vendite.preventivi p
      WHERE p.id = p_preventivo_id
        AND script.fn_scope_ef_whitelist_via_preventivo(v_utente, p.id)
        FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_cambia_stato_preventivo',
            'E_PREV_NOT_FOUND', jsonb_build_object('id', p_preventivo_id), NULL::uuid,
            p_preventivo_id::text);
    END IF;

    SELECT p.stato_doc_preventivo_id, s.codice_interno
      INTO v_stato_da_id, v_stato_da
      FROM vendite.preventivi p
      JOIN config.stati_doc_preventivi s ON s.id = p.stato_doc_preventivo_id
     WHERE p.id = p_preventivo_id;

    -- 3. Lo stato chiesto: il codice di uno stato attivo.
    v_stato_a_id := script.fn_doc_stato_id('vendite.preventivi'::regclass, p_stato);
    IF v_stato_a_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_cambia_stato_preventivo',
            'E_STATO_WORKFLOW_NON_TROVATO',
            jsonb_build_object('codice', p_stato),
            NULL::uuid,
            COALESCE(p_stato, 'NULL'));
    END IF;

    -- 4. Prima riga comune: passaggio di processo, azione.
    PERFORM script.fn_guard_passaggio(v_utente, 'vendite.preventivi'::regclass,
                                      v_stato_da_id, v_stato_a_id);

    -- 5. Lo stato, attraverso la porta. I guard della tabella
    --    giudicano matrice, righe e condizioni dell'emissione
    --    (rev 2026-10-25, 20261025-50: le righe nel guard di
    --    transizione), prezzi all'accettazione, annullabilita' e
    --    legami.
    PERFORM script.fn_doc_scrivi_stato('vendite.preventivi'::regclass,
                                       p_preventivo_id, v_stato_a_id);

    RETURN QUERY SELECT p_preventivo_id, v_stato_da, p_stato;
END;
$function$

COMMENT ON FUNCTION vendite.fn_cambia_stato_preventivo(p_preventivo_id bigint, p_stato character varying)
IS 'VERBO di ogni cambio di stato manuale di un preventivo (modello del documento, brief-modello-documento-vendita §8). Permesso: dalla riga del passaggio (config.transizioni_stati_preventivi.azione_processo_codename: emetti_preventivo su DRAFT -> EMESSO, EMESSO -> ANNULLATO e ACCETTATO -> ANNULLATO) con script.fn_guard_passaggio, prima di ogni scrittura; un passaggio di processo (ACCETTATO <-> EVASO della proiezione dello smistamento, EMESSO -> SCADUTO) chiesto qui: E_DOC_PASSAGGIO_DI_PROCESSO; gli altri passaggi al permesso sul documento, che controlla il backend. SECURITY DEFINER con search_path bloccato: la testata si prende FOR UPDATE col predicato della policy nella WHERE (script.fn_scope_ef_whitelist_via_preventivo; fuori perimetro E_PREV_NOT_FOUND, no-leak). Lo stato chiesto per codice_interno (script.fn_doc_stato_id; nessuno stato attivo: E_STATO_WORKFLOW_NON_TROVATO). Lo stato lo scrive script.fn_doc_scrivi_stato attraverso la porta (script.trgfn_doc_stato_solo_dal_verbo), e i guard della tabella giudicano il resto: matrice (E_PREV_TRANSIZIONE_NON_AMMESSA), righe e condizioni dell''emissione (vendite.trgfn_preventivi_guard_transizione), prezzi all''accettazione, annullabilita'' e legami. Ritorna preventivo_id, stato_precedente, stato_nuovo (codice_interno). rev 2026-10-25 (20261025-42): il verbo comune; firma (id, stato) senza p_user (user_update lo scrive il trigger di audit); ritirate dal corpo le copie della matrice e dell''annullabilita''. Storia precedente: analisi-hardcoded-codice §3a #1 (2026-06-28), solo presenza righe (2026-07-16), brief-db-vie-uscita-operatore (2026-08-04/05), brief-db-be-terzo-lato-presidio-codici §11.2 (2026-08-06). rev 2026-10-25 (20261025-50): la regola delle righe all''emissione esce dal verbo e sta nel guard di transizione (20261025-49), la sede del passaggio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
