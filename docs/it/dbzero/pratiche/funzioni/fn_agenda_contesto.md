{% include-markdown "it/dbzero/pratiche/manual/fn_agenda_contesto.md" %}
# ⚙️ Funzione `fn_agenda_contesto`

```sql
CREATE FUNCTION fn_agenda_contesto(p_vista text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_agenda_contesto(p_vista text DEFAULT 'PERSONALE'::text)
 RETURNS TABLE(auth_user_id integer, risorsa_umana_id bigint, di_reparto boolean, legge_attivita boolean, oggi date, giorni_presto integer, giorni_prossima integer)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
DECLARE
    v_chi CONSTANT text := 'pratiche.fn_agenda_contesto';
    v_utente    anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_emittente anagrafiche.emittenti_fiscali.id%TYPE;
    v_presto    integer;
    v_prossima  integer;
BEGIN
    -- Scopo: cio' che l'agenda deve sapere di chi guarda, una volta per
    --   lettura: chi e', che cosa puo' leggere, che giorno e', le soglie.
    -- L'utente si legge dalla sessione, mai da un parametro.
    v_utente := script.fn_utente_di_sessione(v_chi);
    IF v_utente IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PERMESSO_NEGATO',
            jsonb_build_object('senza_utente', true),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF (p_vista IN ('PERSONALE', 'REPARTO')) IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('campo', 'vista', 'vista', p_vista),
            NULL::uuid,
            'la vista dell''agenda: personale o del reparto');
    END IF;
    IF p_vista = 'REPARTO' THEN
        PERFORM script.fn_guard_azione(v_utente, 'vedi_agenda_reparto');
    END IF;

    -- Le soglie sono dell'azienda di chi agisce, una coppia per lettura: in
    --   «tutti gli emittenti» il livello dell'azienda si salta.
    v_emittente := script.fn_resolve_emittente_for_user(v_utente);
    v_presto    := script.fn_get_parameter_full('AGENDA_SCADENZA_PRESTO_GG', v_emittente, v_utente)::integer;
    v_prossima  := script.fn_get_parameter_full('AGENDA_SCADENZA_PROSSIMA_GG', v_emittente, v_utente)::integer;

    RETURN QUERY
    SELECT v_utente,
           script.fn_get_risorsa_umana_id_for_user(v_utente),
           p_vista = 'REPARTO',
           -- Lo stesso oggetto e lo stesso livello che il backend chiede per aprire
           --   una pratica: una voce che non si puo' aprire non si propone.
           script.fn_livello_arriva_al_minimo(
               script.fn_resolve_livello_oggetto(v_utente, 'pratiche', 'pratica', 'pratiche'),
               'LETTURA'::config.livello_accesso),
           script.fn_data_operativa(),
           v_presto,
           -- Una seconda soglia sotto la prima lascia vuota la sua fascia.
           greatest(v_prossima, v_presto);
END;
$function$

COMMENT ON FUNCTION pratiche.fn_agenda_contesto(p_vista text)
IS 'Cio'' che l''agenda sa di chi guarda, una riga per lettura: l''utente della sessione, la sua risorsa umana (NULL se non ne ha una), se la vista e'' quella del reparto, se puo'' leggere le pratiche (livello LETTURA sull''oggetto pratiche.pratica), la data operativa e le due soglie delle fasce. Le soglie sono i parametri AGENDA_SCADENZA_PRESTO_GG e AGENDA_SCADENZA_PROSSIMA_GG, col valore dell''azienda di chi agisce (script.fn_resolve_emittente_for_user), una coppia per tutta la lettura; senza un''azienda vale il default. Una seconda soglia sotto la prima vale quanto la prima. p_vista: PERSONALE o REPARTO, altrimenti E_PARAMETRO_INVALIDO. REPARTO chiede l''azione di processo vedi_agenda_reparto: senza, E_PERMESSO_NEGATO. Senza utente di sessione: E_PERMESSO_NEGATO. La leggono pratiche.fn_agenda_voci, pratiche.fn_agenda_conteggi e pratiche.fn_agenda_eventi. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
