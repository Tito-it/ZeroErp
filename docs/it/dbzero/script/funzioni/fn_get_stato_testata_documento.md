{% include-markdown "it/dbzero/script/manual/fn_get_stato_testata_documento.md" %}
# ⚙️ Funzione `fn_get_stato_testata_documento`

```sql
CREATE FUNCTION fn_get_stato_testata_documento(p_documento character varying, p_testata_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_stato_testata_documento(p_documento character varying, p_testata_id bigint)
 RETURNS TABLE(stato text, etichetta text, nata_in_transazione boolean)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_testata     config.sorgenti.target_table%TYPE;
    v_parola      config.sorgenti.etichetta%TYPE;
    v_col_numero  config.sorgenti.label_selector%TYPE;
    v_col_stato   text;      -- un nome di colonna dalla mappa: nessuna colonna di cui sia il riflesso
    v_vocabolario regclass;  -- un vocabolario qualunque della mappa
BEGIN
  -- =========================================================
  -- Scopo:
  --   Rispondere a «la testata esiste ancora, e in che stato e'?»
  --   SENZA passare dalla RLS delle testate.
  --
  -- Contratto:
  --   - zero righe  -> la testata NON esiste (cancellata, o mai
  --     esistita). Il chiamante deve trattarlo come CASCADE.
  --   - una riga    -> stato = codice_interno, etichetta = frase
  --     per l'operatore, nata_in_transazione = la testata e' stata
  --     creata nella transazione corrente.
  --
  -- ⭐ nata_in_transazione: data_insert = transaction_timestamp().
  --    data_insert la scrive il default now() all'INSERT e nessun
  --    UPDATE la tocca, quindi dice «creata adesso», non «toccata
  --    adesso» (xmin, invece, lo cambia anche l'emissione).
  --
  -- ⚠️ Lo stato e' NOT NULL su tutte le testate e la FK verso il
  --    vocabolario garantisce la riga di stato: se la testata c'e',
  --    `stato` non e' mai NULL, e l'assenza di riga e' un segnale
  --    non ambiguo.
  --
  -- Da dove legge: la testata da config.sorgenti (codice_interno),
  --   colonna di stato e vocabolario da script.fn_doc_stato_modello,
  --   la parola e la colonna del numero da config.sorgenti
  --   (etichetta, label_selector). Gli identificatori vengono dal
  --   catalogo, mai dal chiamante.
  -- =========================================================
  IF p_testata_id IS NULL OR p_testata_id <= 0 THEN
    RETURN;   -- nessuna riga: il chiamante lo legge come «assente»
  END IF;

  IF p_documento = 'EMAIL' THEN
    -- La mail non ha un vocabolario: lo stato e' gia' il codice;
    -- l'etichetta e' l'oggetto, che una persona riconosce.
    RETURN QUERY
    SELECT o.stato::text,
           concat('La mail «', left(o.oggetto, 80), '»'),
           o.data_insert = transaction_timestamp()
      FROM config.email_outbox o
     WHERE o.id = p_testata_id;
    RETURN;
  END IF;

  SELECT so.target_table, so.etichetta, so.label_selector
    INTO v_testata, v_parola, v_col_numero
    FROM config.sorgenti so
   WHERE so.codice_interno = p_documento;

  IF v_testata IS NOT NULL THEN
    SELECT m.colonna_stato, m.vocabolario
      INTO v_col_stato, v_vocabolario
      FROM script.fn_doc_stato_modello(v_testata) m;
  END IF;

  IF v_vocabolario IS NULL THEN
    -- Errore di CHIAMANTE, non di dato: nessuna persona sceglie
    -- questo valore. Il codice non e' una sorgente, non ha una
    -- testata, o la sua testata non sta nel modello degli stati.
    PERFORM script.fn_log_and_raise_error(
      'script',
      'fn_get_stato_testata_documento',
      'E_DOC_TIPO_NON_GESTITO',
      jsonb_build_object('documento', p_documento,
                         'testata_id', p_testata_id),
      NULL::uuid,
      COALESCE(p_documento, '<null>'));
  END IF;

  -- L'etichetta: la parola della sorgente e il numero (o il codice)
  -- della testata, col ripiego sull'id quando e' NULL, che sui
  -- documenti in bozza e' il caso normale. Il preventivo porta la
  -- revisione: le revisioni condividono il numero.
  RETURN QUERY EXECUTE format(
    'SELECT s.codice_interno::text,
            concat(%L, '' '', COALESCE(%s, ''#'' || t.id::text)%s),
            t.data_insert = transaction_timestamp()
       FROM %s t
       JOIN %s s ON s.id = t.%I
      WHERE t.id = $1',
    v_parola,
    CASE WHEN v_col_numero IS NULL THEN 'NULL::text'
         ELSE format('t.%I::text', v_col_numero) END,
    CASE WHEN p_documento = 'PREVENTIVO' THEN ', '' rev. '', t.rev::text'
         ELSE '' END,
    v_testata, v_vocabolario, v_col_stato)
  USING p_testata_id;

  RETURN;
END;
$function$

COMMENT ON FUNCTION script.fn_get_stato_testata_documento(p_documento character varying, p_testata_id bigint)
IS 'Lettore SECURITY DEFINER dello stato e dell''etichetta di una testata di documento, per codice della sorgente (config.sorgenti.codice_interno). ⭐ CONTRATTO: zero righe = testata assente (cancellata o mai esistita); una riga = stato (il codice_interno dello stato), etichetta per l''operatore e nata_in_transazione (data_insert = transaction_timestamp(): la testata e'' stata creata nella transazione corrente; un cambio di stato non la tocca). Lo stato e'' NOT NULL su tutte le testate e la FK garantisce la riga di stato, quindi l''assenza di riga e'' un segnale non ambiguo. ⛔ SECURITY DEFINER perche'' i guard che la chiamano devono distinguere «la testata non c''e'' piu''» da «la testata non la vedo»: testate e righe hanno RLS, e un guard che leggesse sotto RLS diventerebbe fail-open per chi sta fuori perimetro. Da dove legge: la testata da config.sorgenti.target_table, la colonna di stato e il vocabolario da script.fn_doc_stato_modello, l''etichetta da config.sorgenti.etichetta piu'' la colonna dichiarata in label_selector (numero o codice), col ripiego «#id» quando e'' NULL, che sui documenti in bozza e'' il caso normale. Una testata che entra nella mappa e nelle sorgenti e'' letta senza toccare questa funzione. Scritti a mano restano il preventivo, che aggiunge la revisione («Preventivo <numero> rev. <rev>»: le revisioni condividono il numero), e la mail (codice EMAIL: lo stato e'' la colonna stato di config.email_outbox, l''etichetta e'' l''oggetto). Un codice che non e'' una sorgente, che non ha una testata o la cui testata non sta nella mappa e'' un errore di chiamante: E_DOC_TIPO_NON_GESTITO. Un id NULL o <= 0 da'' zero righe. PERIMETRO: legge stato, numero e data di nascita, non scrive, non espone dati riservati. La leggono i lock «solo in bozza» di righe e testate, i guard dei legami e delle date di consegna, script.fn_doc_etichetta e il backend.';
```

</div>

---
{% include-markdown "signature-core.md" %}
