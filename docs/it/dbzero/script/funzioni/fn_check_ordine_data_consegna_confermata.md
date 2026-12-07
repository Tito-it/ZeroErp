{% include-markdown "it/dbzero/script/manual/fn_check_ordine_data_consegna_confermata.md" %}
# ⚙️ Funzione `fn_check_ordine_data_consegna_confermata`

```sql
CREATE FUNCTION fn_check_ordine_data_consegna_confermata(p_ordine_id bigint, p_ordine_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_ordine_data_consegna_confermata(p_ordine_id bigint, p_ordine_riga_id bigint DEFAULT NULL::bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$

DECLARE
  c_colonna    CONSTANT pg_catalog.pg_attribute.attname%TYPE := 'data_consegna_confermata';
  v_stato      config.stati_doc_ordini.codice_interno%TYPE;
  -- La frase del lock (script.fn_get_stato_testata_documento):
  -- composta, nessuna colonna di cui sia il riflesso.
  v_etichetta  text;
BEGIN
  -- =========================================================
  -- Scopo:
  --   La promessa di consegna (data_consegna_confermata) si
  --   cambia ora, da sola? Sulle righe di quest'ordine
  --   (p_ordine_riga_id NULL) o su una sua riga. Funzione PURA
  --   (fn_check_*): [] se si', un motivo se no, NULL se l'ordine
  --   non si vede. La regola non sta qui: sta nel lucchetto di
  --   colonna (dbops.fn_lucchetto_colonne) e nel montaggio del
  --   lock delle righe (script.fn_doc_colonna_modificabile).
  --   Senza la riga una regola condizionale accesa sulla data la
  --   conta come ferma.
  --   Consumatori: script.fn_available_actions_ordine
  --   (can_edit_data_consegna_confermata, l'ordine intero) e
  --   script.fn_check_ordine_riga_data_consegna_confermata (la
  --   riga, per il guard e per la vista).
  -- =========================================================
  IF p_ordine_id IS NULL OR p_ordine_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'script', 'fn_check_ordine_data_consegna_confermata', 'E_PARAMETRO_INVALIDO',
      jsonb_build_object('parametro', 'ordine_id', 'valore', p_ordine_id),
      NULL::uuid, 'l''ordine e'' obbligatorio');
  END IF;

  IF p_ordine_riga_id IS NOT NULL AND p_ordine_riga_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'script', 'fn_check_ordine_data_consegna_confermata', 'E_PARAMETRO_INVALIDO',
      jsonb_build_object('parametro', 'ordine_riga_id', 'valore', p_ordine_riga_id),
      NULL::uuid, 'la riga, se data, e'' un id maggiore di zero');
  END IF;

  -- Lo stato, sotto la RLS di chi chiede: un ordine che non
  -- vede non ha risposta.
  SELECT sdo.codice_interno
    INTO v_stato
    FROM vendite.ordini o
    JOIN config.stati_doc_ordini sdo ON sdo.id = o.stato_doc_ordine_id
   WHERE o.id = p_ordine_id;

  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  -- 1. Il lucchetto di colonna, prima dello stato: vale in ogni
  --    stato. Sulla riga se c'e'; senza, una regola condizionale
  --    accesa conta come ferma.
  IF c_colonna::text = ANY (dbops.fn_lucchetto_colonne('vendite.ordini_righe'::regclass,
                                                       p_ordine_riga_id::text)) THEN
    RETURN jsonb_build_array(jsonb_build_object(
      'codice',     'E_COLONNA_NON_MODIFICABILE',
      'reason',     'COLONNA_FERMA',
      'reason_key', 'vendite.ordini.data_consegna_confermata_reason.colonna_ferma',
      'dettaglio',  jsonb_build_object('colonna', c_colonna, 'ordine_riga_id', p_ordine_riga_id),
      'valori',     jsonb_build_array(c_colonna)));
  END IF;

  -- 2. Lo stato: lo dice il montaggio del lock delle righe (il
  --    lucchetto, gia' chiesto, qui risponde si').
  IF script.fn_doc_colonna_modificabile('vendite.ordini_righe'::regclass,
                                        c_colonna,
                                        v_stato,
                                        p_ordine_riga_id::text) THEN
    RETURN jsonb_build_array();
  END IF;

  -- La frase del rifiuto, la stessa del lock.
  SELECT t.etichetta
    INTO v_etichetta
    FROM script.fn_get_stato_testata_documento('ORDINE_VENDITA', p_ordine_id) AS t;

  RETURN jsonb_build_array(jsonb_build_object(
    'codice',     'E_RIGA_DOC_NON_BOZZA',
    'reason',     'STATO_NON_AMMETTE',
    'reason_key', 'vendite.ordini.data_consegna_confermata_reason.stato_non_ammette',
    'dettaglio',  jsonb_build_object('stato', v_stato),
    'valori',     jsonb_build_array(v_etichetta, v_stato, 'modificare')));
END;
$function$

COMMENT ON FUNCTION script.fn_check_ordine_data_consegna_confermata(p_ordine_id bigint, p_ordine_riga_id bigint)
IS 'Check: la promessa di consegna (data_consegna_confermata) si cambia ora, da sola? Sulle righe dell''ordine p_ordine_id (p_ordine_riga_id NULL) o sulla sua riga p_ordine_riga_id. Funzione pura. NULL: ordine assente o non visibile (RLS). []: la data si cambia (anche in DRAFT: che in bozza il verbo giusto sia la modifica della riga lo decide la capability). Altrimenti un motivo, nell''ordine: 1) COLONNA_FERMA, la data e'' nel lucchetto di colonna di vendite.ordini_righe (dbops.fn_lucchetto_colonne: il lock vivo e le regole condizionali accese che valgono per la riga; senza riga una regola accesa conta come ferma), in ogni stato: codice E_COLONNA_NON_MODIFICABILE, reason_key vendite.ordini.data_consegna_confermata_reason.colonna_ferma, dettaglio {colonna, ordine_riga_id}, valori il nome della colonna; 2) STATO_NON_AMMETTE, il montaggio del lock delle righe non ammette la data in questo stato (script.fn_doc_colonna_modificabile; gli stati stanno negli argomenti del lock): codice E_RIGA_DOC_NON_BOZZA, reason_key vendite.ordini.data_consegna_confermata_reason.stato_non_ammette, dettaglio {stato}, valori etichetta, stato, verbo. La riga e'' una riga dell''ordine: lo garantisce il chiamante. Consumatori: script.fn_available_actions_ordine (can_edit_data_consegna_confermata, l''ordine intero) e script.fn_check_ordine_riga_data_consegna_confermata (la riga: il guard vendite.trgfn_ordini_righe_guard_data_consegna_spedita e la vista vendite.vw_ordini_righe_dettaglio).';
```

</div>

---
{% include-markdown "signature-core.md" %}
