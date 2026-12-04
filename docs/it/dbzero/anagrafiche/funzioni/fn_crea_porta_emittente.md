# ⚙️ Funzione `fn_crea_porta_emittente`

```sql
CREATE FUNCTION fn_crea_porta_emittente(p_emittente_soggetto_ruolo_id bigint, p_indirizzo text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_crea_porta_emittente(p_emittente_soggetto_ruolo_id bigint, p_indirizzo text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    v_utente    config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_canonico  text;  -- la forma canonica, prima di sapere se sta nella colonna
    v_id        anagrafiche.emittenti_fiscali_porte.id%TYPE;
BEGIN
    -- Il permesso, prima di ogni altra cosa.
    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_crea_porta_emittente');
    PERFORM script.fn_guard_super_admin(v_utente);

    IF p_emittente_soggetto_ruolo_id IS NULL OR p_indirizzo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_porta_emittente', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id,
                               'indirizzo',                   p_indirizzo),
            NULL::uuid,
            'anagrafiche.fn_crea_porta_emittente',
            'azienda o indirizzo mancanti');
    END IF;

    v_canonico := script.fn_porta_indirizzo_canonico(p_indirizzo);
    IF v_canonico IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_porta_emittente', 'E_PORTA_INDIRIZZO_NON_VALIDO',
            jsonb_build_object('campo', 'indirizzo', 'indirizzo', p_indirizzo),
            NULL::uuid,
            p_indirizzo);
    END IF;

    -- Un indirizzo, una sola azienda: anche una porta spenta lo tiene.
    IF EXISTS (SELECT 1 FROM anagrafiche.emittenti_fiscali_porte p
                WHERE p.indirizzo::text = v_canonico) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_porta_emittente', 'E_PORTA_INDIRIZZO_OCCUPATO',
            jsonb_build_object('campo', 'indirizzo', 'indirizzo', v_canonico),
            NULL::uuid,
            v_canonico);
    END IF;

    INSERT INTO anagrafiche.emittenti_fiscali_porte (emittente_soggetto_ruolo_id, indirizzo)
    VALUES (p_emittente_soggetto_ruolo_id, v_canonico)
    RETURNING id INTO v_id;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_porta_emittente(p_emittente_soggetto_ruolo_id bigint, p_indirizzo text)
IS 'Il super admin (script.fn_guard_super_admin) apre una porta di un''azienda: una riga accesa in anagrafiche.emittenti_fiscali_porte con l''indirizzo nella forma canonica (script.fn_porta_indirizzo_canonico). Rende l''id. Rifiuta l''indirizzo senza una forma valida (E_PORTA_INDIRIZZO_NON_VALIDO) e quello gia'' di una porta, accesa o spenta (E_PORTA_INDIRIZZO_OCCUPATO); azienda spenta o inesistente le dicono il framework e la FK. SECURITY DEFINER: la tabella e'' in sola lettura per l''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
