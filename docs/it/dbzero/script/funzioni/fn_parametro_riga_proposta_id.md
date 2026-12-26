{% include-markdown "it/dbzero/script/manual/fn_parametro_riga_proposta_id.md" %}
# ⚙️ Funzione `fn_parametro_riga_proposta_id`

```sql
CREATE FUNCTION fn_parametro_riga_proposta_id(p_code character varying, p_valore text, p_sede text, p_dettaglio jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_parametro_riga_proposta_id(p_code character varying, p_valore text, p_sede text, p_dettaglio jsonb DEFAULT NULL::jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_regola   config.parameter_fk_surrogate%ROWTYPE;
    v_tabella  text;      -- schema.tabella, per il messaggio: nessuna colonna
    v_n        integer;   -- un conteggio: niente da ancorare
    v_id       bigint;    -- polimorfo: vedi RETURNS
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il giudizio sul valore di un parametro che propone una
    --   riga: l'id della riga che il valore nomina, nella tabella
    --   e nella colonna che config.parameter_fk_surrogate dichiara
    --   per p_code.
    --
    -- Regole:
    --   - il valore non nomina nessuna riga: E_DEFAULT_ERRATO,
    --     con tabella, parametro e valore. Mai un ripiego;
    --   - la regola si legge ANCHE SPENTA: `enabled` spegne il
    --     rifiuto alla scrittura, non questa rete. Qui arriva un
    --     valore scritto col registro spento, o una riga tolta dopo;
    --   - nessuna regola per p_code, o un valore che nomina piu'
    --     righe: errore di montaggio, E_SCRIPT_CHIAMATA_NON_VALIDA.
    --     Dove la colonna non e' unica, chi chiama scioglie prima
    --     l'ambiguita' col suo codice;
    --   - assente e vuoto li giudica chi chiama, prima: e' lui a
    --     sapere se il parametro e' obbligatorio.
    -- =========================================================
    SELECT pfs.*
      INTO v_regola
      FROM config.parameter_fk_surrogate pfs
     WHERE pfs.id = script.fn_parameter_fk_surrogate_regola(p_code::text, true);

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            split_part(p_sede, '.', 1), p_sede, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', p_code, 'valore', p_valore)
                || COALESCE(p_dettaglio, '{}'::jsonb),
            NULL::uuid,
            'script.fn_parametro_riga_proposta_id',
            concat('il parametro ', p_code, ' non ha una regola in config.parameter_fk_surrogate'));
    END IF;

    v_tabella := v_regola.target_schema || '.' || v_regola.target_table;

    EXECUTE format('SELECT count(*)::integer, min(t.id)::bigint FROM %I.%I t WHERE t.%I = $1',
                   v_regola.target_schema, v_regola.target_table, v_regola.target_column)
       INTO v_n, v_id
      USING p_valore;

    IF v_n = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            split_part(p_sede, '.', 1), p_sede, 'E_DEFAULT_ERRATO',
            jsonb_build_object('tabella', v_tabella, 'parametro', p_code, 'valore', p_valore)
                || COALESCE(p_dettaglio, '{}'::jsonb),
            NULL::uuid,
            v_tabella, p_code, p_valore);
    ELSIF v_n > 1 THEN
        PERFORM script.fn_log_and_raise_error(
            split_part(p_sede, '.', 1), p_sede, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tabella', v_tabella, 'parametro', p_code, 'valore', p_valore,
                               'righe', v_n)
                || COALESCE(p_dettaglio, '{}'::jsonb),
            NULL::uuid,
            'script.fn_parametro_riga_proposta_id',
            concat('il valore di ', p_code, ' nomina ', v_n, ' righe di ', v_tabella));
    END IF;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION script.fn_parametro_riga_proposta_id(p_code character varying, p_valore text, p_sede text, p_dettaglio jsonb)
IS 'BB: il giudizio sul valore di un parametro che propone una riga. Rende l''id della riga che p_valore nomina nella tabella e nella colonna che config.parameter_fk_surrogate dichiara per p_code; se non ne nomina nessuna solleva E_DEFAULT_ERRATO con tabella, parametro e valore, mai un ripiego. La regola la sceglie script.fn_parameter_fk_surrogate_regola e si legge anche spenta: l''interruttore del registro spegne il rifiuto alla scrittura, non questa rete, a cui arriva un valore scritto col registro spento o una riga tolta dopo. Un parametro senza regola, o un valore che nomina piu'' righe, e'' un errore di montaggio: E_SCRIPT_CHIAMATA_NON_VALIDA; dove la colonna dichiarata non e'' unica chi chiama scioglie prima l''ambiguita'' col suo codice (script.fn_stato_proposto_id con script.fn_stato_id_da_iso2). Assente e vuoto li giudica chi chiama. p_sede e'' il nome con lo schema della funzione che legge il parametro, per il log; p_dettaglio il contesto in piu''. Chi lo chiama passa p_code come letterale: lo legge il presidio che chiede una regola per ogni parametro passato. Lettori: script.fn_tipo_contatto_proposto_id, script.fn_stato_proposto_id, anagrafiche.fn_garanzia_tipo_proposto, anagrafiche.fn_iscrizione_cliente_proposto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
