{% include-markdown "it/dbzero/anagrafiche/manual/fn_check_verifica_soggetto.md" %}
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
    v_utente   anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_cliente  anagrafiche.soggetti.ragione_sociale_completa%TYPE;
    v_ha_conto boolean;  -- esito di bool_or, nessuna colonna
    v_servito  boolean;  -- esito di bool_or, nessuna colonna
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

    -- I conti del soggetto, di qualunque suo ruolo, dalla sede
    --   unica del percorso: uno nel perimetro dell'utente
    --   (NULL vale no), e uno con un'azienda qualunque.
    SELECT coalesce(bool_or(coalesce(script.fn_scope_ef_whitelist_via_sr(
                                         v_utente, a.emittente_soggetto_ruolo_id), false)), false),
           coalesce(bool_or(a.emittente_soggetto_ruolo_id IS NOT NULL), false)
      INTO v_ha_conto, v_servito
      FROM anagrafiche.fn_aziende_dei_conti_del_soggetto(p_soggetto_id) a;

    IF v_ha_conto THEN
        RETURN '[]'::jsonb;
    END IF;

    -- Nessuna azienda lo serve: lo verifica il SUPER_ADMIN.
    IF NOT v_servito AND coalesce(script.fn_is_super_admin(v_utente), false) THEN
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
IS 'Check PURA: i motivi per cui l''utente di sessione (script.fn_utente_di_sessione) non puo'' verificare il soggetto; [] = puo''. Lo verifica l''azienda che lo serve: basta un billing account del soggetto, di qualunque suo ruolo, con l''azienda nel perimetro dell''utente (anagrafiche.fn_aziende_dei_conti_del_soggetto, script.fn_scope_ef_whitelist_via_sr). Quando nessuna azienda lo serve (nessun billing account con un''azienda) lo verifica il SUPER_ADMIN (script.fn_is_super_admin); quando un''azienda lo serve, anche per il SUPER_ADMIN risponde il perimetro. Motivo: E_SOGGETTO_VERIFICA_FUORI_AZIENDA (reason SENZA_CONTO_DELL_AZIENDA), valori: il nome del soggetto. Il livello TUTTO sul cliente lo giudica il verbo, anagrafiche.fn_verifica_soggetto, che solleva il primo motivo; il backend la legge per proporre o nascondere la verifica. Soggetto inesistente: []. Id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. SECURITY DEFINER: vede tutti i conti del soggetto, risponde solo sull''azienda di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
