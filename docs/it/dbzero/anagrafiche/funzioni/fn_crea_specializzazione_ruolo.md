{% include-markdown "it/dbzero/anagrafiche/manual/fn_crea_specializzazione_ruolo.md" %}
# ⚙️ Funzione `fn_crea_specializzazione_ruolo`

```sql
CREATE FUNCTION fn_crea_specializzazione_ruolo(p_soggetto_id uuid, p_cd_int_ruolo character varying, p_tabella regclass, p_campi jsonb, p_ammesse text[], p_fissi jsonb, p_contatto jsonb, p_indirizzi jsonb, p_porta text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_crea_specializzazione_ruolo(p_soggetto_id uuid, p_cd_int_ruolo character varying, p_tabella regclass, p_campi jsonb, p_ammesse text[], p_fissi jsonb, p_contatto jsonb, p_indirizzi jsonb, p_porta text)
 RETURNS TABLE(specializzazione_id bigint, soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
 ROWS 1
AS $function$
DECLARE
    c_chi   CONSTANT text := 'anagrafiche.fn_crea_specializzazione_ruolo';
    v_campi jsonb := COALESCE(p_campi, '{}'::jsonb);
    v_sr_id anagrafiche.soggetti_ruoli.id%TYPE;
    v_id    bigint;  -- l'id della riga di p_tabella, che e' un parametro
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dare a un soggetto esistente un ruolo e la riga della sua
    --   specializzazione (p_tabella) in una sola istruzione: il
    --   ruolo p_cd_int_ruolo (get_or_create), la riga con le
    --   chiavi di p_campi (le assenti, e le null, al DEFAULT) e
    --   le colonne di p_fissi, il contatto del ruolo (se c'e')
    --   e gli indirizzi del ruolo. Ritorna (specializzazione_id,
    --   soggetto_ruolo_id).
    --
    -- Regole:
    --   - i messaggi della chiamata e delle chiavi nominano la
    --     porta (p_porta), non questa funzione;
    --   - p_fissi vince su p_campi;
    --   - contatto e indirizzi: le regole sono dei loro BB;
    --   - duplicati, FK, natura e ruolo della tabella escono dai
    --     vincoli e dai trigger.
    -- =========================================================
    IF p_cd_int_ruolo IS NULL OR p_tabella IS NULL OR p_ammesse IS NULL
       OR p_porta IS NULL OR btrim(p_porta) = ''
       OR (p_fissi IS NOT NULL AND jsonb_typeof(p_fissi) <> 'object') THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', c_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tipo_ruolo', p_cd_int_ruolo,
                               'tabella',    p_tabella::text,
                               'porta',      p_porta,
                               'tipo_fissi', jsonb_typeof(p_fissi)),
            NULL::uuid,
            c_chi,
            'ruolo, tabella, chiavi ammesse o porta mancanti');
    END IF;

    IF p_soggetto_id IS NULL OR jsonb_typeof(v_campi) <> 'object' THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', p_porta, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id', p_soggetto_id,
                               'tipo_campi',  jsonb_typeof(v_campi)),
            NULL::uuid,
            p_porta,
            'soggetto mancante o campi che non sono un oggetto');
    END IF;

    PERFORM script.fn_guard_campi_ammessi(
        v_campi, p_ammesse,
        'anagrafiche', p_porta,
        jsonb_build_object('soggetto_id', p_soggetto_id));

    v_sr_id := script.fn_get_or_create_soggetto_ruolo(
                   p_soggetto_id  := p_soggetto_id,
                   p_cd_int_ruolo := p_cd_int_ruolo);

    v_id := (script.fn_scrivi_riga_da_jsonb(
                 p_tabella,
                 script.fn_togli_chiavi_null(v_campi)
                 || jsonb_build_object('soggetto_ruolo_id', v_sr_id)
                 || COALESCE(p_fissi, '{}'::jsonb))
             ->> 'id')::bigint;

    IF p_contatto IS NOT NULL THEN
        PERFORM anagrafiche.fn_crea_contatto(p_soggetto_id, v_sr_id, p_contatto);
    END IF;

    PERFORM anagrafiche.fn_crea_indirizzi_ruolo(v_sr_id, p_indirizzi);

    RETURN QUERY SELECT v_id, v_sr_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_specializzazione_ruolo(p_soggetto_id uuid, p_cd_int_ruolo character varying, p_tabella regclass, p_campi jsonb, p_ammesse text[], p_fissi jsonb, p_contatto jsonb, p_indirizzi jsonb, p_porta text)
IS 'Building block delle madri delle specializzazioni di ruolo (anagrafiche.fn_crea_fornitore, fn_crea_vettore, fn_crea_psp): dà a un soggetto esistente, in una sola istruzione, il ruolo p_cd_int_ruolo (script.fn_get_or_create_soggetto_ruolo), la riga di p_tabella con le chiavi di p_campi (le assenti e le null al DEFAULT) e le colonne di p_fissi, che vincono, il contatto del ruolo (anagrafiche.fn_crea_contatto, se p_contatto non è NULL) e gli indirizzi del ruolo (anagrafiche.fn_crea_indirizzi_ruolo, che copia i tipi obbligatori del requisito del ruolo). Una chiave fuori da p_ammesse: E_CAMPO_NON_AMMESSO (script.fn_guard_campi_ammessi). Soggetto mancante o campi non oggetto: E_SCRIPT_CHIAMATA_NON_VALIDA. Questi due errori nominano la porta p_porta, non il building block. Ruolo, tabella, chiavi ammesse o porta mancanti: E_SCRIPT_CHIAMATA_NON_VALIDA del building block. Duplicati, FK, natura del ruolo e ruolo della tabella escono dai vincoli e dai trigger. Non controlla il permesso. INVOKER. Ritorna (specializzazione_id, soggetto_ruolo_id).';
```

</div>

---
{% include-markdown "signature-core.md" %}
