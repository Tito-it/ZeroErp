# ⚙️ Funzione `trgfn_email_allegato_guard_solo_bozza`

```sql
CREATE FUNCTION trgfn_email_allegato_guard_solo_bozza()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_email_allegato_guard_solo_bozza()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$

DECLARE
  v_riga      config.email_allegato%ROWTYPE;   -- NEW, o OLD sul DELETE
  -- ⚠️ bigint[] nudo: `%TYPE[]` non e' sintassi PostgreSQL. E' un
  --   array di config.email_outbox.id (bigint).
  v_bozze     bigint[];                         -- una, due se cambia bozza
  v_bozza_id  config.email_outbox.id%TYPE;
  v_stato     text;   -- dal lettore: RETURNS TABLE(stato text, ...)
  v_etichetta text;   -- idem
  v_verbo     text;   -- la frase per l'operatore, non una colonna
  v_fuori     text[]; -- le colonne fuori dal confronto fra OLD e NEW
BEGIN
  -- =========================================================
  -- Scopo:
  --   Gli allegati di una mail si aggiungono, modificano e
  --   tolgono SOLO finche' la mail e' una bozza DRAFT, e un
  --   allegato legato a una riga del registro e' storia di quel
  --   tentativo: non si tocca piu', in nessuno stato della bozza.
  --
  --   ⭐ Due porte, tutte e due sull'istante dell'invio:
  --     · la riga del registro si SCRIVE su un allegato di
  --       bozza (UPDATE del solo email_log_id, da vuoto), se e'
  --       la riga di quella bozza e la bozza e' in invio;
  --     · un allegato NASCE sul registro, come copia, se la
  --       riga non e' mai stata tentata e la sua bozza e' in
  --       invio.
  --     Decide config.fn_email_log_aperto_agli_allegati, che
  --     legge registro e bozza da proprietario.
  -- =========================================================
  IF TG_OP = 'DELETE' THEN
    v_riga := OLD;
  ELSE
    v_riga := NEW;
  END IF;

  v_verbo := CASE TG_OP
               WHEN 'INSERT' THEN 'aggiungere'
               WHEN 'UPDATE' THEN 'modificare'
               ELSE               'togliere'
             END;

  -- Fuori dal confronto le tecniche e le generate (vuote in NEW,
  -- in un BEFORE): script.fn_colonne_fuori_confronto.
  IF TG_OP = 'UPDATE' THEN
    v_fuori := script.fn_colonne_fuori_confronto(TG_RELID);
  END IF;

  -- ── L'allegato di un tentativo: e' storia ─────────────
  -- Vale prima di ogni altra cosa, anche a bozza DRAFT: dopo un
  -- invio fallito la bozza torna modificabile, il tentativo no.
  IF TG_OP <> 'INSERT' AND OLD.email_log_id IS NOT NULL THEN
    -- Il salvataggio che riscrive la riga uguale non cambia niente.
    IF TG_OP = 'UPDATE'
       AND (to_jsonb(NEW) - v_fuori) = (to_jsonb(OLD) - v_fuori) THEN
      RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
      'config', TG_NAME::text, 'E_EMAIL_ALLEGATO_DI_UN_TENTATIVO',
      jsonb_build_object('table',        TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'id',           OLD.id,
                         'email_log_id', OLD.email_log_id,
                         'operazione',   TG_OP),
      NULL::uuid,
      OLD.nome_file,
      v_verbo);
  END IF;

  -- ── La riga del registro scritta su un allegato di bozza ──
  -- Solo email_log_id, da vuoto a un valore. Che quella riga sia
  -- della stessa bozza, in invio, lo dice il lettore: senza, chi
  -- vede la riga del registro di una mail gia' partita le
  -- aggiungerebbe un allegato.
  -- ⚠️ Ogni UPDATE che scrive email_log_id passa di qui, anche
  --   quello che insieme cambia altro: a bozza DRAFT il ramo
  --   piu' sotto lo lascerebbe passare, con una riga del
  --   registro qualunque.
  IF TG_OP = 'UPDATE' AND NEW.email_log_id IS NOT NULL THEN
    IF (to_jsonb(NEW) - 'email_log_id' - v_fuori)
         = (to_jsonb(OLD) - 'email_log_id' - v_fuori)
       AND NEW.email_outbox_id IS NOT NULL
       AND config.fn_email_log_aperto_agli_allegati(NEW.email_log_id, NEW.email_outbox_id) THEN
      RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
      'config', TG_NAME::text, 'E_EMAIL_ALLEGATO_NON_BOZZA',
      jsonb_build_object('table',           TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'id',              NEW.id,
                         'email_outbox_id', NEW.email_outbox_id,
                         'email_log_id',    NEW.email_log_id,
                         'operazione',      TG_OP),
      NULL::uuid,
      'La mail',
      'registrata nel log, e non in invio da questa bozza',
      v_verbo);
  END IF;

  -- ── L'allegato che nasce sul registro: la copia ───────
  IF TG_OP = 'INSERT' AND NEW.email_log_id IS NOT NULL THEN
    IF NEW.email_outbox_id IS NULL
       AND config.fn_email_log_aperto_agli_allegati(NEW.email_log_id, NULL) THEN
      RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
      'config', TG_NAME::text, 'E_EMAIL_ALLEGATO_NON_BOZZA',
      jsonb_build_object('table',           TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                         'id',              NEW.id,
                         'email_outbox_id', NEW.email_outbox_id,
                         'email_log_id',    NEW.email_log_id,
                         'operazione',      TG_OP),
      NULL::uuid,
      'La mail',
      'registrata nel log, senza bozza',
      v_verbo);
  END IF;

  -- ── Le bozze da guardare ──────────────────────────────
  -- Su UPDATE anche quella di provenienza: spostare un allegato
  -- da una mail in invio a una bozza e' comunque toccare la
  -- mail in invio.
  v_bozze := ARRAY[]::bigint[];
  IF TG_OP = 'UPDATE' AND OLD.email_outbox_id IS NOT NULL THEN
    v_bozze := v_bozze || OLD.email_outbox_id;
  END IF;
  IF v_riga.email_outbox_id IS NOT NULL
     AND NOT (v_riga.email_outbox_id = ANY (v_bozze)) THEN
    v_bozze := v_bozze || v_riga.email_outbox_id;
  END IF;

  FOREACH v_bozza_id IN ARRAY v_bozze LOOP
    v_stato := NULL;
    v_etichetta := NULL;

    SELECT t.stato, t.etichetta
      INTO v_stato, v_etichetta
      FROM script.fn_get_stato_testata_documento('EMAIL', v_bozza_id) AS t;

    -- Assente: CASCADE dalla bozza (gia' ammesso solo in DRAFT
    -- dal guard della bozza), o FK che parlera'. Si passa.
    CONTINUE WHEN v_stato IS NULL;

    IF v_stato <> 'DRAFT' THEN
      PERFORM script.fn_log_and_raise_error(
        'config', TG_NAME::text, 'E_EMAIL_ALLEGATO_NON_BOZZA',
        jsonb_build_object('table',           TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                           'id',              v_riga.id,
                           'email_outbox_id', v_bozza_id,
                           'stato',           v_stato,
                           'operazione',      TG_OP),
        NULL::uuid,
        v_etichetta,
        v_stato,
        v_verbo);
    END IF;
  END LOOP;

  RETURN v_riga;
END;
$function$

COMMENT ON FUNCTION config.trgfn_email_allegato_guard_solo_bozza()
IS 'Gli allegati di una mail si aggiungono, modificano e tolgono solo finche'' la sua bozza (config.email_outbox) e'' DRAFT, e un allegato legato a una riga del registro (config.email_log) e'' storia di quel tentativo: non si modifica, non si sposta e non si toglie, nemmeno quando la bozza torna DRAFT dopo un invio fallito (E_EMAIL_ALLEGATO_DI_UN_TENTATIVO). Due porte, sull''istante dell''invio, decise da config.fn_email_log_aperto_agli_allegati: la riga del registro si scrive su un allegato di bozza una volta sola (UPDATE del solo email_log_id, da vuoto), se e'' la riga di quella bozza e la bozza e'' in invio; un allegato nasce direttamente sul registro, come copia, se la riga non e'' mai stata tentata e la sua bozza e'' in invio. Al nuovo invio gli allegati si copiano, non si spostano: ogni tentativo tiene i suoi. Bozza assente = CASCADE dalla bozza (ammesso solo in DRAFT da vendite.trgfn_doc_guard_delete_solo_bozza) o FK che parlera'': passa. Lo stato della bozza si legge da script.fn_get_stato_testata_documento, col codice di sorgente EMAIL, e il registro dal suo lettore: tutti e due SECURITY DEFINER, perche'' bozza e registro hanno la row level security. Il confronto fra la riga di prima e quella nuova lascia fuori script.fn_colonne_fuori_confronto. Codici: E_EMAIL_ALLEGATO_NON_BOZZA, E_EMAIL_ALLEGATO_DI_UN_TENTATIVO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
