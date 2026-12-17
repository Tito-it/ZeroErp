{% include-markdown "it/dbzero/script/manual/fn_totp_obbligatorio.md" %}
# ⚙️ Funzione `fn_totp_obbligatorio`

```sql
CREATE FUNCTION fn_totp_obbligatorio(p_auth_user_id integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_totp_obbligatorio(p_auth_user_id integer)
 RETURNS TABLE(obbligatorio boolean, motivo text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER ROWS 1
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: dire se la credenziale deve usare il secondo fattore, e
--   perche': CREDENZIALE, PROFILO, SOGGETTO o nessun obbligo (NULL).
DECLARE
    v_credenziale config.credenziali.totp_obbligatorio%TYPE;
BEGIN
    IF p_auth_user_id IS NULL OR p_auth_user_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_totp_obbligatorio', 'E_AUTH_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_auth_user_id', 'valore', p_auth_user_id),
            NULL::uuid,
            VARIADIC ARRAY['script.fn_totp_obbligatorio',
                           'credenziale assente o non valida']);
    END IF;

    -- 1. La credenziale. Riga assente: SELECT INTO lascia NULL = false.
    SELECT c.totp_obbligatorio
      INTO v_credenziale
      FROM config.credenziali c
     WHERE c.auth_user_id = p_auth_user_id;

    IF COALESCE(v_credenziale, false) THEN
        RETURN QUERY SELECT true, 'CREDENZIALE'::text;
        RETURN;
    END IF;

    -- 2. I profili: quelli applicabili in qualunque veste, e il
    --    SUPER_ADMIN, che fra quelli non c'e' e ha sempre il segno.
    IF script.fn_is_super_admin_account(p_auth_user_id)
       OR EXISTS (
           SELECT 1
             FROM script.fn_get_profili_accesso_applicabili(p_auth_user_id, NULL) ap
             JOIN config.profili_accesso pa
               ON pa.id = ap.profilo_accesso_id
            WHERE pa.richiede_secondo_fattore) THEN
        RETURN QUERY SELECT true, 'PROFILO'::text;
        RETURN;
    END IF;

    -- 3. Il soggetto: una veste esterna utilizzabile oggi su chi non e' un
    --    privato. La natura assente e' «non un privato»: l'obbligo c'e'.
    IF EXISTS (
        SELECT 1
          FROM anagrafiche.identita_digitali idg
          JOIN anagrafiche.soggetti_ruoli sr ON sr.id = idg.soggetto_ruolo_id
          JOIN anagrafiche.soggetti s        ON s.id = sr.soggetto_id
         WHERE idg.auth_user_id = p_auth_user_id
           AND idg.ruolo_applicativo IN ('CLIENTE', 'FORNITORE_PORTALE')
           AND NOT anagrafiche.fn_natura_e_privato(s.tipo_soggetto_dettaglio_id)
           AND script.fn_veste_utilizzabile(idg.id)) THEN
        RETURN QUERY SELECT true, 'SOGGETTO'::text;
        RETURN;
    END IF;

    RETURN QUERY SELECT false, NULL::text;
END;
$function$

COMMENT ON FUNCTION script.fn_totp_obbligatorio(p_auth_user_id integer)
IS 'La risposta unica sull''obbligo del secondo fattore (TOTP) di una CREDENZIALE, con il motivo della prima fonte che risponde si'', in quest''ordine. CREDENZIALE: config.credenziali.totp_obbligatorio. PROFILO: un profilo applicabile in qualunque veste con richiede_secondo_fattore, o la credenziale e'' SUPER_ADMIN per script.fn_is_super_admin_account (il SUPER_ADMIN non e'' fra i profili di script.fn_get_profili_accesso_applicabili, e script.fn_is_super_admin si spegne fuori dalla veste OPERATORE). SOGGETTO: una veste CLIENTE o FORNITORE_PORTALE utilizzabile oggi (script.fn_veste_utilizzabile) su un soggetto che non e'' un privato per anagrafiche.fn_natura_e_privato (ditta individuale, societa'', ente, o natura assente). NULL: nessun obbligo. La credenziale e'' una e l''obbligo vale per tutte le porte. La chiama il backend al login e nel controllo che porta alla configurazione; il motivo serve a spiegare perche''. Credenziale inesistente: (false, NULL), e'' una lettura; id NULL o <= 0: E_AUTH_CHIAMATA_NON_VALIDA. SECURITY DEFINER: le vesti sono sotto row level security e al login non c''e'' un contesto, quindi la risposta non dipende da cosa vede chi chiede. STABLE, ROWS 1, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
