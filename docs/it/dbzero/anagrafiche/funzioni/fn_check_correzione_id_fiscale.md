{% include-markdown "it/dbzero/anagrafiche/manual/fn_check_correzione_id_fiscale.md" %}
# ⚙️ Funzione `fn_check_correzione_id_fiscale`

```sql
CREATE FUNCTION fn_check_correzione_id_fiscale(p_soggetto_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_check_correzione_id_fiscale(p_soggetto_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente   anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_nome     anagrafiche.soggetti.ragione_sociale_completa%TYPE;
    v_valori   jsonb;                    -- i valori comuni dei motivi: nessuna colonna
    v_dettagli jsonb;                    -- il dettaglio comune dei motivi: nessuna colonna
    v_motivi   jsonb := '[]'::jsonb;     -- l'array dei motivi: nessuna colonna
    v_fuori    jsonb := '[]'::jsonb;     -- i motivi sui dati che chi agisce non vede
    v_motivo   jsonb;                    -- un motivo: nessuna colonna
    v_qui      boolean;                  -- c'e' un caso nel perimetro: nessuna colonna
    v_altrove  boolean;                  -- c'e' un caso fuori dal perimetro: nessuna colonna
BEGIN
    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_check_correzione_id_fiscale', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            'anagrafiche.fn_check_correzione_id_fiscale',
            'soggetto mancante');
    END IF;

    SELECT s.ragione_sociale_completa
      INTO v_nome
      FROM anagrafiche.soggetti s
     WHERE s.id = p_soggetto_id;

    IF NOT FOUND THEN
        RETURN v_motivi;   -- soggetto inesistente: decide il chiamante
    END IF;

    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_check_correzione_id_fiscale');

    -- Il SUPER_ADMIN corregge sempre: per lui non c'e' finestra.
    IF coalesce(script.fn_is_super_admin(v_utente), false) THEN
        RETURN v_motivi;
    END IF;

    v_valori   := jsonb_build_array(COALESCE(v_nome::text, p_soggetto_id::text));
    v_dettagli := jsonb_build_object('soggetto_id', p_soggetto_id);

    -- 1. Un documento fiscale porta gia' l'identita' (Q-FI-1). Parla qui se
    --    e' di un'azienda nel perimetro, in coda se e' di un'altra.
    SELECT coalesce(bool_or(x.qui), false), coalesce(bool_or(NOT x.qui), false)
      INTO v_qui, v_altrove
      FROM (SELECT script.fn_scope_ef_via(
                                v_utente, 'soggetto_ruolo', d.emittente_soggetto_ruolo_id) AS qui
              FROM anagrafiche.fn_soggetto_documenti_fiscali_emittenti(p_soggetto_id) d) x;
    IF v_qui OR v_altrove THEN
        v_motivo := jsonb_build_object(
            'codice',     'E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE',
            'reason',     'HA_DOCUMENTO_FISCALE',
            'reason_key', 'anagrafiche.soggetti.correzione_id_fiscale_reason.documento_fiscale',
            'dettaglio',  v_dettagli,
            'valori',     v_valori);
        IF v_qui THEN
            v_motivi := v_motivi || v_motivo;
        END IF;
        IF v_altrove THEN
            v_fuori := v_fuori || script.fn_motivo_fuori_perimetro(v_motivo);
        END IF;
    END IF;

    -- 2. Il soggetto non e' solo dell'azienda di chi agisce (Q-FI-2):
    --    un conto fuori dal perimetro (anche senza azienda), o il
    --    soggetto e' un'azienda fuori dal perimetro. Sempre in coda.
    IF EXISTS (
           SELECT 1
             FROM anagrafiche.fn_aziende_dei_conti_del_soggetto(p_soggetto_id) a
            WHERE NOT script.fn_scope_ef_via(
                                   v_utente, 'soggetto_ruolo', a.emittente_soggetto_ruolo_id))
       OR EXISTS (
           SELECT 1
             FROM anagrafiche.soggetti_ruoli sr
             JOIN anagrafiche.emittenti_fiscali ef ON ef.soggetto_ruolo_id = sr.id
            WHERE sr.soggetto_id = p_soggetto_id
              AND NOT script.fn_scope_ef_via(
                                   v_utente, 'soggetto_ruolo', ef.soggetto_ruolo_id)) THEN
        v_fuori := v_fuori || script.fn_motivo_fuori_perimetro(jsonb_build_object(
            'codice',     'E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA',
            'reason',     'NON_SOLO_DELL_AZIENDA',
            'reason_key', 'anagrafiche.soggetti.correzione_id_fiscale_reason.altra_azienda',
            'dettaglio',  v_dettagli,
            'valori',     v_valori));
    END IF;

    -- 3. Un conto del soggetto e' legato a un conto di un altro
    --    soggetto per identificativo (Q-FI-4). Il soggetto del
    --    conto e' quello della sua istanza, come nel guard dei
    --    conti che giudica il legame. L'azienda e' quella del conto
    --    figlio: padre e figlio sono della stessa.
    SELECT coalesce(bool_or(x.qui), false), coalesce(bool_or(NOT x.qui), false)
      INTO v_qui, v_altrove
      FROM (SELECT script.fn_scope_ef_via(
                                v_utente, 'soggetto_ruolo',
                                script.fn_get_ba_emittente_sr_id_installazione(fi.id)) AS qui
              FROM anagrafiche.billing_account fi
              JOIN anagrafiche.istanze_utilities ifi ON ifi.id = fi.istanza_utility_id
              JOIN anagrafiche.billing_account pa    ON pa.id = fi.parent_account_id
              JOIN anagrafiche.istanze_utilities ipa ON ipa.id = pa.istanza_utility_id
             WHERE p_soggetto_id IN (ifi.soggetto_id, ipa.soggetto_id)
               AND ifi.soggetto_id IS DISTINCT FROM ipa.soggetto_id) x;
    IF v_qui OR v_altrove THEN
        v_motivo := jsonb_build_object(
            'codice',     'E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI',
            'reason',     'CONTI_LEGATI_A_UN_ALTRO_SOGGETTO',
            'reason_key', 'anagrafiche.soggetti.correzione_id_fiscale_reason.gerarchia_conti',
            'dettaglio',  v_dettagli,
            'valori',     v_valori);
        IF v_qui THEN
            v_motivi := v_motivi || v_motivo;
        END IF;
        IF v_altrove THEN
            v_fuori := v_fuori || script.fn_motivo_fuori_perimetro(v_motivo);
        END IF;
    END IF;

    -- 4. In coda i dati che chi agisce non vede: dei motivi generici, uguali
    --    fra loro, ne resta uno.
    FOR v_motivo IN SELECT f.motivo FROM jsonb_array_elements(v_fuori) WITH ORDINALITY AS f(motivo, n) ORDER BY f.n
    LOOP
        IF NOT v_motivi @> jsonb_build_array(v_motivo) THEN
            v_motivi := v_motivi || v_motivo;
        END IF;
    END LOOP;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_check_correzione_id_fiscale(p_soggetto_id uuid)
IS 'Check PURA della finestra di correzione dell''identificativo fiscale (codice fiscale, partita IVA, stato) per l''utente di sessione (script.fn_utente_di_sessione): [] = la finestra è aperta, altrimenti i motivi, prima quelli sui dati nel perimetro dell''utente. E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE (reason HA_DOCUMENTO_FISCALE): un documento fiscale porta già la sua identità (anagrafiche.fn_soggetto_documenti_fiscali_emittenti). E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI (reason CONTI_LEGATI_A_UN_ALTRO_SOGGETTO): un conto del soggetto è padre o figlio di un conto di un altro soggetto (il soggetto dell''istanza), legame che regge solo sull''identificativo uguale. In coda, passati da script.fn_motivo_fuori_perimetro, gli stessi due motivi quando il documento o il conto è di un''azienda fuori dal perimetro, e E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA (reason NON_SOLO_DELL_AZIENDA): un conto del soggetto ha un''azienda fuori dal perimetro, o non ne ha una (anagrafiche.fn_aziende_dei_conti_del_soggetto), oppure il soggetto è un''azienda fuori dal perimetro (script.fn_scope_ef_via, modo soggetto_ruolo). Un operatore legge al loro posto un solo E_MODIFICA_RISERVATA_AMMINISTRATORE; un processo i motivi completi. Un soggetto senza conti che non è un''azienda non è di nessuna azienda. reason_key: anagrafiche.soggetti.correzione_id_fiscale_reason.documento_fiscale, .altra_azienda, .gerarchia_conti. Valori: il nome del soggetto. Il SUPER_ADMIN non ha finestra: []. Il livello TUTTO sul soggetto non sta qui: lo giudica anagrafiche.fn_id_fiscale_bloccato, che legge questa check per il form e per il guard anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile, che ne solleva il primo motivo col campo. Soggetto inesistente: []. Id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. SECURITY DEFINER: conti, fatture e aziende sono sotto RLS.';
```

</div>

---
{% include-markdown "signature-core.md" %}
