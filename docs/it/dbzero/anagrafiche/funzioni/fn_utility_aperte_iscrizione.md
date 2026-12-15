{% include-markdown "it/dbzero/anagrafiche/manual/fn_utility_aperte_iscrizione.md" %}
# ⚙️ Funzione `fn_utility_aperte_iscrizione`

```sql
CREATE FUNCTION fn_utility_aperte_iscrizione(p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_utility_aperte_iscrizione(p_emittente_soggetto_ruolo_id bigint)
 RETURNS TABLE(utility_id integer, codice character varying, descrizione character varying)
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    IF p_emittente_soggetto_ruolo_id IS NULL OR p_emittente_soggetto_ruolo_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_utility_aperte_iscrizione', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id),
            NULL::uuid,
            'anagrafiche.fn_utility_aperte_iscrizione',
            'azienda mancante');
    END IF;

    RETURN QUERY
    SELECT efu.utility_id, u.codice, u.descrizione
      FROM anagrafiche.emittenti_fiscali_utilities efu
      JOIN config.utilities u ON u.id = efu.utility_id
     WHERE efu.emittente_soggetto_ruolo_id = p_emittente_soggetto_ruolo_id
       AND efu.aperta_iscrizione
     ORDER BY u.descrizione, efu.utility_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_utility_aperte_iscrizione(p_emittente_soggetto_ruolo_id bigint)
IS 'Le utility che un''azienda apre a chi si iscrive da se'' dalle sue porte
(anagrafiche.emittenti_fiscali_utilities.aperta_iscrizione), in ordine di descrizione: nessuna riga vuol
dire iscrizione chiusa, una sola e'' l''utility del conto senza scelta. Nessuna chiede il PDP, per i guard
della riga e dell''utility. Azienda NULL o non positiva: E_SCRIPT_CHIAMATA_NON_VALIDA. Si chiama anche da
una sessione senza utente, dopo script.fn_porta_dell_indirizzo. Resta eseguibile dall''app: la legge il
modulo d''iscrizione della porta per proporre le utility prima che la domanda esista, e la legge
anagrafiche.fn_registra_iscrizione per giudicare la scelta. Gira coi diritti di chi la chiama e non da''
dati di clienti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
