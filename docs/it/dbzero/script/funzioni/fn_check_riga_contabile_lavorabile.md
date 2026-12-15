{% include-markdown "it/dbzero/script/manual/fn_check_riga_contabile_lavorabile.md" %}
# ⚙️ Funzione `fn_check_riga_contabile_lavorabile`

```sql
CREATE FUNCTION fn_check_riga_contabile_lavorabile(p_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_riga_contabile_lavorabile(p_contabile_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: un operatore puo' lavorare questa riga (abbinarla, sospenderla,
--   scartarla, riprenderla)? '[]' se si', altrimenti il motivo.
--   La chiamano i verbi della riga, che ne sollevano il motivo, e la
--   superficie vw_vendite_contabili_righe_azioni.
-- ⭐ Non dice QUALE decisione: il passaggio di stato lo giudica la matrice.
--    Se i fatti si correggono lo dice fn_check_riga_contabile_modificabile.
DECLARE
    v_chi          text := 'script.fn_check_riga_contabile_lavorabile';  -- un nome: nessuna colonna
    v_attivo       pagamenti.vendite_contabili_righe.attivo%TYPE;
    v_contabile_id pagamenti.vendite_contabili.id%TYPE;
    v_codice       pagamenti.vendite_contabili.codice%TYPE;
    v_origine      pagamenti.vendite_contabili.origine%TYPE;
    v_lavorabili   pagamenti.vendite_contabili_stati.righe_lavorabili%TYPE;
    v_registrata   pagamenti.vendite_contabili_stati.is_registrata%TYPE;
BEGIN
    IF p_contabile_riga_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('contabile_riga_id', p_contabile_riga_id),
            NULL::uuid,
            v_chi,
            'riga mancante');
    END IF;

    SELECT cr.attivo, c.id, c.codice, c.origine, cs.righe_lavorabili, cs.is_registrata
      INTO v_attivo, v_contabile_id, v_codice, v_origine, v_lavorabili, v_registrata
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili c        ON c.id  = cr.contabile_id
      JOIN pagamenti.vendite_contabili_stati cs ON cs.id = c.stato_id
     WHERE cr.id = p_contabile_riga_id;

    IF NOT FOUND THEN
        RETURN '[]'::jsonb;   -- riga inesistente o invisibile: decide il chiamante
    END IF;

    -- La distinta e' registrata: la riga ha il suo esito, e si ripensa.
    IF v_lavorabili IS NOT TRUE AND v_registrata IS TRUE THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_DISTINTA_REGISTRATA',
            'reason',     'DISTINTA_REGISTRATA',
            'reason_key', 'pagamenti.righe.lavora_reason.distinta_registrata',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'contabile_id', v_contabile_id,
                                             'origine', v_origine),
            'valori',     jsonb_build_array(v_codice)));
    END IF;

    -- La distinta e' annullata: le sue righe si leggono soltanto.
    IF v_lavorabili IS NOT TRUE THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_DISTINTA_ANNULLATA',
            'reason',     'DISTINTA_ANNULLATA',
            'reason_key', 'pagamenti.righe.lavora_reason.distinta_annullata',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'contabile_id', v_contabile_id,
                                             'origine', v_origine),
            'valori',     jsonb_build_array(v_codice)));
    END IF;

    -- La riga e' attiva.
    IF v_attivo IS NOT TRUE THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_NON_TROVATA',
            'reason',     'NON_ATTIVA',
            'reason_key', 'pagamenti.righe.lavora_reason.non_attiva',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'contabile_id', v_contabile_id,
                                             'origine', v_origine),
            'valori',     jsonb_build_array(p_contabile_riga_id::text)));
    END IF;

    -- La distinta e' prodotta dal sistema: la riga dice cio' che dice il suo
    -- atto, e la scrive solo lui.
    IF v_origine = 'GENERATA' THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_RIGA_CONTABILE_DISTINTA_GENERATA',
            'reason',     'DISTINTA_GENERATA',
            'reason_key', 'pagamenti.righe.lavora_reason.distinta_generata',
            'dettaglio',  jsonb_build_object('contabile_riga_id', p_contabile_riga_id,
                                             'contabile_id', v_contabile_id,
                                             'origine', v_origine),
            'valori',     jsonb_build_array(v_codice)));
    END IF;

    RETURN '[]'::jsonb;
END;
$function$

COMMENT ON FUNCTION script.fn_check_riga_contabile_lavorabile(p_contabile_riga_id bigint)
IS 'Un operatore puo'' lavorare questa riga contabile, cioe'' abbinarla, sospenderla, scartarla o riprenderla? [] se si'', altrimenti un array col motivo {codice, reason, reason_key, dettaglio, valori}: DISTINTA_REGISTRATA (la riga ha il suo esito, e si ripensa), DISTINTA_ANNULLATA, NON_ATTIVA (la riga e'' stata eliminata), DISTINTA_GENERATA (fondo fattura, rimborso, compensazione: la riga dice cio'' che dice il suo atto, e la scrive solo il sistema). Non dice quale decisione: il passaggio di stato lo giudica la matrice delle transizioni. Correggere i fatti chiede di piu'', e ha script.fn_check_riga_contabile_modificabile, che parte da questa. La chiamano pagamenti.fn_abbina_riga_contabile e pagamenti.fn_cambia_stato_riga_contabile, che ne sollevano il primo motivo, e la superficie pagamenti.vw_vendite_contabili_righe_azioni. Eliminare ha la sua check, script.fn_check_riga_contabile_eliminabile. Una riga inesistente o invisibile da'' []: decide chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
