{% include-markdown "it/dbzero/anagrafiche/manual/fn_check_decisione_iscrizione.md" %}
# ⚙️ Funzione `fn_check_decisione_iscrizione`

```sql
CREATE FUNCTION fn_check_decisione_iscrizione(p_iscrizione_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_check_decisione_iscrizione(p_iscrizione_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi     text := 'anagrafiche.fn_check_decisione_iscrizione';  -- un nome: nessuna colonna
    v_azienda anagrafiche.iscrizioni.emittente_soggetto_ruolo_id%TYPE;
    v_stato   anagrafiche.iscrizioni.stato%TYPE;
BEGIN
    IF p_iscrizione_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id),
            NULL::uuid,
            v_chi,
            'domanda mancante');
    END IF;

    SELECT i.emittente_soggetto_ruolo_id, i.stato
      INTO v_azienda, v_stato
      FROM anagrafiche.iscrizioni i
     WHERE i.id = p_iscrizione_id;

    IF NOT FOUND THEN
        RETURN '[]'::jsonb;   -- domanda inesistente: decide il chiamante
    END IF;

    -- L'azienda di chi agisce: la stessa che ricevera' il conto.
    IF script.fn_get_ba_nuovo_emittente_sr_id(v_chi) IS DISTINCT FROM v_azienda THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_ISCRIZIONE_ALTRA_AZIENDA',
            'reason',     'ALTRA_AZIENDA',
            'reason_key', 'anagrafiche.iscrizioni.decisione_blocco.altra_azienda',
            'dettaglio',  jsonb_build_object('iscrizione_id', p_iscrizione_id,
                                             'emittente_soggetto_ruolo_id', v_azienda),
            'valori',     jsonb_build_array()));
    END IF;

    -- Lo stato: solo una domanda che aspetta un operatore.
    IF v_stato <> 'RICHIESTA' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_ISCRIZIONE_NON_IN_RICHIESTA',
            'reason',     'NON_IN_RICHIESTA',
            'reason_key', 'anagrafiche.iscrizioni.decisione_blocco.non_in_richiesta',
            'dettaglio',  jsonb_build_object('iscrizione_id', p_iscrizione_id,
                                             'stato', v_stato),
            'valori',     jsonb_build_array()));
    END IF;

    RETURN '[]'::jsonb;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_check_decisione_iscrizione(p_iscrizione_id bigint)
IS 'Check PURA: i motivi per cui l''utente di sessione non puo'' approvare ne'' rifiutare la domanda d''iscrizione; [] = puo''. Motivi, nell''ordine: E_ISCRIZIONE_ALTRA_AZIENDA (reason ALTRA_AZIENDA), la domanda e'' di un''azienda diversa da quella di chi agisce (script.fn_get_ba_nuovo_emittente_sr_id, l''azienda che ricevera'' il conto); E_ISCRIZIONE_NON_IN_RICHIESTA (reason NON_IN_RICHIESTA), la domanda non aspetta un operatore. Senza valori. La chiamano i due verbi, anagrafiche.fn_approva_iscrizione e anagrafiche.fn_rifiuta_iscrizione, che ne sollevano il primo motivo, e la vista di riga anagrafiche.vw_iscrizioni_azioni. Per l''approvazione lo stato letto qui e'' un anticipo: lo giudica sotto il lucchetto della riga la madre anagrafiche.fn_applica_conferma_iscrizione; il rifiuto la chiama dopo il suo lucchetto. Il livello TUTTO sul cliente lo giudicano i verbi (script.fn_guard_livello). Domanda inesistente: []. Id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
