{% include-markdown "it/dbzero/anagrafiche/manual/fn_crea_porta_emittente.md" %}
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
    v_url       text;  -- la forma dell'url, prima di sapere se sta nella colonna
    v_canonico  text;  -- la chiave che ne deriva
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

    v_url := script.fn_porta_url_canonico(p_indirizzo);
    IF v_url IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_porta_emittente', 'E_PORTA_INDIRIZZO_NON_VALIDO',
            jsonb_build_object('campo', 'indirizzo', 'indirizzo', p_indirizzo),
            NULL::uuid,
            p_indirizzo);
    END IF;
    v_canonico := script.fn_porta_indirizzo_canonico(v_url);

    -- Il lucchetto sull'azienda: la principale la sceglie una apertura alla volta.
    PERFORM 1 FROM anagrafiche.emittenti_fiscali ef
      WHERE ef.soggetto_ruolo_id = p_emittente_soggetto_ruolo_id
        FOR NO KEY UPDATE;

    -- Il lucchetto sull'indirizzo: due aziende che aprono lo stesso
    -- indirizzo si mettono in fila, e la seconda vede la porta della prima.
    PERFORM pg_catalog.pg_advisory_xact_lock(
        anagrafiche.fn_chiave_lucchetto_porta_indirizzo(v_canonico));

    -- Un indirizzo, una sola azienda: anche una porta spenta lo tiene.
    IF EXISTS (SELECT 1 FROM anagrafiche.emittenti_fiscali_porte p
                WHERE p.indirizzo::text = v_canonico) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_porta_emittente', 'E_PORTA_INDIRIZZO_OCCUPATO',
            jsonb_build_object('campo', 'indirizzo', 'indirizzo', v_canonico),
            NULL::uuid,
            v_canonico);
    END IF;

    -- La porta nasce principale se l'azienda non ne ha una.
    INSERT INTO anagrafiche.emittenti_fiscali_porte (emittente_soggetto_ruolo_id, url, indirizzo, principale)
    VALUES (p_emittente_soggetto_ruolo_id, v_url, v_canonico,
            NOT EXISTS (SELECT 1 FROM anagrafiche.emittenti_fiscali_porte p
                         WHERE p.emittente_soggetto_ruolo_id = p_emittente_soggetto_ruolo_id
                           AND p.principale))
    RETURNING id INTO v_id;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_porta_emittente(p_emittente_soggetto_ruolo_id bigint, p_indirizzo text)
IS 'Il super admin (script.fn_guard_super_admin) apre una porta di un''azienda: una riga accesa in
anagrafiche.emittenti_fiscali_porte. L''indirizzo che scrive diventa l''url pubblico nella forma di
script.fn_porta_url_canonico (senza schema, https), e la chiave del confronto ne deriva
(script.fn_porta_indirizzo_canonico). La porta nasce principale se l''azienda non ne ha una. Rende l''id.
Rifiuta l''indirizzo senza una forma valida (E_PORTA_INDIRIZZO_NON_VALIDO) e quello gia'' di una porta,
accesa o spenta (E_PORTA_INDIRIZZO_OCCUPATO); azienda spenta o inesistente le dicono il framework e la FK.
Due lucchetti, prima di guardare: la riga dell''azienda, e l''indirizzo
(anagrafiche.fn_chiave_lucchetto_porta_indirizzo), cosi'' due aperture concorrenti dello stesso indirizzo
si mettono in fila e la seconda riceve il codice dell''occupato. SECURITY DEFINER: la tabella e'' in sola
lettura per l''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
