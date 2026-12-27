{% include-markdown "it/dbzero/pratiche/manual/fn_chiudi_richiesta_amministratore.md" %}
# ⚙️ Funzione `fn_chiudi_richiesta_amministratore`

```sql
CREATE FUNCTION fn_chiudi_richiesta_amministratore(p_pratica_id bigint, p_esito character varying, p_risposta text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_chiudi_richiesta_amministratore(p_pratica_id bigint, p_esito character varying, p_risposta text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'pratiche.fn_chiudi_richiesta_amministratore';
    v_utente            pratiche.pratiche.richiedente_auth_user_id%TYPE;
    v_codice            pratiche.pratiche.codice%TYPE;
    v_stato_pratica     config.stati_pratiche.codice_interno%TYPE;
    v_stato_descrizione config.stati_pratiche.descrizione%TYPE;
    v_flusso_id         pratiche.flussi.id%TYPE;
    v_stato_flusso      config.stati_flussi_pratiche.codice_interno%TYPE;
    v_risorsa_id        pratiche.flussi.risorsa_umana_id%TYPE;
    v_assegnatario_id   pratiche.flussi.risorsa_umana_id%TYPE;
BEGIN
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_super_admin(v_utente);

    IF (p_esito IN ('ESEGUITA', 'SBLOCCATA', 'RIFIUTATA')) IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('campo', 'esito', 'esito', p_esito),
            NULL::uuid,
            'l''esito della richiesta: eseguita, sbloccata o rifiutata');
    END IF;
    IF nullif(btrim(p_risposta), '') IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_VALORE_MANCANTE',
            jsonb_build_object('campo', 'risposta'),
            NULL::uuid,
            'la risposta');
    END IF;

    -- La pratica, ferma fino alla fine; lo stato si legge dopo il lucchetto.
    PERFORM 1
       FROM pratiche.pratiche p
      WHERE p.id = p_pratica_id
        AND EXISTS (SELECT 1 FROM pratiche.richieste_amministratore r WHERE r.pratica_id = p.id)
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
    SELECT f.id, sf.codice_interno, f.risorsa_umana_id
      INTO v_flusso_id, v_stato_flusso, v_assegnatario_id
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

    -- Una richiesta di nessuno diventa di chi la chiude.
    IF v_assegnatario_id IS NULL THEN
        SELECT ru.id
          INTO v_risorsa_id
          FROM anagrafiche.identita_digitali idg
          JOIN anagrafiche.risorse_umane ru ON ru.soggetto_ruolo_id = idg.soggetto_ruolo_id
         WHERE idg.auth_user_id = v_utente
           AND idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo
           AND idg.attivo
           AND ru.attivo
         ORDER BY idg.id
         LIMIT 1;
        UPDATE pratiche.flussi f
           SET risorsa_umana_id = v_risorsa_id
         WHERE f.id = v_flusso_id;
    END IF;

    -- Lo step passa da IN_CORSO: la matrice non ha il passaggio diretto.
    IF v_stato_flusso <> 'IN_CORSO' THEN
        UPDATE pratiche.flussi f
           SET stato_id = (SELECT sf.id FROM config.stati_flussi_pratiche sf
                            WHERE sf.codice_interno = 'IN_CORSO')
         WHERE f.id = v_flusso_id;
    END IF;
    UPDATE pratiche.flussi f
       SET stato_id = (SELECT sf.id FROM config.stati_flussi_pratiche sf
                        WHERE sf.codice_interno = 'COMPLETATO'),
           esito = p_esito,
           note_esito = btrim(p_risposta)
     WHERE f.id = v_flusso_id;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_chiudi_richiesta_amministratore(p_pratica_id bigint, p_esito character varying, p_risposta text)
IS 'VERBO: un SUPER_ADMIN chiude una richiesta all''amministratore. p_esito: ESEGUITA (la modifica e'' fatta), SBLOCCATA (chi ha chiesto puo'' riprovare) o RIFIUTATA. p_risposta: obbligatoria, la legge chi ha chiesto. Scrive esito e risposta sullo step, che si completa, e la pratica si chiude da se''. Lo puo'' fare qualunque SUPER_ADMIN, anche se la richiesta e'' in carico a un altro, compreso chi non e'' piu'' SUPER_ADMIN; se non e'' di nessuno, l''assegnatario diventa chi chiude. Rifiuti, nell''ordine: E_PERMESSO_NEGATO; E_PARAMETRO_INVALIDO (campo esito); E_VALORE_MANCANTE (campo risposta); E_PRATICA_NOT_FOUND se non e'' una richiesta o e'' fuori dall''azienda scelta; E_RICHIESTA_AMMINISTRATORE_NON_APERTA. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
