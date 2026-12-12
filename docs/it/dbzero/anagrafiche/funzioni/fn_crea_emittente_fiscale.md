{% include-markdown "it/dbzero/anagrafiche/manual/fn_crea_emittente_fiscale.md" %}
# ⚙️ Funzione `fn_crea_emittente_fiscale`

```sql
CREATE FUNCTION fn_crea_emittente_fiscale(p_soggetto_id uuid, p_codice character varying, p_campi jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_crea_emittente_fiscale(p_soggetto_id uuid, p_codice character varying, p_campi jsonb DEFAULT '{}'::jsonb)
 RETURNS TABLE(emittente_fiscale_id bigint, soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_campi    jsonb := COALESCE(p_campi, '{}'::jsonb);
    v_sr_id    anagrafiche.emittenti_fiscali.soggetto_ruolo_id%TYPE;
    v_ef_id    anagrafiche.emittenti_fiscali.id%TYPE;
    -- Le chiavi opzionali: le stesse del backend (_CREATE_COLS).
    c_ammesse  CONSTANT text[] := ARRAY[
        'attivo', 'regime_fiscale_rf', 'bollo_auto', 'bollo_soglia',
        'rounding_policy', 'valuta_id'];
BEGIN
    -- =========================================================
    -- Scopo:
    --   Creare l'emittente fiscale di un soggetto: il ruolo EF
    --   (get_or_create) e la riga di emittenti_fiscali con le
    --   chiavi opzionali di p_campi (le assenti al DEFAULT).
    --   Un regime dichiarato e' confermato. Ritorna
    --   (emittente_fiscale_id, soggetto_ruolo_id).
    --
    -- Regole:
    --   - una chiave fuori elenco si rifiuta: E_CAMPO_NON_AMMESSO;
    --   - duplicati e regime fuori catalogo escono dai vincoli;
    --   - i registri e il mapping di default li fanno i trigger.
    -- =========================================================
    PERFORM script.fn_guard_campi_ammessi(
        v_campi, c_ammesse,
        'anagrafiche', 'anagrafiche.fn_crea_emittente_fiscale',
        jsonb_build_object('soggetto_id', p_soggetto_id));

    v_sr_id := script.fn_get_or_create_soggetto_ruolo(
                   p_soggetto_id  := p_soggetto_id,
                   p_cd_int_ruolo := 'EF');

    v_ef_id := (script.fn_scrivi_riga_da_jsonb(
                    'anagrafiche.emittenti_fiscali'::regclass,
                    v_campi || jsonb_build_object('soggetto_ruolo_id', v_sr_id,
                                                  'codice',            p_codice))
                ->> 'id')::bigint;

    -- Il regime dichiarato si conferma: UPDATE OF regime_fiscale_rf
    -- (trg_emittenti_fiscali_a20_regime_conferma_upd). Lo stesso
    -- valore va bene: conta la colonna nominata.
    IF jsonb_exists(v_campi, 'regime_fiscale_rf') THEN
        UPDATE anagrafiche.emittenti_fiscali ef
           SET regime_fiscale_rf = ef.regime_fiscale_rf
         WHERE ef.id = v_ef_id;
    END IF;

    RETURN QUERY SELECT v_ef_id, v_sr_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_emittente_fiscale(p_soggetto_id uuid, p_codice character varying, p_campi jsonb)
IS 'Madre: crea l''emittente fiscale di un soggetto, cioe'' il ruolo EF (script.fn_get_or_create_soggetto_ruolo) e la riga di anagrafiche.emittenti_fiscali, in una sola istruzione. p_campi: le chiavi facoltative attivo, regime_fiscale_rf, bollo_auto, bollo_soglia, rounding_policy, valuta_id (le assenti al DEFAULT; una chiave estranea: E_CAMPO_NON_AMMESSO, col campo). Un regime dichiarato e'' confermato: dopo la INSERT, un UPDATE del regime (la INSERT non conferma mai). Registri di numerazione e mapping di default nascono dai trigger. Duplicati (gli indici uq_emittenti_fiscali_ruolo e uq_emittenti_fiscali_codice) e regime fuori catalogo (fk_emittenti_fiscali_regimi_fiscali) escono dai vincoli, che il backend traduce per nome. Non controlla la partita IVA del soggetto ne'' il permesso del dominio anagrafiche. INVOKER. Ritorna (emittente_fiscale_id, soggetto_ruolo_id).';
```

</div>

---
{% include-markdown "signature-core.md" %}
