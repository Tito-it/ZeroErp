{% include-markdown "it/dbzero/script/manual/fn_check_ba_cambio_emittente.md" %}
# ⚙️ Funzione `fn_check_ba_cambio_emittente`

```sql
CREATE FUNCTION fn_check_ba_cambio_emittente(p_billing_account_id bigint, p_emittente_sr_prima bigint, p_emittente_sr_dopo bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_ba_cambio_emittente(p_billing_account_id bigint, p_emittente_sr_prima bigint, p_emittente_sr_dopo bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_motivi    jsonb := '[]'::jsonb;
    v_codice_ba anagrafiche.billing_account.codice%TYPE;
    v_codice_ef anagrafiche.emittenti_fiscali.codice%TYPE;
    v_storia    jsonb;
    v_elenco    text;
    v_totale    bigint;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Elencare i motivi che impediscono di cambiare l'azienda
    --   sul collegamento di un billing account
    --   (anagrafiche.emittenti_fiscali_billing_account).
    --   Funzione PURA (fn_check_*): nessun raise, nessuna
    --   scrittura. Consumatore: la madre
    --   anagrafiche.fn_guard_ba_cambio_emittente, che solleva il
    --   primo motivo.
    --
    -- Ritorna: [] se ammesso; altrimenti array ORDINATO di
    --   {codice, reason, dettaglio, valori}.
    -- ⚠️ L'ordine e' il contratto: la madre solleva il PRIMO.
    -- ⚠️ Niente reason_key: la check non ha una lettura per riga
    --   (la scheda «Billing account» e' in consultazione), e la
    --   reason_key e' l'indirizzo del tooltip di quella riga.
    --
    -- ⭐ La storia e' «qualunque documento del billing account»,
    --   derivata da vendite.famiglie_documento: la frase dice
    --   QUALE specie blocca, perche' con cinque famiglie
    --   nominarne due manderebbe a cercare fatture a un cliente
    --   bloccato da un DDT.
    -- =========================================================

    -- 1) Senza billing account non c'e' storia da contare.
    --    E' la riga del gestore globale: la madre non la chiede
    --    mai (trgfn_efba_guard_storia_emittente la salta), e che
    --    quella riga non si tolga lo dicono
    --    anagrafiche.trgfn_emittenti_fiscali_default_guard e il
    --    blocco della cancellazione del collegamento.
    IF p_billing_account_id IS NULL THEN
        RETURN v_motivi;
    END IF;

    -- 2) ⛔ LA META' DEL PREDICATO CHE SI DIMENTICA.
    --    Se l'azienda non cambia DAVVERO non c'e' niente da
    --    presidiare: nessun documento si sposta.
    IF p_emittente_sr_prima IS NOT DISTINCT FROM p_emittente_sr_dopo THEN
        RETURN v_motivi;
    END IF;

    -- 3) ⭐ IL PERCORSO FELICE COSTA UN `EXISTS`: si esce al
    --    PRIMO documento trovato, e i conteggi non si pagano.
    IF NOT anagrafiche.fn_ba_ha_storia_emittente(p_billing_account_id) THEN
        RETURN v_motivi;
    END IF;

    -- ── Da qui in giu' si e' gia' deciso di rifiutare: il
    --    prezzo dei conteggi si paga per comporre la frase.
    SELECT ba.codice INTO v_codice_ba
      FROM anagrafiche.billing_account ba
     WHERE ba.id = p_billing_account_id;

    -- ⭐ L'azienda si nomina per CODICE: il canale VARIADIC
    --    compone la frase che legge una PERSONA.
    SELECT ef.codice INTO v_codice_ef
      FROM anagrafiche.emittenti_fiscali ef
     WHERE ef.soggetto_ruolo_id = p_emittente_sr_prima;

    -- ⚠️ WITH ORDINALITY e non un ORDER BY sul codice: l'ordine
    --    e' quello del CATALOGO (la fattura per prima), e senza
    --    ordinalita' l'ordine di un string_agg su una function
    --    scan non e' garantito — la stessa frase cambierebbe di
    --    corsa in corsa.
    -- ⭐ Le parole dell'elenco sono le descrizioni del catalogo,
    --    non etichette ricopiate qui: una famiglia in piu' domani
    --    cambia la frase da se'.
    SELECT jsonb_agg(jsonb_build_object(
               'famiglia',    s.famiglia_documento,
               'descrizione', s.famiglia_descrizione,
               'n',           s.n_documenti) ORDER BY s.ord),
           string_agg(s.famiglia_descrizione || ': ' || s.n_documenti::text,
                      ', ' ORDER BY s.ord),
           sum(s.n_documenti)
      INTO v_storia, v_elenco, v_totale
      FROM anagrafiche.fn_get_storia_emittente_ba(p_billing_account_id)
           WITH ORDINALITY AS s(famiglia_documento, famiglia_descrizione,
                                n_documenti, ord);

    v_motivi := v_motivi || jsonb_build_object(
        'codice',     'E_BA_EMITTENTE_CON_STORIA',
        'reason',     'BA_CON_STORIA',
        'dettaglio',  jsonb_build_object(
                          'billing_account_id', p_billing_account_id,
                          'codice',             v_codice_ba,
                          'storia',             COALESCE(v_storia, '[]'::jsonb),
                          'n_documenti',        COALESCE(v_totale, 0),
                          'emittente_sr_prima', p_emittente_sr_prima,
                          'emittente_sr_dopo',  p_emittente_sr_dopo),
        'valori',     jsonb_build_array(
                          COALESCE(v_codice_ba, p_billing_account_id::text),
                          COALESCE(v_codice_ef, p_emittente_sr_prima::text),
                          COALESCE(v_elenco, '')));

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_ba_cambio_emittente(p_billing_account_id bigint, p_emittente_sr_prima bigint, p_emittente_sr_dopo bigint)
IS 'Pure check: i motivi che impediscono di cambiare l''azienda sul collegamento di un billing account (anagrafiche.emittenti_fiscali_billing_account). [] = ammesso; altrimenti un array ordinato di {codice, reason, dettaglio, valori}; non solleva. Il motivo e'' la storia: il billing account ha documenti, di qualunque famiglia attiva e in qualunque stato, anche in bozza (anagrafiche.fn_ba_ha_storia_emittente): E_BA_EMITTENTE_CON_STORIA, coi valori cliente, azienda ed elenco dei documenti per famiglia (anagrafiche.fn_get_storia_emittente_ba, nell''ordine del catalogo), e nel dettaglio la storia e il totale. Azienda prima e dopo uguali: nessun motivo. Senza billing account (la riga del gestore globale): nessun motivo, perche'' la storia e'' quella di un billing account; che quella riga non si tolga lo dicono anagrafiche.trgfn_emittenti_fiscali_default_guard e il blocco della cancellazione del collegamento. La chiama anagrafiche.fn_guard_ba_cambio_emittente, che solleva il primo motivo. Non ha una lettura per riga, e per questo i motivi non portano una reason_key. SECURITY DEFINER: la storia si conta su tabelle con la RLS.';
```

</div>

---
{% include-markdown "signature-core.md" %}
