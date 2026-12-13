{% include-markdown "it/dbzero/anagrafiche/manual/fn_crea_soggetto_da_iscrizione.md" %}
# ⚙️ Funzione `fn_crea_soggetto_da_iscrizione`

```sql
CREATE FUNCTION fn_crea_soggetto_da_iscrizione(p_iscrizione_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_crea_soggetto_da_iscrizione(p_iscrizione_id bigint)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_isc  anagrafiche.iscrizioni%ROWTYPE;
    v_tipo config.tipi_soggetto_dettaglio.tipo_soggetto_id%TYPE;
    v_iso2 config.stati.codice_iso2%TYPE;
    v_soggetto anagrafiche.soggetti.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Creare il soggetto dichiarato dalla domanda
    --   p_iscrizione_id, dalle porte di creazione: pf per una
    --   natura PF, pg per le altre; poi i suoi indirizzi.
    --   Ritorna il soggetto.
    --
    -- Regole:
    --   - domanda che non c'e': E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - il resto lo dicono le porte e i guard dei soggetti,
    --     con i loro codici e il loro campo.
    -- =========================================================
    SELECT i.*
      INTO v_isc
      FROM anagrafiche.iscrizioni i
     WHERE i.id = p_iscrizione_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_soggetto_da_iscrizione',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id),
            NULL::uuid,
            'anagrafiche.fn_crea_soggetto_da_iscrizione',
            'domanda d''iscrizione inesistente');
    END IF;

    SELECT tsd.tipo_soggetto_id
      INTO v_tipo
      FROM config.tipi_soggetto_dettaglio tsd
     WHERE tsd.id = v_isc.tipo_soggetto_dettaglio_id;

    SELECT st.codice_iso2
      INTO v_iso2
      FROM config.stati st
     WHERE st.id = v_isc.stato_id;

    IF v_tipo = 'PF' THEN
        v_soggetto := anagrafiche.fn_crea_soggetto_pf(
            p_cognome                    := v_isc.cognome,
            p_nome                       := v_isc.nome,
            p_codice_fiscale             := v_isc.codice_fiscale,
            p_email                      := v_isc.email,
            p_data_nascita               := v_isc.data_nascita,
            p_sesso                      := v_isc.sesso,
            p_stato_iso2                 := v_iso2,
            p_comune_nascita_id          := v_isc.comune_nascita_id,
            p_tipo_soggetto_dettaglio_id := v_isc.tipo_soggetto_dettaglio_id,
            p_partita_iva                := v_isc.partita_iva,
            p_forma_giuridica_id         := v_isc.forma_giuridica_id,
            p_id_prov_iscri_rea          := v_isc.provincia_rea_id,
            p_iscrizione_rea             := v_isc.iscrizione_rea,
            p_capitale_sociale           := v_isc.capitale_sociale,
            p_socio_unico                := v_isc.socio_unico,
            p_liquidazione               := v_isc.liquidazione,
            p_destinatario_fe            := v_isc.destinatario_fe,
            p_pec_fatturazione           := v_isc.pec_fatturazione,
            p_codice_sdi                 := v_isc.codice_sdi,
            p_data_costituzione          := v_isc.data_costituzione);
    ELSE
        v_soggetto := anagrafiche.fn_crea_soggetto_pg(
        p_ragione_sociale            := v_isc.ragione_sociale,
        p_tipo_soggetto_dettaglio_id := v_isc.tipo_soggetto_dettaglio_id,
        p_email                      := v_isc.email,
        p_codice_fiscale             := v_isc.codice_fiscale,
        p_partita_iva                := v_isc.partita_iva,
        p_stato_iso2                 := v_iso2,
        p_forma_giuridica_id         := v_isc.forma_giuridica_id,
        p_id_prov_iscri_rea          := v_isc.provincia_rea_id,
        p_iscrizione_rea             := v_isc.iscrizione_rea,
        p_capitale_sociale           := v_isc.capitale_sociale,
        p_socio_unico                := v_isc.socio_unico,
        p_liquidazione               := v_isc.liquidazione,
        p_destinatario_fe            := v_isc.destinatario_fe,
        p_pec_fatturazione           := v_isc.pec_fatturazione,
        p_codice_sdi                 := v_isc.codice_sdi,
        p_data_costituzione          := v_isc.data_costituzione,
        p_nominativo_contatto        := v_isc.referente);
    END IF;

    -- Gli indirizzi della domanda (Q-L8-10), coi tipi obbligatori della
    -- natura copiati dal primo, come li scrive il backend.
    PERFORM anagrafiche.fn_crea_indirizzi_soggetto(v_soggetto, v_isc.indirizzi, true);

    RETURN v_soggetto;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_soggetto_da_iscrizione(p_iscrizione_id bigint)
IS 'Crea il soggetto dichiarato da una domanda d''iscrizione passando dalle porte di creazione: anagrafiche.fn_crea_soggetto_pf per una natura PF (privato, ditta individuale), anagrafiche.fn_crea_soggetto_pg per le altre, col referente come nominativo del contatto. Il contatto nasce con l''email della domanda; lo stato passa per il suo codice ISO2. Poi gli indirizzi della domanda (anagrafiche.fn_crea_indirizzi_soggetto, coi tipi obbligatori copiati dal primo). I controlli sono quelli delle porte, delle madri degli indirizzi e dei guard dei soggetti, con i loro codici. Non accende «da verificare»: lo fa chi conferma. La chiamano la domanda (fn_registra_iscrizione, in una prova annullata) e la conferma (fn_applica_conferma_iscrizione). Interna: l''app non la esegue.';
```

</div>

---
{% include-markdown "signature-core.md" %}
