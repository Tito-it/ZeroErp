{% include-markdown "it/dbzero/script/manual/fn_check_ordine_riga_data_consegna_confermata.md" %}
# ⚙️ Funzione `fn_check_ordine_riga_data_consegna_confermata`

```sql
CREATE FUNCTION fn_check_ordine_riga_data_consegna_confermata(p_ordine_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_ordine_riga_data_consegna_confermata(p_ordine_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$


DECLARE
  v_ordine_id  vendite.ordini_righe.ordine_id%TYPE;
  v_riga_nr    vendite.ordini_righe.riga_nr%TYPE;
  v_natura_id  vendite.ordini_righe.natura_vendita_id%TYPE;
  v_articolo   catalogo.articoli.codice%TYPE;
  -- I motivi di stato: un array jsonb composto da un'altra check,
  -- nessuna colonna di cui sia il riflesso.
  v_motivi     jsonb;
  -- La frase (script.fn_get_stato_testata_documento, RETURNS TABLE
  -- di text): composta, nessuna colonna di cui sia il riflesso.
  v_etichetta  text;
BEGIN
  -- =========================================================
  -- Scopo:
  --   La data di consegna confermata di questa riga d'ordine si
  --   cambia ora? Funzione PURA (fn_check_*): [] se si', i motivi
  --   se no (il primo e' quello che il guard solleva), NULL se la
  --   riga o il suo ordine non si vedono (RLS di chi chiede).
  --   Consumatori: il guard
  --   vendite.trgfn_ordini_righe_guard_data_consegna_spedita
  --   (solleva il primo motivo), la colonna
  --   data_consegna_confermata_blocco di
  --   vendite.vw_ordini_righe_dettaglio, la selezione dell'utility
  --   del backend che aggiorna le date in blocco.
  -- =========================================================
  IF p_ordine_riga_id IS NULL OR p_ordine_riga_id <= 0 THEN
    PERFORM script.fn_log_and_raise_error(
      'script', 'script.fn_check_ordine_riga_data_consegna_confermata',
      'E_VENDITE_CHIAMATA_NON_VALIDA',
      jsonb_build_object('p_ordine_riga_id', p_ordine_riga_id),
      NULL::uuid, 'script.fn_check_ordine_riga_data_consegna_confermata',
      'p_ordine_riga_id (obbligatorio, maggiore di zero)');
  END IF;

  -- La riga, sotto la RLS di chi chiede.
  SELECT r.ordine_id, r.riga_nr, r.natura_vendita_id
    INTO v_ordine_id, v_riga_nr, v_natura_id
    FROM vendite.ordini_righe r
   WHERE r.id = p_ordine_riga_id;

  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  -- 0. La riga e' un onere (rev 2026-11-03, 20261103-46, K-3 e P-2):
  --    sull'onere la data di consegna non si scrive in nessuno stato,
  --    quindi il motivo viene prima dello stato. Stesso codice e
  --    stessi valori del guard
  --    vendite.trgfn_ordini_righe_guard_onere_senza_data_consegna:
  --    la maschera dice cio' che il DB rifiuta.
  IF script.fn_natura_e_merce(v_natura_id) IS FALSE THEN
    SELECT t.etichetta
      INTO v_etichetta
      FROM script.fn_get_stato_testata_documento('ORDINE_VENDITA', v_ordine_id) AS t;
    SELECT a.codice
      INTO v_articolo
      FROM vendite.ordini_righe r
      JOIN catalogo.articoli a ON a.id = r.articolo_id
     WHERE r.id = p_ordine_riga_id;
    RETURN jsonb_build_array(jsonb_build_object(
      'codice',     'E_RIGA_ONERE_DATA_CONSEGNA',
      'reason',     'RIGA_ONERE',
      'reason_key', 'vendite.ordini.data_consegna_confermata_reason.riga_onere',
      'dettaglio',  jsonb_build_object('ordine_riga_id', p_ordine_riga_id,
                                       'campo', 'data_consegna_confermata'),
      'valori',     jsonb_build_array(COALESCE(v_etichetta, 'Ordine #' || v_ordine_id::text),
                                      v_riga_nr::text,
                                      COALESCE(v_articolo, '?'))));
  END IF;

  -- 1. Il lucchetto di colonna e lo stato dell'ordine: i motivi della
  --    check di documento cosi' come sono, chiesti per QUESTA riga (una
  --    regola condizionale vale per la riga per cui e' vera). NULL =
  --    l'ordine non si vede.
  v_motivi := script.fn_check_ordine_data_consegna_confermata(v_ordine_id, p_ordine_riga_id);
  IF v_motivi IS NULL OR jsonb_array_length(v_motivi) > 0 THEN
    RETURN v_motivi;
  END IF;

  -- 2. La riga e' gia' partita con un DDT, anche in parte: la data di
  --    consegna si scrive prima di spedire (D-7, P-1). Il predicato e'
  --    vendite.fn_ordine_riga_spedita (DEFINER: vede i DDT fuori
  --    perimetro, e il guard non diventa fail-open).
  IF vendite.fn_ordine_riga_spedita(p_ordine_riga_id) THEN
    SELECT t.etichetta
      INTO v_etichetta
      FROM script.fn_get_stato_testata_documento('ORDINE_VENDITA', v_ordine_id) AS t;
    RETURN jsonb_build_array(jsonb_build_object(
      'codice',     'E_ORDINE_RIGA_DATA_CONSEGNA_SPEDITA',
      'reason',     'RIGA_SPEDITA',
      'reason_key', 'vendite.ordini.data_consegna_confermata_reason.riga_spedita',
      'dettaglio',  jsonb_build_object('ordine_riga_id', p_ordine_riga_id),
      'valori',     jsonb_build_array(COALESCE(v_etichetta, 'Ordine #' || v_ordine_id::text),
                                      v_riga_nr::text)));
  END IF;

  RETURN jsonb_build_array();
END;
$function$

COMMENT ON FUNCTION script.fn_check_ordine_riga_data_consegna_confermata(p_ordine_riga_id bigint)
IS 'Check di riga (linee-guida-sql §12.5): la data di consegna confermata di questa riga d''ordine si cambia ora? Funzione pura. NULL: riga, o il suo ordine, assente o non visibile (RLS). []: ammessa. Altrimenti i motivi, in quest''ordine (l''ordine e'' il contratto: il guard solleva il primo): 0) RIGA_ONERE (E_RIGA_ONERE_DATA_CONSEGNA): la riga e'' un onere (NOT script.fn_natura_e_merce sulla natura congelata) e sull''onere la data non si scrive in nessuno stato; stesso codice e stessi valori del guard vendite.trgfn_ordini_righe_guard_onere_senza_data_consegna (etichetta dell''ordine, numero di riga, codice articolo), reason_key vendite.ordini.data_consegna_confermata_reason.riga_onere; 1) i motivi di script.fn_check_ordine_data_consegna_confermata chiesti per questa riga, cosi'' come sono: COLONNA_FERMA (la data e'' nel lock vivo della tabella, ferma su ogni riga in ogni stato; il codice e'' quello del trigger di lock), RIGA_FERMA (E_COLONNA_NON_MODIFICABILE: una regola condizionale vale per questa riga, in ogni stato) oppure STATO_NON_AMMETTE (E_RIGA_DOC_NON_BOZZA: gli stati ammessi stanno nel montaggio del lock di vendite.ordini_righe; in DRAFT nessun motivo); 2) RIGA_SPEDITA (E_ORDINE_RIGA_DATA_CONSEGNA_SPEDITA, CONFLITTO_STATO): la riga e'' gia'' partita con un DDT uscito dalla bozza, anche per una parte (vendite.fn_ordine_riga_spedita); la data di consegna si scrive prima di spedire. reason_key vendite.ordini.data_consegna_confermata_reason.riga_spedita; valori etichetta dell''ordine e numero di riga. Consumatori: il guard vendite.trgfn_ordini_righe_guard_data_consegna_spedita, la colonna data_consegna_confermata_blocco di vendite.vw_ordini_righe_dettaglio, la selezione dell''utility del backend che aggiorna le date di consegna in blocco (salta le righe coi motivi della riga, RIGA_SPEDITA e RIGA_FERMA; il lock vivo e lo stato fermano il gesto intero).';
```

</div>

---
{% include-markdown "signature-core.md" %}
