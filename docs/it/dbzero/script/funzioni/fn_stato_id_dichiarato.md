{% include-markdown "it/dbzero/script/manual/fn_stato_id_dichiarato.md" %}
# ⚙️ Funzione `fn_stato_id_dichiarato`

```sql
CREATE FUNCTION fn_stato_id_dichiarato(p_stato_iso2 character, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_stato_id_dichiarato(p_stato_iso2 character, p_chi text)
 RETURNS integer
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_iso2 config.stati.codice_iso2%TYPE;
    v_id   config.stati.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   L'id dello stato che il chiamante dice col codice ISO2;
    --   non detto (NULL o vuoto), lo stato proposto.
    --
    -- Regole:
    --   - codice con piu' stati: E_STATO_ISO2_AMBIGUO
    --     (script.fn_stato_id_da_iso2);
    --   - stato proposto assente o sbagliato: E_CONFIG_MANCANTE,
    --     E_DEFAULT_ERRATO (script.fn_stato_proposto_id);
    --   - codice che nessuno stato porta: E_CODICE.
    -- =========================================================
    IF NULLIF(btrim(p_stato_iso2), '') IS NOT NULL THEN
        v_iso2 := upper(btrim(p_stato_iso2));
        v_id := script.fn_stato_id_da_iso2(v_iso2, p_chi);
    ELSE
        v_id := script.fn_stato_proposto_id(p_chi);
    END IF;

    IF v_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', COALESCE(p_chi, 'script.fn_stato_id_dichiarato'),
            'E_CODICE',
            jsonb_build_object('codice_iso2', v_iso2),
            NULL::uuid,
            v_iso2, 'config.stati');
    END IF;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION script.fn_stato_id_dichiarato(p_stato_iso2 character, p_chi text)
IS 'Lo stato detto dal chiamante col suo codice ISO2 (maiuscole e spazi non contano); non detto, lo stato proposto (script.fn_stato_proposto_id). Un codice con piu'' stati e'' E_STATO_ISO2_AMBIGUO, un codice che nessuno stato porta e'' E_CODICE; lo stato proposto assente o sbagliato lo dice fn_stato_proposto_id. p_chi: chi lo chiede, per il log. La leggono le porte di creazione dei soggetti (anagrafiche.fn_crea_soggetto_pf, _pg) e la domanda d''iscrizione (anagrafiche.fn_registra_iscrizione).';
```

</div>

---
{% include-markdown "signature-core.md" %}
