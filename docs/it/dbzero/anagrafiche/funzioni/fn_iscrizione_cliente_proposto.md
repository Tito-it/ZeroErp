{% include-markdown "it/dbzero/anagrafiche/manual/fn_iscrizione_cliente_proposto.md" %}
# ⚙️ Funzione `fn_iscrizione_cliente_proposto`

```sql
CREATE FUNCTION fn_iscrizione_cliente_proposto(p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_iscrizione_cliente_proposto(p_emittente_soggetto_ruolo_id bigint)
 RETURNS TABLE(categoria_cliente_id smallint, fatturazione_ordini character varying, valuta_id integer, modalita_pagamento_id integer, termine_pagamento_id bigint)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi    text := 'anagrafiche.fn_iscrizione_cliente_proposto';  -- un nome: nessuna colonna
    v_ef_id  anagrafiche.emittenti_fiscali.id%TYPE;
    v_codice config.parameters.default_value%TYPE;
    v_par    config.parameters.code%TYPE;
    v_dett   jsonb;   -- il contesto per il log: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Le condizioni commerciali con cui nasce il cliente che
    --   si iscrive da se' sull'azienda p_emittente_soggetto_ruolo_id:
    --   i parametri iscrizione_*, con l'override dell'azienda.
    --
    -- Regole:
    --   - azienda inesistente: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - categoria o fatturazione assenti o vuote:
    --     E_CONFIG_MANCANTE;
    --   - un codice senza riga: E_DEFAULT_ERRATO, dal BB
    --     script.fn_parametro_riga_proposta_id (la tabella la
    --     dichiara il registro);
    --   - valuta, modalita' e termine vuoti: NULL.
    -- =========================================================
    SELECT ef.id
      INTO v_ef_id
      FROM anagrafiche.emittenti_fiscali ef
     WHERE ef.soggetto_ruolo_id = p_emittente_soggetto_ruolo_id;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id),
            NULL::uuid,
            v_chi, 'azienda inesistente');
    END IF;

    v_dett := jsonb_build_object('emittente_fiscale_id', v_ef_id);

    -- 1. Le due obbligatorie.
    FOREACH v_par IN ARRAY ARRAY['iscrizione_categoria_cliente',
                                   'iscrizione_fatturazione_ordini'] LOOP
        v_codice := script.fn_get_parameter_full(v_par, v_ef_id, NULL, NULL, v_chi);
        IF v_codice IS NULL OR btrim(v_codice) = '' THEN
            PERFORM script.fn_log_and_raise_error(
                'anagrafiche', v_chi, 'E_CONFIG_MANCANTE',
                jsonb_build_object('code', v_par,
                                   'valore', v_codice,
                                   'emittente_fiscale_id', v_ef_id),
                NULL::uuid,
                v_par);
        END IF;
        IF v_par = 'iscrizione_categoria_cliente' THEN
            categoria_cliente_id := script.fn_parametro_riga_proposta_id(
                'iscrizione_categoria_cliente', v_codice, v_chi, v_dett);
        ELSE
            fatturazione_ordini := v_codice;
        END IF;
    END LOOP;

    -- 2. Le facoltative: vuote, nessun valore.
    v_codice := NULLIF(script.fn_get_parameter_full('iscrizione_valuta', v_ef_id, NULL, NULL, v_chi), '');
    IF v_codice IS NOT NULL THEN
        valuta_id := script.fn_parametro_riga_proposta_id(
            'iscrizione_valuta', v_codice, v_chi, v_dett);
    END IF;

    v_codice := NULLIF(script.fn_get_parameter_full('iscrizione_modalita_pagamento', v_ef_id, NULL, NULL, v_chi), '');
    IF v_codice IS NOT NULL THEN
        modalita_pagamento_id := script.fn_parametro_riga_proposta_id(
            'iscrizione_modalita_pagamento', v_codice, v_chi, v_dett);
    END IF;

    v_codice := NULLIF(script.fn_get_parameter_full('iscrizione_termine_pagamento', v_ef_id, NULL, NULL, v_chi), '');
    IF v_codice IS NOT NULL THEN
        termine_pagamento_id := script.fn_parametro_riga_proposta_id(
            'iscrizione_termine_pagamento', v_codice, v_chi, v_dett);
    END IF;

    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_iscrizione_cliente_proposto(p_emittente_soggetto_ruolo_id bigint)
IS 'Le condizioni commerciali con cui nasce il cliente che si iscrive da se'' su un''azienda: i parametri iscrizione_categoria_cliente (codice_interno della categoria del conto), iscrizione_fatturazione_ordini, iscrizione_valuta (iso_code; vuota: la catena della valuta), iscrizione_modalita_pagamento (codice MPxx; vuota: nessuna) e iscrizione_termine_pagamento (codice_interno; vuoto: nessuno), letti con script.fn_get_parameter_full per l''azienda indicata, non per quella della sessione: la conferma e'' anonima. L''operatore le cambia poi sul cliente. Categoria o fatturazione assenti o vuote: E_CONFIG_MANCANTE; un codice senza riga: E_DEFAULT_ERRATO da script.fn_parametro_riga_proposta_id, che cerca la riga dove il registro config.parameter_fk_surrogate dichiara; azienda inesistente: E_SCRIPT_CHIAMATA_NON_VALIDA. Il valore della fatturazione lo giudica il CHECK del conto, la categoria attiva il guard del conto. La legge la madre della conferma (anagrafiche.fn_applica_conferma_iscrizione).';
```

</div>

---
{% include-markdown "signature-core.md" %}
