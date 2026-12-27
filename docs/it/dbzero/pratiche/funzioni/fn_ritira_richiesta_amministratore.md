{% include-markdown "it/dbzero/pratiche/manual/fn_ritira_richiesta_amministratore.md" %}
# ⚙️ Funzione `fn_ritira_richiesta_amministratore`

```sql
CREATE FUNCTION fn_ritira_richiesta_amministratore(p_pratica_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_ritira_richiesta_amministratore(p_pratica_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'pratiche.fn_ritira_richiesta_amministratore';
    v_utente            pratiche.pratiche.richiedente_auth_user_id%TYPE;
    v_codice            pratiche.pratiche.codice%TYPE;
    v_stato_pratica     config.stati_pratiche.codice_interno%TYPE;
    v_stato_descrizione config.stati_pratiche.descrizione%TYPE;
    v_flusso_id         pratiche.flussi.id%TYPE;
    v_stato_flusso      config.stati_flussi_pratiche.codice_interno%TYPE;
BEGIN
    v_utente := script.fn_utente_di_sessione(v_chi);

    -- La pratica, ferma fino alla fine; lo stato si legge dopo il lucchetto.
    PERFORM 1
       FROM pratiche.pratiche p
      WHERE p.id = p_pratica_id
        AND EXISTS (SELECT 1 FROM pratiche.richieste_amministratore r WHERE r.pratica_id = p.id)
        AND p.richiedente_auth_user_id = v_utente
        AND script.fn_scope_ef_via(v_utente, 'pratica', p.id)
        FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PRATICA_NOT_FOUND',
            jsonb_build_object('pratica_id', p_pratica_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT p.codice, sp.codice_interno, sp.descrizione
      INTO v_codice, v_stato_pratica, v_stato_descrizione
      FROM pratiche.pratiche p
      JOIN config.stati_pratiche sp ON sp.id = p.stato_id
     WHERE p.id = p_pratica_id;
    SELECT f.id, sf.codice_interno
      INTO v_flusso_id, v_stato_flusso
      FROM pratiche.flussi f
      JOIN config.stati_flussi_pratiche sf ON sf.id = f.stato_id
     WHERE f.pratica_id = p_pratica_id
     ORDER BY f.id DESC
     LIMIT 1;

    IF v_stato_pratica <> 'APERTA' THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_RICHIESTA_AMMINISTRATORE_NON_APERTA',
            jsonb_build_object('pratica_id', p_pratica_id, 'stato', v_stato_pratica),
            NULL::uuid,
            v_codice, v_stato_descrizione);
    END IF;
    IF v_stato_flusso <> 'DA_ESEGUIRE' THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_RICHIESTA_AMMINISTRATORE_IN_LAVORAZIONE',
            jsonb_build_object('pratica_id', p_pratica_id, 'flusso_id', v_flusso_id,
                               'stato_flusso', v_stato_flusso),
            NULL::uuid,
            v_codice);
    END IF;

    UPDATE pratiche.flussi f
       SET stato_id = (SELECT sf.id FROM config.stati_flussi_pratiche sf
                        WHERE sf.codice_interno = 'ANNULLATO')
     WHERE f.id = v_flusso_id;
    UPDATE pratiche.pratiche p
       SET stato_id = (SELECT sp.id FROM config.stati_pratiche sp
                        WHERE sp.codice_interno = 'ANNULLATA')
     WHERE p.id = p_pratica_id;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_ritira_richiesta_amministratore(p_pratica_id bigint)
IS 'VERBO: chi ha aperto una richiesta all''amministratore la ritira, finche'' il suo step e'' da eseguire, anche se e'' gia'' in carico a qualcuno. Step e pratica diventano ANNULLATO e ANNULLATA. Rifiuti: E_PRATICA_NOT_FOUND se non e'' una richiesta, non e'' sua o e'' fuori dalla sua azienda; E_RICHIESTA_AMMINISTRATORE_NON_APERTA; E_RICHIESTA_AMMINISTRATORE_IN_LAVORAZIONE se lo step e'' gia'' cominciato. SECURITY DEFINER: chi ha chiesto legge la pratica e non la modifica.';
```

</div>

---
{% include-markdown "signature-core.md" %}
