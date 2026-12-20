{% include-markdown "it/dbzero/config/manual/fn_resolve_email_template.md" %}
# ⚙️ Funzione `fn_resolve_email_template`

```sql
CREATE FUNCTION fn_resolve_email_template(p_codice character varying, p_unita_organizzativa_id integer, p_tipo_prestazione_id integer, p_lingua character varying, p_sorgente_tipo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_resolve_email_template(p_codice character varying, p_unita_organizzativa_id integer DEFAULT NULL::integer, p_tipo_prestazione_id integer DEFAULT NULL::integer, p_lingua character varying DEFAULT 'it'::character varying, p_sorgente_tipo_id bigint DEFAULT NULL::bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_result jsonb;  -- l'oggetto reso: una composizione, non una colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Sceglie il testo di una mail dato il codice e le
    --   dimensioni della scelta: tipo di documento, reparto,
    --   tipo di prestazione, lingua.
    --
    -- Regole:
    --   - una riga vale quando ogni sua dimensione valorizzata
    --     e' quella chiesta; una dimensione vuota vale per tutti;
    --   - vince la piu' specifica: lingua chiesta, poi tipo di
    --     documento, poi reparto, poi tipo di prestazione;
    --   - il ripiego di lingua e' l'italiano, solo sulle righe
    --     senza reparto e senza tipo di prestazione;
    --   - l'unicita' della tabella (un valore mancante conta
    --     come un valore) da' una riga sola per combinazione:
    --     l'ordine non ha pari.
    --
    -- ⚠️ p_codice resta character varying nudo: il codice in
    --   maiuscolo puo' allungarsi (ss) e superare la larghezza
    --   della colonna, e ancorarlo darebbe 22001 dove la
    --   risposta giusta e' «nessun template».
    -- =========================================================
    IF p_codice IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT jsonb_build_object(
               'id',                    et.id,
               'codice',                et.codice,
               'oggetto',               et.oggetto,
               'corpo_html',            et.corpo_html,
               'corpo_testo',           et.corpo_testo,
               'variabili_disponibili', et.variabili_disponibili,
               'lingua',                et.lingua)
      INTO v_result
      FROM config.email_template et
     WHERE et.codice = script.fn_codice_normalizzato(p_codice)
       AND et.attivo
       AND (et.sorgente_tipo_id IS NULL
            OR et.sorgente_tipo_id = p_sorgente_tipo_id)
       AND (et.unita_organizzativa_id IS NULL
            OR et.unita_organizzativa_id = p_unita_organizzativa_id)
       AND (et.tipo_prestazione_id IS NULL
            OR et.tipo_prestazione_id = p_tipo_prestazione_id)
       AND (et.lingua = p_lingua
            OR (et.lingua = 'it'
                AND et.unita_organizzativa_id IS NULL
                AND et.tipo_prestazione_id IS NULL))
     ORDER BY (et.lingua = p_lingua) DESC,
              (et.sorgente_tipo_id IS NOT NULL) DESC,
              (et.unita_organizzativa_id IS NOT NULL) DESC,
              (et.tipo_prestazione_id IS NOT NULL) DESC
     LIMIT 1;

    RETURN v_result;
END;
$function$

COMMENT ON FUNCTION config.fn_resolve_email_template(p_codice character varying, p_unita_organizzativa_id integer, p_tipo_prestazione_id integer, p_lingua character varying, p_sorgente_tipo_id bigint)
IS 'Sceglie il testo di una mail dato il codice del template e le dimensioni della scelta: tipo di documento, reparto, tipo di prestazione, lingua. Una riga di config.email_template vale per una richiesta quando ogni sua dimensione valorizzata e'' quella chiesta; una dimensione vuota sulla riga vale per tutti. Fra le righe che valgono vince la piu'' specifica, in quest''ordine: prima la lingua chiesta, poi il tipo di documento, poi il reparto, poi il tipo di prestazione. Il tipo di documento viene prima del reparto: il testo parla del documento, e un reparto che ha il suo testo generico non copre quello scritto per la fattura o per il preventivo. Se nella lingua chiesta non c''e'' niente, il ripiego e'' l''italiano, e solo sulle righe senza reparto e senza tipo di prestazione: quella del tipo di documento, poi quella generica. Le righe spente non contano. Il codice si confronta normalizzato (script.fn_codice_normalizzato), perche'' la tabella lo salva in maiuscolo. Rende un oggetto con id, codice, oggetto, corpo_html, corpo_testo, variabili_disponibili, lingua; NULL se nessuna riga vale o se il codice manca. Il tipo di documento e'' l''ultimo argomento e ha un default: chi non spedisce un documento chiama con i primi quattro e riceve solo righe senza tipo. Non rende il testo: le variabili le sostituisce chi compone la mail.';
```

</div>

---
{% include-markdown "signature-core.md" %}
