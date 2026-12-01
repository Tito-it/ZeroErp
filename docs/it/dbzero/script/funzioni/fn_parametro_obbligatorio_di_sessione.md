{% include-markdown "it/dbzero/script/manual/fn_parametro_obbligatorio_di_sessione.md" %}
# ⚙️ Funzione `fn_parametro_obbligatorio_di_sessione`

```sql
CREATE FUNCTION fn_parametro_obbligatorio_di_sessione(p_code character varying, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_parametro_obbligatorio_di_sessione(p_code character varying, p_chi text DEFAULT NULL::text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_valore  config.parameters.default_value%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il valore di p_code con la cascata degli override col
    --   contesto della SESSIONE (fn_get_parameter_di_sessione),
    --   quando il chiamante non puo' farne a meno. p_chi: chi
    --   lo chiede, per il livello «function» e per il log.
    --
    -- Regole:
    --   - assente o vuoto (anche solo spazi): E_CONFIG_MANCANTE,
    --     mai un ripiego;
    --   - che cosa il valore indica lo giudica il chiamante.
    -- =========================================================
    v_valore := script.fn_get_parameter_di_sessione(p_code, p_chi);

    -- Assente (fn_get_parameter_full ferma gia' la riga mancante) o vuoto.
    IF v_valore IS NULL OR btrim(v_valore) = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'script.fn_parametro_obbligatorio_di_sessione', 'E_CONFIG_MANCANTE',
            jsonb_build_object('code', p_code,
                               'valore', v_valore,
                               'chi', p_chi),
            NULL::uuid,
            p_code);
    END IF;

    RETURN v_valore;
END;
$function$

COMMENT ON FUNCTION script.fn_parametro_obbligatorio_di_sessione(p_code character varying, p_chi text)
IS 'BB: il valore di un parametro che il chiamante non puo'' fare a meno di avere, con la cascata degli override di script.fn_get_parameter_di_sessione (utente, gruppi, emittente attivo, funzione p_chi, default). Assente o vuoto, anche di soli spazi: E_CONFIG_MANCANTE col codice del parametro, e p_chi nel contesto; mai un ripiego. Che cosa il valore indica lo giudica il chiamante. Lettori: script.fn_stato_proposto_id, script.fn_tipo_contatto_proposto_id, anagrafiche.fn_garanzia_tipo_proposto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
