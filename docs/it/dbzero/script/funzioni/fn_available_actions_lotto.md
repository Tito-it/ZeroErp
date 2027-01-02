{% include-markdown "it/dbzero/script/manual/fn_available_actions_lotto.md" %}
# ⚙️ Funzione `fn_available_actions_lotto`

```sql
CREATE FUNCTION fn_available_actions_lotto(p_lotto_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_available_actions_lotto(p_lotto_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo:
--   La capability del lotto di fatturazione per il dettaglio
--   dell'API: quali azioni proporre, quali spegnere e perche'.
-- Regole:
--   - le azioni di stato sono i passaggi manuali della matrice
--     permessi all'utente (script.fn_doc_azioni_permesse), con
--     action_key e label_key: permesso => nascondi;
--   - i motivi si scelgono dal significato della destinazione
--     (is_abortito, iniziale), e vengono dalle stesse check con
--     cui le funzioni di mutazione rifiutano;
--   - la ristampa non e' un passaggio: si aggiunge dove
--     script.fn_lotto_ristampabile dice di si';
--   - «dichiara inviate» non e' un passaggio: si aggiunge a chi ha
--     l'azione dichiara_fatture_inviate, spenta coi motivi di
--     script.fn_check_lotto_dichiarabile_inviato;
--   - ⛔ avanzamento e rilancio degli step non sono qui: il loro
--     verdetto vive nel runner del backend.
DECLARE
    -- Tipi nudi solo per valori CALCOLATI (azioni e motivi jsonb, flag,
    -- motivi e chiavi i18n composti): nessuna colonna di cui siano il riflesso.
    v_stato_id     vendite.fatturazione_lotti.stato_doc_fiscale_id%TYPE;
    v_stato_cod    config.stati_doc_fiscale.codice_interno%TYPE;
    v_tipo_lotto   vendite.fatturazione_lotti.tipo_lotto%TYPE;
    v_actions      jsonb;
    v_can_change   boolean := false;
    v_mot_annulla  jsonb;
    v_mot_riporta  jsonb;
    v_mot_dichiara jsonb;
BEGIN
    -- Stato corrente + tipo. LEFT JOIN: un lotto senza stato deve
    -- restare una riga (e non avere azioni), non sparire.
    SELECT fl.stato_doc_fiscale_id, sdf.codice_interno, fl.tipo_lotto
      INTO v_stato_id, v_stato_cod, v_tipo_lotto
      FROM vendite.fatturazione_lotti fl
      LEFT JOIN config.stati_doc_fiscale sdf
        ON sdf.id = fl.stato_doc_fiscale_id
     WHERE fl.id = p_lotto_id;

    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    -- Motivi ostativi dei due verbi distruttivi, calcolati UNA
    -- volta sola. Le fn sono pure: [] quando l'uscita e' lecita.
    v_mot_annulla := script.fn_check_lotto_annullabile(p_lotto_id);
    v_mot_riporta := script.fn_check_lotto_riportabile_a_draft(p_lotto_id);

    -- Transizioni manuali disponibili dallo stato corrente.
    -- ⚠️ Il predicato sulla matrice e' lo STESSO del guard vivo
    -- (vendite.trgfn_fatturazione_lotti_guard_stato): ammesso,
    -- solo_fattura = false, meta.tipo_lotto compatibile. Non si
    -- filtra su solo_lotto: il guard non lo fa, e le righe del
    -- lotto sono esattamente quelle non-solo_fattura.
    SELECT COALESCE(
        jsonb_agg(
            jsonb_build_object(
                'key',              t.meta->>'action_key',
                'target_state',     sa.codice_interno,
                -- Forma leggibile della destinazione: la colonna
                -- accanto, nello stesso JOIN. Il FE non puo'
                -- derivarla dal codice.
                'target_state_descrizione', sa.descrizione,
                'label_key',        t.meta->>'label_key',
                'requires_confirm', COALESCE((t.meta->>'requires_confirm')::boolean, false),
                'outlined',         COALESCE((t.meta->>'outlined')::boolean, false),
                'enabled',          CASE
                                      WHEN sa.is_abortito THEN jsonb_array_length(v_mot_annulla) = 0
                                      WHEN sa.iniziale    THEN jsonb_array_length(v_mot_riporta) = 0
                                      ELSE true
                                    END,
                'reasons',          CASE
                                      WHEN sa.is_abortito THEN v_mot_annulla
                                      WHEN sa.iniziale    THEN v_mot_riporta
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
    FROM script.fn_doc_azioni_permesse('vendite.fatturazione_lotti'::regclass, v_stato_id) t
    JOIN config.stati_doc_fiscale sa ON sa.id = t.stato_a_id
    WHERE (t.meta->>'action_key') IS NOT NULL
      AND (t.meta->>'label_key')  IS NOT NULL;

    -- can_change_state sulle sole azioni ABILITATE e sulle sole
    -- TRANSIZIONI: si calcola PRIMA di appendere la ristampa,
    -- che non cambia stato. Con le azioni disabilitate ora
    -- presenti in lista, un semplice array_length sarebbe
    -- sempre true.
    SELECT EXISTS (
        SELECT 1
          FROM jsonb_array_elements(v_actions) AS a
         WHERE COALESCE((a->>'enabled')::boolean, true) IS TRUE
    ) INTO v_can_change;

    -- Ristampa massiva: azione applicativa, non transizione —
    -- stampare e' leggere. Quando si puo' lo dice il BB.
    IF script.fn_lotto_ristampabile(v_stato_id) THEN
        v_actions := v_actions || jsonb_build_array(
            jsonb_build_object(
                'key',              'ristampa',
                'target_state',     NULL,
                -- Non e' un cambio di stato: nessuna destinazione
                -- da nominare.
                'target_state_descrizione', NULL,
                'label_key',        'vendite.lotti.azione_ristampa',
                'requires_confirm', true,
                'outlined',         true,
                'enabled',          true,
                'reasons',          '[]'::jsonb
            )
        );
    END IF;

    -- Dichiara inviate: azione applicativa, non transizione — non cambia
    -- lo stato del lotto. Permesso => nascondi: senza l'azione di processo
    -- non compare, e la check non si calcola. Stato => spegni col motivo:
    -- la stessa check con cui vendite.fn_dichiara_lotto_inviato rifiuta.
    IF script.fn_check_azione_processo(
           script.fn_utente_di_sessione('script.fn_available_actions_lotto'),
           'dichiara_fatture_inviate') THEN
        v_mot_dichiara := script.fn_check_lotto_dichiarabile_inviato(p_lotto_id);
        v_actions := v_actions || jsonb_build_array(
            jsonb_build_object(
                'key',              'dichiara_inviate',
                'target_state',     NULL,
                'target_state_descrizione', NULL,
                'label_key',        'vendite.lotti.azione_dichiara_inviate',
                'requires_confirm', true,
                'outlined',         true,
                'enabled',          jsonb_array_length(v_mot_dichiara) = 0,
                'reasons',          v_mot_dichiara
            )
        );
    END IF;

    RETURN jsonb_build_object(
        'available_actions', v_actions,
        'can_change_state',  v_can_change,
        'stato_codice',      v_stato_cod,
        'tipo_lotto',        v_tipo_lotto
    );
END;
$function$

COMMENT ON FUNCTION script.fn_available_actions_lotto(p_lotto_id bigint)
IS 'Capability del lotto di fatturazione per il dettaglio dell''API: available_actions, can_change_state, stato_codice, tipo_lotto; NULL se il lotto non si legge. Le azioni di stato sono i passaggi manuali della matrice config.stati_doc_fiscale_transizioni che l''utente della sessione puo'' fare (script.fn_doc_azioni_permesse): senza il permesso l''azione si nasconde. La presenza di un''azione non vuol dire eseguibile: chi legge guarda enabled e mostra reasons. I motivi si scelgono dal significato della destinazione: verso lo stato d''annullo (is_abortito) quelli di script.fn_check_lotto_annullabile, verso lo stato iniziale quelli di script.fn_check_lotto_riportabile_a_draft, le stesse check con cui le funzioni di mutazione rifiutano. La ristampa non e'' un passaggio, stampare e'' leggere: si aggiunge negli stati di script.fn_lotto_ristampabile. Nemmeno «dichiara inviate» (chiave dichiara_inviate) e'' un passaggio: si aggiunge a chi ha l''azione di processo dichiara_fatture_inviate (script.fn_check_azione_processo), e senza l''azione si nasconde; e'' spenta coi motivi di script.fn_check_lotto_dichiarabile_inviato, la stessa check con cui vendite.fn_dichiara_lotto_inviato rifiuta. can_change_state conta le sole transizioni accese. target_state_descrizione e'' la forma leggibile della destinazione, NULL sulla ristampa e su «dichiara inviate». Non espone l''avanzamento ne'' il rilancio degli step: quel verdetto vive nel runner del backend.';
```

</div>

---
{% include-markdown "signature-core.md" %}
