{% include-markdown "it/dbzero/anagrafiche/manual/fn_modifica_porta_emittente.md" %}
# ⚙️ Funzione `fn_modifica_porta_emittente`

```sql
CREATE FUNCTION fn_modifica_porta_emittente(p_porta_id bigint, p_indirizzo text, p_attivo boolean, p_principale boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_modifica_porta_emittente(p_porta_id bigint, p_indirizzo text, p_attivo boolean, p_principale boolean DEFAULT NULL::boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    v_utente     config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_azienda    anagrafiche.emittenti_fiscali_porte.emittente_soggetto_ruolo_id%TYPE;
    v_era        anagrafiche.emittenti_fiscali_porte.principale%TYPE;  -- il titolo prima
    v_principale anagrafiche.emittenti_fiscali_porte.principale%TYPE;  -- il titolo dopo
    v_url        text;  -- la forma dell'url, prima di sapere se sta nella colonna
    v_canonico   text;  -- la chiave che ne deriva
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
    IF p_principale AND NOT p_attivo THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_modifica_porta_emittente', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('porta_id', p_porta_id, 'attivo', p_attivo, 'principale', p_principale),
            NULL::uuid,
            'anagrafiche.fn_modifica_porta_emittente',
            'una porta spenta non e'' principale');
    END IF;

    -- L'azienda della porta: non cambia, si legge prima del lucchetto.
    SELECT p.emittente_soggetto_ruolo_id
      INTO v_azienda
      FROM anagrafiche.emittenti_fiscali_porte p
     WHERE p.id = p_porta_id;
    IF NOT FOUND THEN
        -- Le porte non si cancellano: un id che non c'e' non arriva da nessun modulo.
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_modifica_porta_emittente', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('porta_id', p_porta_id),
            NULL::uuid,
            'anagrafiche.fn_modifica_porta_emittente',
            format('la porta %s non esiste', p_porta_id));
    END IF;

    -- I lucchetti, nell'ordine dell'apertura: l'azienda, poi la porta.
    PERFORM 1 FROM anagrafiche.emittenti_fiscali ef
      WHERE ef.soggetto_ruolo_id = v_azienda
        FOR NO KEY UPDATE;
    SELECT p.principale
      INTO v_era
      FROM anagrafiche.emittenti_fiscali_porte p
     WHERE p.id = p_porta_id
       FOR UPDATE;

    v_url := script.fn_porta_url_canonico(p_indirizzo);
    IF v_url IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_modifica_porta_emittente', 'E_PORTA_INDIRIZZO_NON_VALIDO',
            jsonb_build_object('campo', 'indirizzo', 'indirizzo', p_indirizzo),
            NULL::uuid,
            p_indirizzo);
    END IF;
    v_canonico := script.fn_porta_indirizzo_canonico(v_url);

    -- Poi l'indirizzo, come l'apertura: due porte di aziende diverse
    -- portate sullo stesso indirizzo si mettono in fila.
    PERFORM pg_catalog.pg_advisory_xact_lock(
        anagrafiche.fn_chiave_lucchetto_porta_indirizzo(v_canonico));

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

    -- Il titolo: spenta non e' principale; NULL lo lascia com'e'.
    v_principale := CASE WHEN NOT p_attivo THEN false
                         ELSE coalesce(p_principale, v_era) END;

    -- Prima lo perde la vecchia principale, poi lo prende questa.
    IF v_principale AND NOT v_era THEN
        UPDATE anagrafiche.emittenti_fiscali_porte p
           SET principale = false
         WHERE p.emittente_soggetto_ruolo_id = v_azienda
           AND p.principale
           AND p.id <> p_porta_id;
    END IF;

    UPDATE anagrafiche.emittenti_fiscali_porte p
       SET url        = v_url,
           indirizzo  = v_canonico,
           attivo     = p_attivo,
           principale = v_principale
     WHERE p.id = p_porta_id
       AND (p.url::text IS DISTINCT FROM v_url
            OR p.attivo IS DISTINCT FROM p_attivo
            OR p.principale IS DISTINCT FROM v_principale);
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_modifica_porta_emittente(p_porta_id bigint, p_indirizzo text, p_attivo boolean, p_principale boolean)
IS 'Il super admin (script.fn_guard_super_admin) corregge l''indirizzo di una porta di
anagrafiche.emittenti_fiscali_porte, la accende o la spegne, e ne decide il titolo di principale.
Indirizzo e stato si passano tutti e due; p_principale NULL lascia il titolo com''e'', true lo da'' alla
porta e lo toglie alla principale di prima dell''azienda, false lo toglie. Spegnere la porta le toglie il
titolo; spenta e principale insieme: E_SCRIPT_CHIAMATA_NON_VALIDA. L''indirizzo diventa l''url pubblico
(script.fn_porta_url_canonico) e la chiave ne deriva; rifiuta quello senza una forma valida
(E_PORTA_INDIRIZZO_NON_VALIDO) e quello di un''altra porta, accesa o spenta (E_PORTA_INDIRIZZO_OCCUPATO).
I lucchetti, in quest''ordine: la riga dell''azienda, la porta, l''indirizzo
(anagrafiche.fn_chiave_lucchetto_porta_indirizzo), lo stesso dell''apertura. L''azienda non cambia, e una
porta non si cancella: si spegne. Senza differenze non scrive. SECURITY DEFINER: la tabella e'' in sola
lettura per l''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
