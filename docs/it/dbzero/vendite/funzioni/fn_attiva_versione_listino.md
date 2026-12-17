{% include-markdown "it/dbzero/vendite/manual/fn_attiva_versione_listino.md" %}
# ⚙️ Funzione `fn_attiva_versione_listino`

```sql
CREATE FUNCTION fn_attiva_versione_listino(p_versione_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_attiva_versione_listino(p_versione_id bigint)
 RETURNS TABLE(versione_id bigint, stato_precedente character varying, stato_nuovo character varying, versioni_chiuse integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_attiva      CONSTANT config.stati_doc_listino_versioni.codice_interno%TYPE := 'ATTIVA';
    v_utente      config.user_override_azioni.auth_user_id%TYPE;
    v_stato_da    config.stati_doc_listino_versioni.codice_interno%TYPE;
    v_stato_da_id vendite.listini_versioni.stato_doc_listino_versione_id%TYPE;
    v_stato_a_id  config.stati_doc_listino_versioni.id%TYPE;
    v_prec_id     vendite.listini_versioni.id%TYPE;
    v_fine        vendite.listini_versioni.valido_al%TYPE;
    -- CONTEGGIO delle versioni chiuse.
    v_chiuse      integer := 0;
BEGIN
    -- ==========================================================
    -- Scopo: attivare una versione di listino, chiudendo le
    --   precedenti che si sovrappongono e non sono finite.
    --   'ATTIVA' per codice: questo verbo e' l'unico che la scrive.
    -- ==========================================================
    v_utente := script.fn_utente_di_sessione('vendite.fn_attiva_versione_listino');

    -- 1. Parametro e versione, nel perimetro.
    IF p_versione_id IS NULL OR p_versione_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_attiva_versione_listino',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_versione_id', p_versione_id),
            NULL::uuid, 'vendite.fn_attiva_versione_listino',
            'p_versione_id (obbligatorio, maggiore di zero)');
    END IF;

    -- Prima la riga del listino: due gesti sulle versioni dello stesso
    -- listino passano uno alla volta. Senza, uno riaprirebbe una finita
    -- mentre l'altro attiva la successiva. Fuori perimetro non blocca
    -- niente, e risponde il blocco della versione qui sotto.
    PERFORM 1
       FROM vendite.listini l
      WHERE l.id = (SELECT lv.listino_id
                      FROM vendite.listini_versioni lv
                     WHERE lv.id = p_versione_id
                       AND script.fn_scope_ef_whitelist_via_listino_versione(v_utente, lv.id))
        FOR NO KEY UPDATE;

    -- La riga si blocca da sola, poi si legge lo stato: in una frase sola, dopo
    -- un'attesa, il join cercherebbe ancora lo stato di prima e non troverebbe
    -- piu' la riga («non esiste» al posto del motivo vero).
    PERFORM 1
       FROM vendite.listini_versioni lv
      WHERE lv.id = p_versione_id
        AND script.fn_scope_ef_whitelist_via_listino_versione(v_utente, lv.id)
        FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_attiva_versione_listino',
            'E_VENDITE_LISTINO_VERSIONE_NOT_FOUND',
            -- Frase chiusa: nessun segnaposto, il variadico vuoto e' esplicito.
            jsonb_build_object('id', p_versione_id), NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT lv.stato_doc_listino_versione_id, s.codice_interno
      INTO v_stato_da_id, v_stato_da
      FROM vendite.listini_versioni lv
      JOIN config.stati_doc_listino_versioni s ON s.id = lv.stato_doc_listino_versione_id
     WHERE lv.id = p_versione_id;

    -- 2. Prima riga comune: lo stato che ha gia', l'azione.
    v_stato_a_id := script.fn_doc_stato_id('vendite.listini_versioni'::regclass, c_attiva);
    IF v_stato_a_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_attiva_versione_listino',
            'E_CONFIG_MANCANTE',
            jsonb_build_object('config', 'config.stati_doc_listino_versioni',
                               'codice', c_attiva),
            NULL::uuid, 'stato ATTIVA (config.stati_doc_listino_versioni)');
    END IF;
    PERFORM script.fn_guard_passaggio(v_utente, 'vendite.listini_versioni'::regclass,
                                      v_stato_da_id, v_stato_a_id);

    -- 3. Prima cio' che vieta, prima di toccare le altre versioni.
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', 'vendite.fn_attiva_versione_listino',
        script.fn_check_versione_listino_attivabile(p_versione_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('versione_id', p_versione_id,
                           'stato_da', v_stato_da, 'stato_a', c_attiva));

    -- 4. Le precedenti che si sovrappongono si chiudono il giorno
    --    prima della decorrenza nuova: lo stesso lettore
    --    dell'anteprima. Una alla volta, con la porta aperta
    --    sulla sua versione (il guard per stato).
    FOR v_prec_id, v_fine IN
        SELECT d.versione_id, d.valido_al_dopo
          FROM vendite.fn_versioni_listino_da_chiudere(p_versione_id) d
    LOOP
        PERFORM set_config('zeroerp.listino_versione_fine', v_prec_id::text, true);
        UPDATE vendite.listini_versioni lv
           SET valido_al = v_fine
         WHERE lv.id = v_prec_id;
        v_chiuse := v_chiuse + 1;
    END LOOP;
    PERFORM set_config('zeroerp.listino_versione_fine', '', true);

    -- 5. Lo stato, attraverso la porta.
    PERFORM script.fn_doc_scrivi_stato('vendite.listini_versioni'::regclass,
                                       p_versione_id, v_stato_a_id);

    RETURN QUERY SELECT p_versione_id, v_stato_da, c_attiva, v_chiuse;
END;
$function$

COMMENT ON FUNCTION vendite.fn_attiva_versione_listino(p_versione_id bigint)
IS 'VERBO dell''attivazione di una versione di listino (BOZZA -> ATTIVA), in una transazione: prima la riga del listino (FOR NO KEY UPDATE: i gesti sulle versioni dello stesso listino passano uno alla volta), poi la versione FOR UPDATE, nel perimetro (script.fn_scope_ef_whitelist_via_listino_versione: DEFINER, la RLS non c''e''; fuori perimetro E_VENDITE_LISTINO_VERSIONE_NOT_FOUND); la prima riga comune (script.fn_guard_passaggio: E_DOC_GIA_NELLO_STATO, l''azione attiva_listino della riga del passaggio); prima cio'' che vieta (il primo motivo di script.fn_check_versione_listino_attivabile); poi le versioni precedenti che si sovrappongono e non sono ancora finite prendono valido_al = decorrenza - 1 (vendite.fn_versioni_listino_da_chiudere, lo stesso lettore dell''anteprima), una alla volta con la porta aperta sulla loro versione (GUC transazionale zeroerp.listino_versione_fine = id: la onora vendite.trgfn_listini_versioni_guard_per_stato insieme al proprietario della tabella); infine lo stato dalla scrittura comune (script.fn_doc_scrivi_stato, attraverso la porta). ATTIVA vuol dire «non e'' piu'' una bozza»: se la versione e'' futura, in vigore o finita lo dicono le date. Il codice e'' scritto qui perche'' questo verbo e'' l''unico che lo scrive. Una bozza con la fine gia'' passata si attiva, e nasce finita. Ritorna versione, stati (codice_interno) e quante versioni ha chiuso. Il permesso d''area resta al backend. SECURITY DEFINER con search_path bloccato; EXECUTE solo all''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
