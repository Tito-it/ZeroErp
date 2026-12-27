{% include-markdown "it/dbzero/script/manual/fn_log_and_raise_error.md" %}
# ⚙️ Funzione `fn_log_and_raise_error`

```sql
CREATE FUNCTION fn_log_and_raise_error(p_area text, p_function_name text, p_error_code text, p_context jsonb, p_tx_id uuid, VARIADIC p_valori text[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_log_and_raise_error(p_area text, p_function_name text, p_error_code text, p_context jsonb, p_tx_id uuid, VARIADIC p_valori text[])
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_msg    config.messaggi_errore.messaggio%TYPE;
    v_detail config.messaggi_errore.causa%TYPE;
    v_hint   config.messaggi_errore.soluzione%TYPE;
    -- ⚠️ `text` esplicito, e non e' una dimenticanza: v_campo NON e' il valore
    --    di una colonna, e' il NOME di una colonna — un identificatore che
    --    esce sul canale COLUMN. Non c'e' niente da ancorare.
    v_campo  text;
    -- text: il testo dell'errore di format(), nessuna colonna lo porta
    v_errore_composizione text;
    -- ── Il BERSAGLIO (23-08-2026). Vedi il punto 4. ──
    -- ⚠️ Tutti e quattro a tipo esplicito, per la stessa ragione di v_campo:
    --    non riflettono nessuna colonna. `v_bers_forma` e' l'esito di
    --    jsonb_typeof, `v_bersaglio` e' la forma compatta che esce nel canale
    --    dell'eccezione (una stringa costruita qui, che in nessuna tabella
    --    esiste), e gli altri due sono CONTEGGI.
    v_bers_forma text;
    v_bersaglio  text;
    v_bers_tot   integer;
    v_bers_ok    integer;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Registra l'errore e solleva RAISE EXCEPTION con messaggio,
    --   DETAIL (causa) e HINT (soluzione) nella lingua di sessione.
    --   Escono anche tre campi strutturati: il CODICE (CONSTRAINT),
    --   il CAMPO (COLUMN, blocco 3) e il BERSAGLIO (DATATYPE,
    --   blocco 4).
    -- =========================================================

    -- 1) Logging (non loc-sensitive).
    PERFORM script.fn_log_error_only(
        p_area, p_function_name, p_error_code,
        p_context, p_tx_id, VARIADIC p_valori
    );

    -- 2) La frase, la causa e la soluzione, dal building block che la
    --    compone anche quando si rilegge il registro.
    SELECT c.messaggio, c.causa, c.soluzione, c.errore_composizione
      INTO v_msg, v_detail, v_hint, v_errore_composizione
      FROM script.fn_messaggio_errore_composto(p_error_code, p_valori) c;

    -- ⛔ I valori non bastano ai segnaposto: il messaggio e' il modello com'e'
    --    e l'errore di dominio parte lo stesso, col suo codice. Non diventa
    --    silenzioso: W_MESSAGGIO_ARITA si LOGGA e non si solleva mai
    --    (controllo (E) di scripts/sql/guardrail_codice_errore_strutturato.sql).
    --    Il presidio statico e' il test 5 di
    --    db/pgtap/script/test-catalogo-messaggi-errore-completo.sql.
    IF v_errore_composizione IS NOT NULL THEN
        PERFORM script.fn_log_error_only(
            p_area,
            p_function_name,
            'W_MESSAGGIO_ARITA',
            coalesce(p_context, '{}'::jsonb) || jsonb_build_object(
                'codice_atteso',  p_error_code,
                'valori_passati', coalesce(array_length(p_valori, 1), 0),
                'errore_format',  v_errore_composizione
            ),
            p_tx_id,
            VARIADIC ARRAY[]::text[]
        );
    END IF;

    -- 3) Il NOME DEL CAMPO da correggere, se chi solleva
    --    l'ha messo nel contesto sotto la chiave 'campo'.
    --
    --    ⚠️ Passa dal context e NON da un parametro nuovo perche'
    --    la firma finisce con VARIADIC: un parametro dopo di
    --    essa PostgreSQL lo rifiuta, e uno PRIMA — anche con
    --    DEFAULT — si mangerebbe in silenzio il primo valore di
    --    973 punti di chiamata. Verificato eseguendolo.
    --
    --    ⚠️ Si legge SOLO 'campo', mai 'valore': nei context c'e'
    --    spesso anche quello che l'operatore ha scritto, e non ha
    --    motivo di tornare indietro.
    --
    --    ⚠️ E deve SEMBRARE un identificatore. I context li scrive
    --    chi solleva, ma una chiave costruita a runtime
    --    rimanderebbe al client testo altrui. E' la simmetrica
    --    della regex che il backend applica sul suo lato: le due
    --    meta' dello stesso canale vanno guardate uguale.
    --
    --    ⭐ 08-08-2026, RIPIEGO SU 'parametro'. Misurato: la chiave
    --    'campo' e' usata in 8 punti, ma **'parametro' in 225, su
    --    111 funzioni** — e porta il nome del parametro plpgsql
    --    (`jsonb_build_object('parametro','p_cognome')`). E' la
    --    convenzione vera di questa casa, gia' scritta ovunque e
    --    mai trasmessa. Derivarla qui copre **217 dei 380 punti**
    --    che il frontend potrebbe evidenziare, **senza toccarne
    --    nessuno**.
    --
    --    Il prefisso `p_` lo togliamo QUI e non lato backend: e'
    --    una convenzione di denominazione del plpgsql, non un dato
    --    del client. Farla arrivare al frontend vorrebbe dire
    --    mettere una regola del database dentro alla pagina.
    --
    --    ⚠️ Precedenza a 'campo': e' l'override esplicito per
    --    quando il campo del form NON si chiama come il parametro.
    --    Se vincesse 'parametro' l'override non servirebbe a niente.
    --
    --    ⚠️ Molti parametri sono `*_id` interni e non campi di un
    --    form: li' il client non trova l'input e non evidenzia
    --    nulla — **inerte, non sbagliato**. E' il prezzo accettato
    --    per non fare 217 giudizi a mano.
    v_campo := nullif(btrim(coalesce(p_context ->> 'campo', '')), '');
    IF v_campo IS NULL THEN
        v_campo := nullif(btrim(coalesce(p_context ->> 'parametro', '')), '');
        v_campo := nullif(regexp_replace(coalesce(v_campo, ''), '^p_', ''), '');
    END IF;
    IF v_campo IS NOT NULL AND v_campo !~ '^[a-z_][a-z0-9_]{0,63}$' THEN
        v_campo := NULL;
    END IF;

    -- 4) IL BERSAGLIO: su quale cosa e' successo.
    --
    --    ⭐ IL PRINCIPIO, che e' tutto il cantiere: la FRASE e' per la
    --       persona, il BERSAGLIO e' per l'interfaccia. Chi solleva scrive
    --       l'array UNA volta nel context; di li' escono due proiezioni —
    --       quella ricca resta in dbops.error_log per chi diagnostica, quella
    --       compatta viaggia nel canale per chi deve disegnare un pulsante.
    --       Non sono due verita': e' la stessa, letta da due lettori.
    --
    --    Forma attesa nel context (array SEMPRE, anche con un elemento solo):
    --       'bersaglio', jsonb_build_array(
    --            jsonb_build_object('tipo', 'FATTURA', 'id', v_id::text))
    --    Forma che esce nel canale:  FATTURA:835,FATTURA:820
    --
    --    ⚠️ SI VALIDA LA FORMA, NON IL VOCABOLARIO. Nessuna lettura di
    --       config.tipi_entita: sarebbe una query dentro il percorso
    --       d'errore, cioe' una dipendenza in piu' proprio dove non se ne
    --       vogliono. Che il tipo esista a catalogo lo dice la CI
    --       (dbops.vw_bersagli_non_dichiarati), che e' dove un errore di
    --       programmazione va scoperto.
    --
    --    ⛔ E NON PUO' FAR FALLIRE NIENTE. E' la stessa lezione del 18-08 sul
    --       ripiego della format(): la funzione che serve a RIPORTARE un
    --       errore non puo' essere quella che lo distrugge. Un bersaglio
    --       storto lascia il canale vuoto e scrive W_BERSAGLIO_MALFORMATO nel
    --       log — un W_ che si LOGGA e non si solleva mai.
    --
    --    ⚠️ Il tetto di cinque non e' un difetto e non si segnala: oltre, il
    --       frontend non disegna piu' un gesto ma un elenco, e QUANTI sono lo
    --       dice gia' la frase (i messaggi che ne hanno tanti portano il
    --       conteggio in un %s).
    v_bers_forma := jsonb_typeof(p_context -> 'bersaglio');

    IF v_bers_forma IS NOT NULL THEN
        IF v_bers_forma = 'array' THEN
            BEGIN
                SELECT count(*),
                       count(*) FILTER (WHERE x.valido),
                       string_agg(x.tipo || ':' || x.id, ',' ORDER BY x.ord)
                           FILTER (WHERE x.valido AND x.ord <= 5)
                  INTO v_bers_tot, v_bers_ok, v_bersaglio
                  FROM (SELECT e.value ->> 'tipo' AS tipo,
                               e.value ->> 'id'   AS id,
                               e.ord,
                               (    e.value ->> 'tipo' ~ '^[A-Z][A-Z0-9_]{0,30}$'
                                AND coalesce(e.value ->> 'id', '') ~ '^[0-9a-fA-F-]{1,36}$'
                               ) AS valido
                          FROM jsonb_array_elements(p_context -> 'bersaglio')
                               WITH ORDINALITY AS e(value, ord)) x;
            EXCEPTION WHEN OTHERS THEN
                -- Qualunque cosa sia andata storta leggendo il context, il
                -- bersaglio si perde e l'errore di dominio parte lo stesso.
                v_bersaglio := NULL;
                v_bers_tot  := NULL;
                v_bers_ok   := NULL;
            END;
        END IF;

        -- La chiave c'e' ma non dice niente di utilizzabile: elemento
        -- scartato per forma, oggetto nudo invece dell'array, array vuoto.
        IF v_bersaglio IS NULL OR coalesce(v_bers_ok, 0) < coalesce(v_bers_tot, 1) THEN
            PERFORM script.fn_log_error_only(
                p_area,
                p_function_name,
                'W_BERSAGLIO_MALFORMATO',
                coalesce(p_context, '{}'::jsonb) || jsonb_build_object(
                    'codice_atteso',   p_error_code,
                    'bersaglio_forma', coalesce(v_bers_forma, 'assente'),
                    'bersaglio_letti', coalesce(v_bers_tot, 0),
                    'bersaglio_validi', coalesce(v_bers_ok, 0)
                ),
                p_tx_id,
                VARIADIC ARRAY[]::text[]);
        END IF;
    END IF;

    -- 5) Sollevamento eccezione con DETAIL/HINT localizzati.
    --
    --    CONSTRAINT porta il CODICE di dominio: e' l'unico campo
    --    strutturato che il backend puo' leggere senza fare
    --    parsing del testo. Il codice NON compare nel messaggio,
    --    ed e' una scelta: il messaggio e' per l'utente.
    --
    --    COLUMN porta il NOME DEL CAMPO da correggere. Contratto
    --    gemello: «P0001 + COLUMN valorizzato = il campo che
    --    l'operatore deve correggere».
    --
    --    ⚠️ CONTRATTO — «P0001 + CONSTRAINT valorizzato = errore
    --    di dominio». ERRCODE e' gia' il default: e' esplicito
    --    per dichiararlo. Il backend NON puo' fidarsi del campo
    --    fuori da P0001, perche' su una violazione di vincolo
    --    vera (classe 23xxx) `constraint_name` contiene il nome
    --    del vincolo DB (`uq_...`, `fk_...`).
    --
    --    DATATYPE porta il BERSAGLIO: su quali entita' l'errore
    --    si riferisce, nella forma TIPO:id[,TIPO:id]. Contratto
    --    gemello degli altri due, e terzo in tre mosse.
    --
    --    ⚠️ Questo e' l'UNICO posto autorizzato a scrivere
    --    CONSTRAINT, COLUMN e DATATYPE in un RAISE. Presidiato in CI da
    --    scripts/sql/guardrail_codice_errore_strutturato.sql,
    --    controlli (A) e (F): se un altro RAISE usa gli stessi
    --    canali per altro, il backend si fiderebbe di un campo
    --    scritto da qualcun altro — e nel caso di COLUMN
    --    evidenzierebbe il campo SBAGLIATO, che e' peggio che
    --    non evidenziarne nessuno.
    --
    --    ⚠️ Se p_error_code (o il campo) e' NULL il canale esce
    --    come STRINGA VUOTA, non NULL (verificato). Succede nelle
    --    guard che passano `v_motivi -> 0 ->> 'codice'`: lato
    --    backend la lettura deve fare `... or None` per ricadere
    --    sulla regex invece di propagare un valore vuoto.
    RAISE EXCEPTION '%', v_msg
        USING ERRCODE    = 'P0001',
              DETAIL     = coalesce(v_detail, ''),
              HINT       = coalesce(v_hint, ''),
              CONSTRAINT = p_error_code,
              COLUMN     = coalesce(v_campo, ''),
              DATATYPE   = coalesce(v_bersaglio, '');
END;
$function$

COMMENT ON FUNCTION script.fn_log_and_raise_error(p_area text, p_function_name text, p_error_code text, p_context jsonb, p_tx_id uuid, VARIADIC p_valori text[])
IS 'Registra un errore di dominio (script.fn_log_error_only) e lo solleva. Il messaggio, la causa (DETAIL) e la soluzione (HINT) vengono da script.fn_messaggio_errore_composto, nella lingua di sessione. SQLSTATE P0001, e tre campi strutturati: CONSTRAINT porta il codice; COLUMN il campo da correggere, da p_context->>''campo'' o, in ripiego, da p_context->>''parametro'' senza il prefisso p_, solo se sembra un identificatore; DATATYPE il bersaglio, da p_context->''bersaglio'' (array di {tipo,id}) nella forma TIPO:id[,TIPO:id], al massimo cinque. E'' la sola sede che scrive quei tre campi (scripts/sql/guardrail_codice_errore_strutturato.sql). Il codice non compare nel messaggio. Niente di cio'' che va storto nel comporre distrugge l''errore: valori che non bastano ai segnaposto lasciano il modello com''e'' e registrano W_MESSAGGIO_ARITA; un bersaglio malformato lascia il campo vuoto e registra W_BERSAGLIO_MALFORMATO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
