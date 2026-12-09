{% include-markdown "it/dbzero/vendite/manual/trgfn_doc_righe_lock_fuori_bozza.md" %}
# ⚙️ Funzione `trgfn_doc_righe_lock_fuori_bozza`

```sql
CREATE FUNCTION trgfn_doc_righe_lock_fuori_bozza()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_doc_righe_lock_fuori_bozza()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$

DECLARE
  -- La regola del montaggio, letta dalla grammatica condivisa
  -- (script.fn_doc_lock_regola): [0] tipo documento, [1] colonna
  -- FK, [2] stato bozza, [3] livello, [4] colonne ammesse fuori
  -- bozza, [5] stati in cui lo sono, [6] codice da sollevare.
  v_regola       jsonb;
  v_documento    text;
  v_fk_col       text;
  v_livello      text;
  v_ammesse      text[];
  v_codice       text;           -- il codice del rifiuto, dal montaggio ([6])

  v_riga         jsonb;          -- la riga che sta cambiando (NEW, o OLD sul DELETE)
  v_vecchia      jsonb;          -- OLD, sull'UPDATE
  v_cambiate     text[];         -- le colonne che l'UPDATE cambia; NULL = la riga intera
  v_padri        bigint[];       -- i padri coinvolti: uno, due se la riga cambia padre
  v_padre_id     bigint;
  v_testata_id   bigint;
  v_stato        text;
  v_etichetta    text;
  v_nata         boolean;        -- la testata e' nata in questa transazione
  v_verbo        text;
BEGIN
  -- =========================================================
  -- Scopo:
  --   Le righe di un documento si aggiungono, modificano e
  --   tolgono SOLO finche' il documento e' in bozza. Fuori dalla
  --   bozza il contenuto non e' piu' una proposta ma un fatto
  --   (una spedizione, una merce instradata a fatturazione, un
  --   pricing attivo): le correzioni passano da documenti di
  --   rettifica, non da una riga che cambia.
  --
  -- Building block, montato per documento con fino a sette
  -- argomenti:
  --   [0] tipo documento (DDT_VENDITA | ORDINE_VENDITA | CONTRATTO |
  --       OFFERTA_COMMERCIALE | RESO_VENDITA | PREVENTIVO — decide il lettore
  --       script.fn_get_stato_testata_documento);
  --   [1] colonna FK della riga verso il padre;
  --   [2] (opz.) codice dello stato bozza, default 'DRAFT';
  --   [3] (opz.) livello del padre: 'TESTATA' (default) se la FK
  --       punta alla testata, 'RIGA' se punta a una riga del
  --       documento (tabelle NIPOTI: componenti, rientri). Nel
  --       secondo caso la testata la da'
  --       script.fn_get_testata_id_di_riga (rev 2026-10-05);
  --   [4] (opz.) le colonne che un UPDATE puo' cambiare FUORI
  --       bozza, separate da virgola (rev 2026-10-08);
  --   [5] (opz., obbligatorio con [4]) gli stati — codice_interno,
  --       separati da virgola — in cui le [4] si cambiano;
  --   [6] (opz.) il codice errore del rifiuto, default
  --       E_RIGA_DOC_NON_BOZZA (rev 2026-10-11). I satelliti del
  --       documento — indirizzi, fornitura — montano lo stesso
  --       building block con un codice la cui frase non parla di
  --       righe (D-12 di brief-db-testata-dopo-emissione).
  --
  -- ⭐ La grammatica degli argomenti e la decisione non stanno
  --    qui (rev 2026-10-10): script.fn_doc_lock_regola legge il
  --    montaggio, script.fn_doc_lock_colonna_bloccata decide. Le
  --    stesse due le usa il lettore del montaggio
  --    (script.fn_doc_lock_montaggi), da cui la capability spegne
  --    il verbo: lock e capability non possono rispondere in due
  --    modi.
  -- ⭐ L'eccezione [4]/[5] (rev 2026-10-08): un UPDATE con il
  --    documento in uno degli stati [5] passa se ogni colonna che
  --    cambia e' fra le [4] o fra le tecniche (data_update,
  --    user_update, tx_id). Allowlist e non denylist, come
  --    script.trgfn_righe_guard_pending: una colonna nuova nasce
  --    chiusa. INSERT e DELETE non hanno eccezioni.
  --
  -- ⛔ Stato e testata si leggono da lettori SECURITY DEFINER:
  --    testate e righe hanno RLS, e un guard invoker non
  --    distinguerebbe «non c'e'» da «non la vedo».
  -- ⚠️ Padre assente = cascade partito dal padre (DELETE), o FK
  --    che parlera' (INSERT/UPDATE): il guard PASSA. La regola di
  --    stato sul padre l'ha gia' applicata il suo guard (la
  --    testata col guard di testata, la riga con questo stesso
  --    building block), e le FK sono NOT NULL: un figlio orfano
  --    non esiste, quindi «assente» non puo' voler dire altro.
  -- ⭐ Fascia _a05_: il rifiuto di stato deve parlare PRIMA dei
  --    guard _a10_ sui legami (fulfillment, figli), o l'operatore
  --    legge un rimedio che non e' il rimedio.
  -- =========================================================

  -- ── Argomenti: errore di MONTAGGIO, non di dato ───────────
  v_regola := script.fn_doc_lock_regola('RIGHE', TG_ARGV);

  IF v_regola ->> 'errore' IS NOT NULL THEN
    PERFORM script.fn_log_and_raise_error(
      'vendite', TG_NAME::text, 'E_DOC_RIGHE_LOCK_MONTAGGIO',
      jsonb_build_object('trigger', TG_NAME,
                         'table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'tg_argv', TG_ARGV),
      NULL::uuid,
      TG_NAME::text,
      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
      v_regola ->> 'errore');
  END IF;

  v_documento := v_regola ->> 'documento';
  v_fk_col    := v_regola ->> 'colonna_fk';
  v_livello   := v_regola ->> 'livello';
  v_ammesse   := ARRAY(SELECT jsonb_array_elements_text(v_regola -> 'colonne_ammesse'));
  v_codice    := v_regola ->> 'codice';

  -- ── La riga, letta una volta (niente SQL dinamico per riga) ─
  v_riga := CASE WHEN TG_OP = 'DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;

  IF NOT (v_riga ? v_fk_col) THEN
    PERFORM script.fn_log_and_raise_error(
      'vendite', TG_NAME::text, 'E_DOC_RIGHE_LOCK_MONTAGGIO',
      jsonb_build_object('trigger', TG_NAME,
                         'table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'fk_col',  v_fk_col),
      NULL::uuid,
      TG_NAME::text,
      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
      format('la colonna %s non esiste sulla riga', v_fk_col));
  END IF;

  -- Una colonna ammessa che la riga non ha e' un refuso del montaggio:
  -- l'eccezione non scatterebbe mai, e nessuno se ne accorgerebbe.
  IF EXISTS (SELECT 1 FROM unnest(v_ammesse) AS c WHERE NOT (v_riga ? c)) THEN
    PERFORM script.fn_log_and_raise_error(
      'vendite', TG_NAME::text, 'E_DOC_RIGHE_LOCK_MONTAGGIO',
      jsonb_build_object('trigger', TG_NAME,
                         'table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'colonne_ammesse', to_jsonb(v_ammesse)),
      NULL::uuid,
      TG_NAME::text,
      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
      format('le colonne ammesse %s non esistono tutte sulla riga', array_to_string(v_ammesse, ', ')));
  END IF;

  -- La condizione del montaggio ([7]): la regola vale solo per le scritture
  -- in cui la colonna e' vera, prima o dopo. Una colonna che la riga non ha
  -- e' un refuso del montaggio, come una colonna ammessa.
  IF v_regola ->> 'condizione' IS NOT NULL THEN
    IF NOT (v_riga ? (v_regola ->> 'condizione')) THEN
      PERFORM script.fn_log_and_raise_error(
        'vendite', TG_NAME::text, 'E_DOC_RIGHE_LOCK_MONTAGGIO',
        jsonb_build_object('trigger',    TG_NAME,
                           'table',      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                           'condizione', v_regola ->> 'condizione'),
        NULL::uuid,
        TG_NAME::text,
        TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
        format('la colonna della condizione %s non esiste sulla riga', v_regola ->> 'condizione'));
    END IF;

    IF NOT script.fn_doc_lock_condizione_vale(
             v_regola ->> 'condizione',
             CASE WHEN TG_OP = 'UPDATE' THEN to_jsonb(OLD) END,
             v_riga) THEN
      RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
    END IF;
  END IF;

  -- ── Le colonne che l'UPDATE cambia, contate una volta ─────
  -- INSERT e DELETE toccano la riga intera: v_cambiate resta
  -- NULL, e fuori bozza non c'e' eccezione.
  IF TG_OP = 'UPDATE' THEN
    v_vecchia  := to_jsonb(OLD);
    -- Fuori dal confronto le tecniche e le generate (vuote in NEW,
    -- in un BEFORE): script.fn_colonne_fuori_confronto.
    v_cambiate := ARRAY(SELECT n.key
                          FROM jsonb_each(v_riga - script.fn_colonne_fuori_confronto(TG_RELID)) AS n
                         WHERE n.value IS DISTINCT FROM (v_vecchia -> n.key)
                         ORDER BY n.key);
  END IF;

  -- ── I padri da guardare ───────────────────────────────────
  -- Su UPDATE anche quello di provenienza: spostare una riga da
  -- un documento emesso a una bozza e' comunque una modifica del
  -- documento emesso.
  v_padri := ARRAY[(v_riga ->> v_fk_col)::bigint];
  IF TG_OP = 'UPDATE'
     AND (v_vecchia ->> v_fk_col) IS DISTINCT FROM (v_riga ->> v_fk_col) THEN
    v_padri := ARRAY[(v_vecchia ->> v_fk_col)::bigint] || v_padri;
  END IF;

  v_verbo := CASE TG_OP
               WHEN 'INSERT' THEN 'aggiungere'
               WHEN 'UPDATE' THEN 'modificare'
               ELSE               'togliere'
             END;

  FOREACH v_padre_id IN ARRAY v_padri LOOP
    v_stato := NULL;
    v_etichetta := NULL;
    v_nata := NULL;

    -- Livello RIGA: dalla riga alla sua testata. Riga assente:
    -- cascade dalla riga, o FK che parlera'. Si passa.
    IF v_livello = 'RIGA' THEN
      v_testata_id := script.fn_get_testata_id_di_riga(v_documento, v_padre_id);
      CONTINUE WHEN v_testata_id IS NULL;
    ELSE
      v_testata_id := v_padre_id;
    END IF;

    SELECT t.stato, t.etichetta, t.nata_in_transazione
      INTO v_stato, v_etichetta, v_nata
      FROM script.fn_get_stato_testata_documento(v_documento, v_testata_id) AS t;

    -- Assente: cascade dalla testata, o FK che parlera'. Si passa.
    CONTINUE WHEN v_stato IS NULL;

    -- ⭐ La nascita (rev 2026-10-11, D-13 di Tid): cio' che un TRIGGER
    --    scrive su un documento nato in questa transazione fa parte
    --    della sua nascita, anche se il documento nasce gia' fuori
    --    bozza (un contratto inserito ATTIVO: lo snapshot della
    --    fornitura, AFTER INSERT). pg_trigger_depth() > 1 = questa
    --    scrittura l'ha fatta un altro trigger. Una scrittura diretta
    --    (backend, import, pgTAP) resta rifiutata fuori bozza.
    CONTINUE WHEN v_nata AND pg_trigger_depth() > 1;

    -- In bozza, o nell'eccezione dichiarata nel montaggio: si
    -- passa. Decide la funzione che usa anche la capability.
    CONTINUE WHEN script.fn_doc_lock_colonna_bloccata(v_regola, v_stato, v_cambiate) IS NULL;

    -- ⭐ La porta del ritiro dei legami (rev 2026-10-11, D-2 e D-4 di
    --    brief-db-annullo-documento-con-legami): annullando un ordine, dopo la
    --    conferma, le sue righe si staccano dal preventivo anche fuori bozza.
    --    Cosa il ritiro tocca, e per quale documento, lo dice la porta
    --    (vendite.fn_doc_porta_ritiro_ammette: GUC del ritiro, proprietario,
    --    colonne del legame): questo building block resta generico. Letta solo
    --    qui, sul ramo del rifiuto: una scrittura ammessa non la paga.
    CONTINUE WHEN vendite.fn_doc_porta_ritiro_ammette(v_documento, v_testata_id,
                                                      TG_RELID::regclass, v_cambiate);

    PERFORM script.fn_log_and_raise_error(
      'vendite', TG_NAME::text, v_codice,
      jsonb_build_object('table',      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'id',         v_riga ->> 'id',
                         'documento',  v_documento,
                         'testata_id', v_testata_id,
                         'stato',      v_stato,
                         'operazione', TG_OP)
      || CASE WHEN v_livello = 'RIGA'
              THEN jsonb_build_object('riga_documento_id', v_padre_id)
              ELSE '{}'::jsonb
         END
      || CASE WHEN cardinality(v_ammesse) > 0
              THEN jsonb_build_object('colonne_ammesse', v_regola -> 'colonne_ammesse',
                                      'stati_ammessi',   v_regola -> 'stati_ammessi')
              ELSE '{}'::jsonb
         END,
      NULL::uuid,  -- la transazione in corso, non l'ultima scrittura della riga
      v_etichetta,
      v_stato,
      v_verbo);
  END LOOP;

  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_doc_righe_lock_fuori_bozza()
IS 'Trigger building block «si tocca solo in bozza» per le righe di un documento: BEFORE INSERT OR UPDATE OR DELETE FOR EACH ROW, le righe si aggiungono, si modificano e si tolgono solo finché il documento è in bozza. Gli argomenti (TG_ARGV) li legge script.fn_doc_lock_regola: [0] il codice della sorgente del documento per script.fn_get_stato_testata_documento (DDT_VENDITA, ORDINE_VENDITA, OFFERTA_COMMERCIALE, RESO_VENDITA, PREVENTIVO, CONTRATTO); [1] la colonna FK della riga verso il padre; [2] (opzionale) il codice_interno dello stato bozza, default DRAFT; [3] (opzionale) il livello del padre, TESTATA (default) o RIGA: per le tabelle nipoti la testata la dà script.fn_get_testata_id_di_riga (SECURITY DEFINER), e nel contesto entra riga_documento_id; [4] e [5] (opzionali, insieme) le colonne che un UPDATE può cambiare fuori bozza, separate da virgola, e gli stati (codice_interno) in cui si cambiano; [6] (opzionale) il codice d''errore del rifiuto, default E_RIGA_DOC_NON_BOZZA; [7] (opzionale) la colonna booleana della condizione: la regola vale solo per le scritture in cui è vera nella riga di prima o in quella dopo (script.fn_doc_lock_condizione_vale), le altre passano. Le note dei documenti la montano con in_stampa: fuori bozza una nota da stampare non si aggiunge, non si modifica e non si toglie, e una nota interna non diventa da stampare. La decisione la prende script.fn_doc_lock_colonna_bloccata: in bozza passa tutto; fuori bozza un UPDATE passa solo in uno stato [5] e se ogni colonna che cambia è ammessa [4] o tecnica (data_update, user_update, tx_id): allowlist, una colonna nuova nasce chiusa. INSERT e DELETE non hanno eccezioni. Rifiuta col codice [6] (CONFLITTO_STATO; valori: etichetta, stato, verbo; nel contesto colonne_ammesse e stati_ammessi). Un montaggio sbagliato (un [4] senza [5] o il contrario, una colonna ammessa o della condizione che la riga non ha, un [4] o un [5] di sole virgole accanto a uno pieno) è E_DOC_RIGHE_LOCK_MONTAGGIO (TECNICO). Stato e testata si leggono da lettori SECURITY DEFINER, perché testate e righe hanno RLS: un guard invoker non distinguerebbe «non c''è» da «non la vedo». Padre assente (cascade dal padre, o una FK che parlerà): passa. Su UPDATE guarda anche il padre di provenienza, se la riga cambia padre. Passano anche fuori bozza la scrittura fatta da un trigger (pg_trigger_depth() > 1) su un documento nato nella transazione corrente, che è parte della sua nascita, e quella che la porta del ritiro dei legami (vendite.fn_doc_porta_ritiro_ammette) ammette, chiesta solo sul ramo del rifiuto; una scrittura diretta resta rifiutata. Fascia a05: il rifiuto di stato parla prima dei guard a10 sui legami. Lo stesso montaggio lo leggono le capability, con script.fn_doc_lock_montaggi e la stessa decisione (script.fn_doc_colonna_ferma_dal_montaggio, script.fn_doc_riga_modificabile, script.fn_doc_testata_in_stato): lock e capability non possono rispondere in due modi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
