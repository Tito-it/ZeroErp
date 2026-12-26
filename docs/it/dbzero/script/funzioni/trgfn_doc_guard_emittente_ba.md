{% include-markdown "it/dbzero/script/manual/trgfn_doc_guard_emittente_ba.md" %}
# ⚙️ Funzione `trgfn_doc_guard_emittente_ba`

```sql
CREATE FUNCTION trgfn_doc_guard_emittente_ba()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_doc_guard_emittente_ba()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
  -- TG_ARGV: [0] colonna dell'emittente, [1] codice d'errore; sulla
  -- tabella che non e' una sorgente anche [2] etichetta del
  -- documento, [3] colonna che lo identifica. Su una sorgente le
  -- ultime due sono config.sorgenti.etichetta e label_selector.
  v_tipo        config.sorgenti.etichetta%TYPE;
  v_col_ident   config.sorgenti.label_selector%TYPE;
  v_col_emit    text;  -- nome di colonna: nessuna colonna da ancorare
  v_n_sorgenti  integer;  -- un conteggio: nessuna colonna
  v_codice      config.codici_errore.codice%TYPE;
  v_new         jsonb;
  v_ba          anagrafiche.billing_account.id%TYPE;
  v_emittente   bigint;  -- id della colonna [2]: emittente_fiscale_id o emittente_soggetto_ruolo_id
  v_atteso      bigint;  -- lo stesso, risolto dal BA
  v_documento   text;  -- etichetta + identificativo, composti per la frase
  v_nome        text;  -- ragione sociale o '#id': un pezzo di frase, non una colonna
  v_nome_atteso text;  -- idem
  v_ba_codice   anagrafiche.billing_account.codice%TYPE;
  v_contesto    jsonb;
  v_utente      config.user_override_aree.auth_user_id%TYPE;
BEGIN
  -- =========================================================
  -- Scopo:
  --   Un documento di vendita e' emesso dall'azienda del suo
  --   cliente: l'emittente e' quello che il billing account
  --   risolve. Building block, montato BEFORE INSERT OR UPDATE OF
  --   (billing_account_id, <colonna dell'emittente>).
  -- ⚠️ BA NULL: esce, su ogni tabella. Dove il BA e' NOT NULL
  --   parla il vincolo, che si controlla dopo i BEFORE ROW; dove e'
  --   NULL ammesso (DDT, reso) non c'e' niente da confrontare.
  -- ⚠️ I risolutori possono propagare E_EMITTENTE_DEFAULT_MISSING:
  --   e' un difetto di configurazione, non si maschera.
  -- ⛔ No-leak: il codice del BA entra nella frase solo se il BA e' nel
  --   perimetro di chi agisce (fn_scope_ef_whitelist_via_efba, la domanda
  --   della policy). Dentro un verbo SECURITY DEFINER la RLS non filtra,
  --   e la frase direbbe il codice di un cliente di un'altra azienda.
  --   Senza operatore in sessione decide la RLS di chi scrive.
  -- ⭐ L'etichetta e la colonna che identifica il documento sono
  --   dati del catalogo: su una sorgente (config.sorgenti con
  --   target_table = la tabella) si leggono da li', con TG_RELID,
  --   come in trgfn_doc_stato_iniziale. Il montaggio le porta solo
  --   dove la tabella non e' una sorgente (il seriale di magazzino).
  -- =========================================================
  v_new := to_jsonb(NEW);

  SELECT count(*), max(s.etichetta), max(s.label_selector)
    INTO v_n_sorgenti, v_tipo, v_col_ident
    FROM config.sorgenti s
   WHERE s.target_table = TG_RELID;
  IF v_n_sorgenti = 0 THEN
    v_tipo      := TG_ARGV[2];
    v_col_ident := TG_ARGV[3];
  END IF;

  -- ── Argomenti: errore di MONTAGGIO, non di dato ───────────
  -- Su una sorgente due argomenti, altrove quattro; due sorgenti
  -- sulla stessa tabella non dicono quale etichetta valga.
  IF TG_WHEN <> 'BEFORE' OR TG_LEVEL <> 'ROW'
     OR TG_OP NOT IN ('INSERT', 'UPDATE')
     OR v_n_sorgenti > 1
     OR (v_n_sorgenti = 1 AND TG_NARGS <> 2)
     OR (v_n_sorgenti = 0 AND TG_NARGS <> 4)
     OR coalesce(TG_ARGV[0], '') NOT IN ('emittente_fiscale_id', 'emittente_soggetto_ruolo_id')
     OR NOT jsonb_exists(v_new, TG_ARGV[0])
     OR NULLIF(btrim(v_tipo), '') IS NULL
     OR (v_col_ident IS NOT NULL AND NOT jsonb_exists(v_new, v_col_ident))
     OR (v_n_sorgenti = 0 AND v_col_ident IS NULL)
     OR NOT jsonb_exists(v_new, 'billing_account_id') THEN
    PERFORM script.fn_log_and_raise_error(
      'database', TG_NAME::text, 'E_DOC_RIGHE_LOCK_MONTAGGIO',
      jsonb_build_object('trigger', TG_NAME,
                         'table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'evento',  TG_OP,
                         'tg_argv', TG_ARGV,
                         'sorgenti', v_n_sorgenti),
      NULL::uuid,
      TG_NAME::text,
      TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
      'attesi BEFORE ROW INSERT/UPDATE, la colonna dell''emittente (emittente_fiscale_id | emittente_soggetto_ruolo_id) e il codice d''errore, piu'' etichetta del documento e colonna che lo identifica se la tabella non e'' una sorgente (config.sorgenti, al piu'' una), su una tabella con billing_account_id');
  END IF;

  v_col_emit  := TG_ARGV[0];
  v_codice    := TG_ARGV[1];

  v_ba := (v_new ->> 'billing_account_id')::bigint;
  IF v_ba IS NULL THEN
    RETURN NEW;
  END IF;

  v_emittente := (v_new ->> v_col_emit)::bigint;
  IF v_col_emit = 'emittente_fiscale_id' THEN
    v_atteso := anagrafiche.fn_get_emittente_fiscale_pk(v_ba);
  ELSE
    v_atteso := anagrafiche.fn_get_emittente_fiscale_id(v_ba);
  END IF;

  IF v_emittente IS NOT DISTINCT FROM v_atteso THEN
    RETURN NEW;
  END IF;

  -- ── La frase: nomi, non id (D-2) ─────────────────────────
  -- Una sorgente senza label_selector si nomina con l'id.
  v_documento := v_tipo || ' '
                 || COALESCE(v_new ->> v_col_ident, '#' || (v_new ->> 'id'));

  -- Il nome dell'azienda: dal ruolo dell'emittente al soggetto.
  -- Con la PK dell'emittente si passa da emittenti_fiscali.
  SELECT s.ragione_sociale_completa INTO v_nome
    FROM anagrafiche.soggetti_ruoli sr
    JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
   WHERE sr.id = CASE WHEN v_col_emit = 'emittente_fiscale_id'
                      THEN (SELECT ef.soggetto_ruolo_id FROM anagrafiche.emittenti_fiscali ef
                             WHERE ef.id = v_emittente)
                      ELSE v_emittente END;
  SELECT s.ragione_sociale_completa INTO v_nome_atteso
    FROM anagrafiche.soggetti_ruoli sr
    JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
   WHERE sr.id = CASE WHEN v_col_emit = 'emittente_fiscale_id'
                      THEN (SELECT ef.soggetto_ruolo_id FROM anagrafiche.emittenti_fiscali ef
                             WHERE ef.id = v_atteso)
                      ELSE v_atteso END;
  v_utente := script.fn_utente_di_sessione('script.trgfn_doc_guard_emittente_ba');
  SELECT ba.codice INTO v_ba_codice
    FROM anagrafiche.billing_account ba
   WHERE ba.id = v_ba
     AND (v_utente IS NULL OR script.fn_scope_ef_whitelist_via_efba(v_utente, ba.id));

  v_contesto := jsonb_build_object(
      'tabella',             TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
      'id',                  v_new -> 'id',
      'billing_account_id',  v_ba,
      'colonna',             v_col_emit,
      'emittente',           v_emittente,
      'emittente_atteso',    v_atteso);
  -- `campo` solo se l'errore e' di una persona: su un TECNICO
  -- (la commessa) non c'e' un campo da accendere.
  IF EXISTS (SELECT 1 FROM config.codici_errore ce
              WHERE ce.codice = v_codice AND ce.classe <> 'TECNICO') THEN
    v_contesto := v_contesto || jsonb_build_object('campo', v_col_emit);
  END IF;

  PERFORM script.fn_log_and_raise_error(
    'database', TG_NAME::text, v_codice,
    v_contesto,
    NULL::uuid,
    v_documento,
    COALESCE(v_nome,        '#' || COALESCE(v_emittente::text, '?')),
    COALESCE(v_nome_atteso, '#' || COALESCE(v_atteso::text, '?')),
    COALESCE(v_ba_codice,   '#' || v_ba::text));
  -- fn_log_and_raise_error solleva: non si arriva qui.
  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_doc_guard_emittente_ba()
IS 'Guard di riga dei documenti di vendita: l''emittente della riga e'' quello che il suo billing account risolve (anagrafiche.fn_get_emittente_fiscale_pk per emittente_fiscale_id, anagrafiche.fn_get_emittente_fiscale_id per emittente_soggetto_ruolo_id); altrimenti solleva il codice d''errore del montaggio, con l''etichetta e l''identificativo del documento, i nomi delle due aziende e il codice del billing account (solo se il conto e'' nel perimetro di chi agisce: script.fn_scope_ef_whitelist_via_efba). Billing account nullo: passa. Montato BEFORE INSERT OR UPDATE OF billing_account_id, <colonna dell''emittente> FOR EACH ROW con TG_ARGV = (colonna dell''emittente, codice d''errore). L''etichetta e la colonna che identifica il documento sono config.sorgenti.etichetta e label_selector della sorgente della tabella (target_table = TG_RELID); su una tabella che non e'' una sorgente le porta il montaggio, come terzo e quarto argomento. Un montaggio diverso, o due sorgenti sulla stessa tabella, alza E_DOC_RIGHE_LOCK_MONTAGGIO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
