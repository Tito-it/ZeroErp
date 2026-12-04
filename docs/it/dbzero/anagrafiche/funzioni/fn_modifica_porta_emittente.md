# ⚙️ Funzione `fn_modifica_porta_emittente`

```sql
CREATE FUNCTION fn_modifica_porta_emittente(p_porta_id bigint, p_indirizzo text, p_attivo boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_modifica_porta_emittente(p_porta_id bigint, p_indirizzo text, p_attivo boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    v_utente   config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_canonico text;  -- la forma canonica, prima di sapere se sta nella colonna
BEGIN
    -- Il permesso, prima di ogni altra cosa.
    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_modifica_porta_emittente');
    PERFORM script.fn_guard_super_admin(v_utente);

    IF p_porta_id IS NULL OR p_indirizzo IS NULL OR p_attivo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_modifica_porta_emittente', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('porta_id',  p_porta_id,
                               'indirizzo', p_indirizzo,
                               'attivo',    p_attivo),
            NULL::uuid,
            'anagrafiche.fn_modifica_porta_emittente',
            'porta, indirizzo o stato mancanti');
    END IF;

    -- La riga, col lucchetto. Le porte non si cancellano: un id che
    --   non c'e' non arriva da nessun modulo.
    PERFORM 1 FROM anagrafiche.emittenti_fiscali_porte p
      WHERE p.id = p_porta_id
        FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_modifica_porta_emittente', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('porta_id', p_porta_id),
            NULL::uuid,
            'anagrafiche.fn_modifica_porta_emittente',
            format('la porta %s non esiste', p_porta_id));
    END IF;

    v_canonico := script.fn_porta_indirizzo_canonico(p_indirizzo);
    IF v_canonico IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_modifica_porta_emittente', 'E_PORTA_INDIRIZZO_NON_VALIDO',
            jsonb_build_object('campo', 'indirizzo', 'indirizzo', p_indirizzo),
            NULL::uuid,
            p_indirizzo);
    END IF;

    -- Un indirizzo, una sola azienda: anche una porta spenta lo tiene.
    IF EXISTS (SELECT 1 FROM anagrafiche.emittenti_fiscali_porte p
                WHERE p.indirizzo::text = v_canonico
                  AND p.id <> p_porta_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_modifica_porta_emittente', 'E_PORTA_INDIRIZZO_OCCUPATO',
            jsonb_build_object('campo', 'indirizzo', 'indirizzo', v_canonico),
            NULL::uuid,
            v_canonico);
    END IF;

    UPDATE anagrafiche.emittenti_fiscali_porte p
       SET indirizzo = v_canonico,
           attivo    = p_attivo
     WHERE p.id = p_porta_id
       AND (p.indirizzo::text IS DISTINCT FROM v_canonico
            OR p.attivo IS DISTINCT FROM p_attivo);
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_modifica_porta_emittente(p_porta_id bigint, p_indirizzo text, p_attivo boolean)
IS 'Il super admin (script.fn_guard_super_admin) corregge l''indirizzo di una porta di anagrafiche.emittenti_fiscali_porte, la accende o la spegne: indirizzo e stato si passano tutti e due. L''indirizzo si scrive nella forma canonica (script.fn_porta_indirizzo_canonico); rifiuta quello senza una forma valida (E_PORTA_INDIRIZZO_NON_VALIDO) e quello di un''altra porta, accesa o spenta (E_PORTA_INDIRIZZO_OCCUPATO). L''azienda non cambia, e una porta non si cancella: si spegne. Senza differenze non scrive. SECURITY DEFINER: la tabella e'' in sola lettura per l''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
