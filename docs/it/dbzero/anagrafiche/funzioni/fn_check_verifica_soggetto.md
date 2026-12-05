# ⚙️ Funzione `fn_check_verifica_soggetto`

```sql
CREATE FUNCTION fn_check_verifica_soggetto(p_soggetto_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_check_verifica_soggetto(p_soggetto_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente  anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_cliente anagrafiche.soggetti.ragione_sociale_completa%TYPE;
    v_ha_conto boolean;  -- esito di EXISTS, nessuna colonna
BEGIN
    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_check_verifica_soggetto', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            'anagrafiche.fn_check_verifica_soggetto',
            'soggetto mancante');
    END IF;

    SELECT s.ragione_sociale_completa
      INTO v_cliente
      FROM anagrafiche.soggetti s
     WHERE s.id = p_soggetto_id;

    IF NOT FOUND THEN
        RETURN '[]'::jsonb;   -- soggetto inesistente: decide il chiamante
    END IF;

    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_check_verifica_soggetto');

    -- Un conto del soggetto, di qualunque suo ruolo, il cui
    --   emittente sta nel perimetro dell'utente. NULL vale no.
    SELECT EXISTS (
        SELECT 1
          FROM anagrafiche.soggetti_ruoli sr
          JOIN anagrafiche.billing_account ba ON ba.soggetto_ruolo_id = sr.id
          JOIN anagrafiche.emittenti_fiscali_billing_account efba ON efba.billing_account_id = ba.id
         WHERE sr.soggetto_id = p_soggetto_id
           AND coalesce(script.fn_scope_ef_whitelist_via_sr(
                            v_utente, efba.emittente_soggetto_ruolo_id), false))
      INTO v_ha_conto;

    IF v_ha_conto THEN
        RETURN '[]'::jsonb;
    END IF;

    RETURN jsonb_build_array(jsonb_build_object(
        'codice',     'E_SOGGETTO_VERIFICA_FUORI_AZIENDA',
        'reason',     'SENZA_CONTO_DELL_AZIENDA',
        'reason_key', 'anagrafiche.soggetti.verifica_reason.senza_conto_azienda',
        'dettaglio',  jsonb_build_object('soggetto_id', p_soggetto_id),
        'valori',     jsonb_build_array(COALESCE(v_cliente::text, p_soggetto_id::text))));
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_check_verifica_soggetto(p_soggetto_id uuid)
IS 'Check PURA: i motivi per cui l''utente di sessione (script.fn_utente_di_sessione) non puo'' verificare il soggetto; [] = puo''. Motivo: E_SOGGETTO_VERIFICA_FUORI_AZIENDA (reason SENZA_CONTO_DELL_AZIENDA), nessun conto del soggetto ha l''emittente nel perimetro dell''utente (anagrafiche.emittenti_fiscali_billing_account, script.fn_scope_ef_whitelist_via_sr): lo verifica l''azienda che lo serve. Valori: il nome del soggetto. Il livello TUTTO sul cliente lo giudica il verbo, anagrafiche.fn_verifica_soggetto, che solleva il primo motivo; il backend la legge per proporre o nascondere la verifica. Soggetto inesistente: []. Id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. SECURITY DEFINER: vede tutti i conti del soggetto, risponde solo sull''azienda di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
