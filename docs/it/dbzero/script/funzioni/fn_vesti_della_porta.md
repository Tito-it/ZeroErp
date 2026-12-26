{% include-markdown "it/dbzero/script/manual/fn_vesti_della_porta.md" %}
# ⚙️ Funzione `fn_vesti_della_porta`

```sql
CREATE FUNCTION fn_vesti_della_porta(p_auth_user_id integer, p_indirizzo text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_vesti_della_porta(p_auth_user_id integer, p_indirizzo text)
 RETURNS TABLE(identita_id bigint, ruolo_applicativo config.ruolo_applicativo, soggetto_ruolo_id bigint, emittente_soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    v_azienda anagrafiche.emittenti_fiscali_porte.emittente_soggetto_ruolo_id%TYPE;
BEGIN
    -- La porta da cui arriva la richiesta: la regola sta in un posto solo.
    SELECT pd.emittente_soggetto_ruolo_id
      INTO v_azienda
      FROM script.fn_porta_dell_indirizzo(p_indirizzo) pd;
    IF v_azienda IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'script.fn_vesti_della_porta', 'E_PORTA_NON_TROVATA',
            jsonb_build_object('indirizzo', p_indirizzo),
            NULL::uuid,
            coalesce(p_indirizzo, ''));
    END IF;

    RETURN QUERY
    SELECT idg.id,
           idg.ruolo_applicativo,
           idg.soggetto_ruolo_id,
           idg.emittente_soggetto_ruolo_id
      FROM anagrafiche.identita_digitali idg
     WHERE idg.auth_user_id = p_auth_user_id
       AND (   (idg.ruolo_applicativo = 'CLIENTE'::config.ruolo_applicativo
                AND idg.emittente_soggetto_ruolo_id = v_azienda)
            -- E-6: il fornitore non ha un'azienda, la porta lo apre ovunque.
            OR idg.ruolo_applicativo = 'FORNITORE_PORTALE'::config.ruolo_applicativo)
       AND script.fn_veste_utilizzabile(idg.id)
     ORDER BY idg.ruolo_applicativo, idg.id;
END;
$function$

COMMENT ON FUNCTION script.fn_vesti_della_porta(p_auth_user_id integer, p_indirizzo text)
IS 'Le vesti che una porta apre a una credenziale, utilizzabili oggi (script.fn_veste_utilizzabile): le vesti CLIENTE sull''azienda della porta (script.fn_porta_dell_indirizzo) e le vesti FORNITORE_PORTALE, che non hanno un''azienda e la porta apre ovunque. L''operatore e l''API non entrano da una porta. Il login le offre e controlla con questa funzione la veste scelta; il backend non le filtra da se''. Porta sconosciuta, spenta o indirizzo senza forma: E_PORTA_NON_TROVATA. Credenziale NULL o senza vesti: nessuna riga. SECURITY DEFINER: chi entra non ha ancora una veste, e le vesti sotto la row level security non gli si mostrerebbero.';
```

</div>

---
{% include-markdown "signature-core.md" %}
