{% include-markdown "it/dbzero/script/manual/fn_available_actions_commessa.md" %}
# ⚙️ Funzione `fn_available_actions_commessa`

```sql
CREATE FUNCTION fn_available_actions_commessa(p_commessa_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_available_actions_commessa(p_commessa_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo:
--   La capability della commessa per il dettaglio dell'API:
--   quali azioni proporre, quali spegnere e perche'.
-- Regole:
--   - le azioni sono i passaggi manuali della matrice permessi
--     all'utente (script.fn_doc_azioni_permesse), con action_key
--     e label_key: permesso => nascondi;
--   - i motivi si scelgono dal significato della destinazione, e
--     vengono dalle stesse check del guard di transizione;
--   - stato_info_key spiega lo stato corrente: c'e' sempre nella
--     risposta, NULL se lo stato non ne ha una.
--   ⚠️ Nel meta dello stato la proprieta' si chiama
--   nessuna_azione_key: scripts/check_i18n_keys.py cerca le
--   chiavi con quel nome.
DECLARE
    -- Tipi nudi solo per valori CALCOLATI (azioni e motivi jsonb, flag,
    -- motivi e chiavi i18n composti): nessuna colonna di cui siano il riflesso.
    v_stato_id      vendite.commesse.stato_commessa_id%TYPE;
    v_stato_cod     vendite.stati_commessa.codice_interno%TYPE;
    v_stato_info_key text;
    v_modificabile  vendite.stati_commessa.modificabile%TYPE;
    v_emittibile    vendite.stati_commessa.emittibile%TYPE;
    v_actions       jsonb;
    v_can_change    boolean := false;
    v_mot_pronta    jsonb;
    v_mot_chiudi    jsonb;
    v_mot_annulla   jsonb;
BEGIN
    -- Stato corrente + flag governance (data-driven).
    SELECT c.stato_commessa_id, sc.codice_interno, sc.modificabile, sc.emittibile,
           sc.meta->>'nessuna_azione_key'
      INTO v_stato_id, v_stato_cod, v_modificabile, v_emittibile, v_stato_info_key
      FROM vendite.commesse c
      JOIN vendite.stati_commessa sc ON sc.id = c.stato_commessa_id
     WHERE c.id = p_commessa_id;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    -- Motivi ostativi alle destinazioni con regola di dominio,
    -- calcolati UNA VOLTA SOLA e riusati sotto per enabled e
    -- reasons. Le fn sono pure: ritornano [] quando e' lecito.
    v_mot_pronta  := script.fn_check_commessa_pronta_fatturazione(p_commessa_id);
    v_mot_chiudi  := script.fn_check_commessa_chiudibile(p_commessa_id);
    v_mot_annulla := script.fn_check_commessa_annullabile(p_commessa_id);

    -- Transizioni manuali (utente) disponibili dallo stato corrente.
    -- Filtri: attivo, manuale=true, presenza action_key/label_key.
    -- Le automatiche (manuale=false, senza action_key) sono escluse.
    SELECT COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'key',              t.meta->>'action_key',
                'target_state',     sa.codice_interno,
                -- Forma leggibile della destinazione: la colonna
                -- accanto, nello stesso JOIN. Il FE non puo'
                -- derivarla dal codice (PRONTA_FATTURAZIONE).
                'target_state_descrizione', sa.descrizione,
                'label_key',        t.meta->>'label_key',
                'requires_confirm', COALESCE((t.meta->>'requires_confirm')::boolean, false),
                'outlined',         COALESCE((t.meta->>'outlined')::boolean, false),
                -- Il significato della destinazione lo dice il vocabolario.
                -- ⚠️ L'ordine conta: chiude_commessa e' vera anche sullo
                -- stato d'annullo, che si riconosce prima.
                'enabled',          CASE
                                      WHEN sa.emittibile                  THEN jsonb_array_length(v_mot_pronta)  = 0
                                      WHEN sa.is_abortito                 THEN jsonb_array_length(v_mot_annulla) = 0
                                      WHEN sa.chiude_commessa             THEN jsonb_array_length(v_mot_chiudi)  = 0
                                      ELSE true
                                    END,
                'reasons',          CASE
                                      WHEN sa.emittibile                  THEN v_mot_pronta
                                      WHEN sa.is_abortito                 THEN v_mot_annulla
                                      WHEN sa.chiude_commessa             THEN v_mot_chiudi
                                      ELSE '[]'::jsonb
                                    END
            )
            ORDER BY sa.ordine
        ),
        '[]'::jsonb
    )
    INTO v_actions
    -- I passaggi manuali che l'utente puo' fare, dal BB comune:
    -- matrice viva, manuale, permesso.
    FROM script.fn_doc_azioni_permesse('vendite.commesse'::regclass, v_stato_id) t
    JOIN vendite.stati_commessa sa ON sa.id = t.stato_a_id
    WHERE (t.meta->>'action_key') IS NOT NULL
      AND (t.meta->>'label_key') IS NOT NULL;

    -- can_change_state sulle sole azioni ABILITATE: con le azioni
    -- disabilitate presenti in lista, jsonb_array_length(v_actions) > 0
    -- sarebbe sempre true.
    SELECT EXISTS (
        SELECT 1
          FROM jsonb_array_elements(v_actions) AS a
         WHERE COALESCE((a->>'enabled')::boolean, true) IS TRUE
    ) INTO v_can_change;

    RETURN jsonb_build_object(
        'available_actions', v_actions,
        'can_change_state',  v_can_change,
        'can_edit_righe',    v_modificabile,
        'is_emittibile',     v_emittibile,
        'stato_info_key',    v_stato_info_key,
        'stato_codice',      v_stato_cod
    );
END;
$function$

COMMENT ON FUNCTION script.fn_available_actions_commessa(p_commessa_id bigint)
IS 'Capability della commessa per il dettaglio dell''API: available_actions, can_change_state, can_edit_righe, is_emittibile, stato_codice, stato_info_key; NULL se la commessa non si legge. Le azioni sono i passaggi manuali della matrice che l''utente della sessione puo'' fare (script.fn_doc_azioni_permesse): senza il permesso l''azione si nasconde. La presenza di un''azione non vuol dire eseguibile: chi legge guarda enabled e mostra reasons. I motivi si scelgono dal significato della destinazione nel vocabolario vendite.stati_commessa: emittibile -> script.fn_check_commessa_pronta_fatturazione, is_abortito -> script.fn_check_commessa_annullabile, gli altri che chiudono la commessa (chiude_commessa) -> script.fn_check_commessa_chiudibile, le stesse check del guard di transizione. target_state_descrizione e'' la forma leggibile della destinazione. can_change_state conta le sole azioni accese. stato_info_key e'' la nota che spiega lo stato corrente, sempre presente nella risposta e NULL se lo stato non ne ha: si guarda il valore, non la presenza. ⚠️ Nel meta dello stato la proprieta'' si chiama nessuna_azione_key: scripts/check_i18n_keys.py cerca le chiavi con quel nome. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
