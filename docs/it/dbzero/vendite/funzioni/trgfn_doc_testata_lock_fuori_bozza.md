{% include-markdown "it/dbzero/vendite/manual/trgfn_doc_testata_lock_fuori_bozza.md" %}
# ⚙️ Funzione `trgfn_doc_testata_lock_fuori_bozza`

```sql
CREATE FUNCTION trgfn_doc_testata_lock_fuori_bozza()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_doc_testata_lock_fuori_bozza()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
  -- La regola del montaggio, letta dalla grammatica condivisa
  -- (script.fn_doc_lock_regola): [0] tipo documento, [1] stato
  -- bozza, [2..] terne (colonna, codice errore, stati in cui resta aperta fuori bozza; vuoto = bloccata).
  v_regola       jsonb;
  v_documento    text;

  v_old          jsonb;
  v_new          jsonb;
  v_cambiate     text[];
  v_colonna      text;
  v_codice       text;
  v_stato        text;
  v_etichetta    text;
BEGIN
  -- =========================================================
  -- Scopo:
  --   Una colonna della testata si sceglie solo finche' il
  --   documento e' in bozza: fuori, e' stampata su un foglio
  --   consegnato o ha gia' prodotto un fatto (merce uscita o
  --   rientrata, un cliente a cui si fattura). Decide lo stato
  --   VECCHIO: l'UPDATE che esce dalla bozza scegliendo la
  --   colonna e' legittimo.
  --
  -- Building block, montato BEFORE UPDATE con:
  --   [0] tipo documento (lettore
  --       script.fn_get_stato_testata_documento);
  --   [1] codice_interno dello stato bozza;
  --   [2..] terne (colonna, codice errore, stati in cui resta aperta fuori bozza; vuoto = bloccata).
  -- Gemello di testata di vendite.trgfn_doc_righe_lock_fuori_bozza.
  -- ⭐ La grammatica degli argomenti e la decisione non stanno
  --    qui (rev 2026-10-10): script.fn_doc_lock_regola legge il
  --    montaggio, script.fn_doc_lock_colonna_bloccata decide. Le
  --    stesse due le usa il lettore del montaggio
  --    (script.fn_doc_lock_montaggi).
  -- ⛔ Stato letto dal lettore SECURITY DEFINER: le testate
  --    hanno RLS.
  -- =========================================================

  -- ── Argomenti ed evento: errore di MONTAGGIO, non di dato ─
  v_regola := script.fn_doc_lock_regola('TESTATA', TG_ARGV);

  IF TG_OP <> 'UPDATE' OR v_regola ->> 'errore' IS NOT NULL THEN
    PERFORM script.fn_log_and_raise_error(
      'vendite', TG_NAME::text, 'E_DOC_RIGHE_LOCK_MONTAGGIO',
      jsonb_build_object('trigger', TG_NAME,
                         'table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'evento',  TG_OP,
                         'tg_argv', TG_ARGV),
      NULL::uuid,
      TG_NAME::text,
      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
      COALESCE(v_regola ->> 'errore', 'si monta BEFORE UPDATE'));
  END IF;

  v_documento := v_regola ->> 'documento';
  v_old       := to_jsonb(OLD);
  v_new       := to_jsonb(NEW);

  -- Una colonna che la testata non ha e' un refuso del
  -- montaggio: il lock non scatterebbe mai, e nessuno se ne
  -- accorgerebbe.
  SELECT e ->> 'colonna'
    INTO v_colonna
    FROM jsonb_array_elements(v_regola -> 'colonne') AS e
   WHERE NOT (v_new ? (e ->> 'colonna'))
   LIMIT 1;

  IF v_colonna IS NOT NULL THEN
    PERFORM script.fn_log_and_raise_error(
      'vendite', TG_NAME::text, 'E_DOC_RIGHE_LOCK_MONTAGGIO',
      jsonb_build_object('trigger', TG_NAME,
                         'table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'colonna', v_colonna),
      NULL::uuid,
      TG_NAME::text,
      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
      format('la colonna %s non esiste sulla testata', v_colonna));
  END IF;

  -- ── Le colonne che cambiano ──────────────────────────────
  -- Fuori dal confronto le tecniche e le generate (vuote in NEW,
  -- in un BEFORE): script.fn_colonne_fuori_confronto.
  v_cambiate := ARRAY(SELECT n.key
                        FROM jsonb_each(v_new - script.fn_colonne_fuori_confronto(TG_RELID)) AS n
                       WHERE n.value IS DISTINCT FROM (v_old -> n.key));

  -- Nessuna colonna nominata cambia: niente da guardare, e lo
  -- stato non si legge. Con lo stato NULL la decisione ferma
  -- ogni colonna nominata che cambia.
  IF script.fn_doc_lock_colonna_bloccata(v_regola, NULL, v_cambiate) IS NULL THEN
    RETURN NEW;
  END IF;

  -- ── Lo stato VECCHIO ─────────────────────────────────────
  -- Dentro il BEFORE ROW il lettore vede la versione che
  -- l'UPDATE sta sostituendo.
  SELECT t.stato, t.etichetta
    INTO v_stato, v_etichetta
    FROM script.fn_get_stato_testata_documento(v_documento, (v_old ->> 'id')::bigint) AS t;

  -- La prima colonna, nell'ordine del montaggio, che in questo
  -- stato non si cambia. Decide la funzione che usa anche la
  -- capability.
  v_colonna := script.fn_doc_lock_colonna_bloccata(v_regola, v_stato, v_cambiate);

  IF v_colonna IS NOT NULL THEN
    SELECT e ->> 'codice'
      INTO v_codice
      FROM jsonb_array_elements(v_regola -> 'colonne') AS e
     WHERE e ->> 'colonna' = v_colonna
     LIMIT 1;

    PERFORM script.fn_log_and_raise_error(
      'vendite', TG_NAME::text, v_codice,
      jsonb_build_object('table',      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'id',         v_old ->> 'id',
                         'documento',  v_documento,
                         'etichetta',  v_etichetta,
                         'stato',      v_stato,
                         'colonna',    v_colonna,
                         'valore_da',  v_old -> v_colonna,
                         'valore_a',   v_new -> v_colonna),
      NULL::uuid,  -- la transazione in corso, non l'ultima scrittura della riga
      COALESCE(v_stato, 'NULL'));
  END IF;

  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_doc_testata_lock_fuori_bozza()
IS 'Building block: una colonna della TESTATA di un documento si sceglie finche'' il documento e'' in bozza, o negli stati che il montaggio le apre. BEFORE UPDATE FOR EACH ROW, fascia _a05_. TG_ARGV = [0] tipo documento (script.fn_get_stato_testata_documento), [1] codice dello stato bozza (nella grammatica, non letto: la bozza la dice il vocabolario), [2..] terne (colonna, codice errore, stati in cui resta aperta fuori bozza; vuoto = ferma fuori bozza). La grammatica la legge script.fn_doc_lock_regola, la decisione la prende script.fn_doc_lock_colonna_bloccata: le stesse due usa il lettore del montaggio script.fn_doc_lock_montaggi, cosi'' lock e capability non rispondono in due modi. Decide lo stato VECCHIO, letto dal lettore SECURITY DEFINER dentro il BEFORE ROW: l''UPDATE che esce dalla bozza scegliendo la colonna e'' legittimo. Lo stato si legge solo se una colonna nominata cambia. Solleva il codice della prima colonna che cambia, nell''ordine degli argomenti; VARIADIC: lo stato; nel contesto etichetta, colonna, valore_da, valore_a. Montaggio errato (evento diverso da UPDATE, argomenti spaiati, colonna che la testata non ha, un ''-'' fra gli stati): E_DOC_RIGHE_LOCK_MONTAGGIO, come il gemello delle righe vendite.trgfn_doc_righe_lock_fuori_bozza. Una colonna ferma in ogni stato, bozza compresa, non si monta qui: la dichiara il lucchetto di colonna (dbops.automation_lock_columns), che parla prima, in _a03_; cosi'' utility ed emittente di preventivo, offerta e contratto. Famiglie dei codici: identita'' (E_DOC_IDENTITA_FUORI_BOZZA), condizioni (E_DOC_CONDIZIONI_FUORI_BOZZA), cliente (E_DOC_CLIENTE_FUORI_BOZZA e i codici di bolla e reso), sorgente (E_DOC_SORGENTE_FUORI_BOZZA), emittente di ordine, bolla e reso (E_DOC_EMITTENTE_FUORI_BOZZA), colonne aperte che si fermano a documento chiuso (E_DOC_CHIUSO). Adottanti: vendite.ddt, vendite.resi, vendite.ordini, vendite.offerte_commerciali, vendite.contratti, vendite.preventivi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
