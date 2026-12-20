{% include-markdown "it/dbzero/script/manual/fn_porta_url_canonico.md" %}
# ⚙️ Funzione `fn_porta_url_canonico`

```sql
CREATE FUNCTION fn_porta_url_canonico(p_url text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_porta_url_canonico(p_url text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
DECLARE
    -- I pezzi di una stringa mentre si scompone: nessuno e' il riflesso di una colonna.
    v_resto    text;  -- l'indirizzo mentre si toglie cio' che non conta
    v_schema   text;  -- http o https
    v_autorita text;  -- host e porta TCP
    v_host     text;  -- il nome, minuscolo
    v_porta    text;  -- la porta TCP, in cifre
    v_percorso text;  -- cio' che segue l'host
    v_url      text;  -- il risultato, prima della verifica
BEGIN
    v_resto := btrim(p_url);
    IF v_resto IS NULL OR v_resto = '' THEN
        RETURN NULL;
    END IF;

    -- Lo schema: http o https; senza, https.
    v_schema := lower(substring(v_resto from '^([A-Za-z][A-Za-z0-9+.-]*)://'));
    IF v_schema IS NULL THEN
        v_schema := 'https';
    ELSE
        v_resto := substr(v_resto, length(v_schema) + 4);
    END IF;
    IF v_schema NOT IN ('http', 'https') THEN
        RETURN NULL;
    END IF;

    -- Query e frammento non sono l'indirizzo della porta.
    v_resto := regexp_replace(v_resto, '[?#].*$', '');

    -- L'autorita' e' tutto fino alla prima barra; il resto e' il percorso.
    v_autorita := split_part(v_resto, '/', 1);
    v_percorso := substr(v_resto, length(v_autorita) + 1);
    v_percorso := regexp_replace(v_percorso, '/{2,}', '/', 'g');
    v_percorso := regexp_replace(v_percorso, '/$', '');

    -- La porta TCP: resta, se non e' quella dello schema.
    v_porta := substring(v_autorita from ':([0-9]+)$');
    v_host  := lower(regexp_replace(v_autorita, ':[0-9]*$', ''));
    v_host  := regexp_replace(v_host, '\.$', '');
    IF v_porta IS NOT NULL THEN
        -- Due IF: un OR non promette l'ordine, e il cast di dodici cifre esploderebbe.
        IF length(v_porta) > 5 THEN
            RETURN NULL;
        END IF;
        IF v_porta::integer NOT BETWEEN 1 AND 65535 THEN
            RETURN NULL;
        END IF;
        v_porta := v_porta::integer::text;
        IF (v_schema = 'https' AND v_porta = '443') OR (v_schema = 'http' AND v_porta = '80') THEN
            v_porta := NULL;
        END IF;
    END IF;

    v_url := v_schema || '://' || v_host || coalesce(':' || v_porta, '') || v_percorso;

    -- Che sia un indirizzo di porta lo dice la forma canonica: una regola sola.
    IF script.fn_porta_indirizzo_canonico(v_url) IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN v_url;
END;
$function$

COMMENT ON FUNCTION script.fn_porta_url_canonico(p_url text)
IS 'La forma dell''indirizzo pubblico di una porta, quello che si mette in un link: schema://host[:porta]/percorso. Schema http o https (senza schema, https; un altro schema: NULL); host minuscolo e senza punto finale, «www.» compreso; la porta TCP resta, tranne 80 per http e 443 per https; il percorso tiene le maiuscole e perde barre doppie, barra finale, query e frammento. NULL se il risultato non e'' un indirizzo di porta per script.fn_porta_indirizzo_canonico (la regola dei caratteri e della lunghezza e'' quella). Sede unica: la usano il CHECK di anagrafiche.emittenti_fiscali_porte e i verbi che la scrivono. IMMUTABLE, non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
