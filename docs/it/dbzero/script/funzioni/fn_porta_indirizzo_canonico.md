# ⚙️ Funzione `fn_porta_indirizzo_canonico`

```sql
CREATE FUNCTION fn_porta_indirizzo_canonico(p_indirizzo text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_porta_indirizzo_canonico(p_indirizzo text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
DECLARE
    v_resto    text;  -- l'indirizzo mentre si toglie cio' che non conta
    v_host     text;
    v_percorso text;
BEGIN
    v_resto := lower(btrim(p_indirizzo));
    IF v_resto IS NULL OR v_resto = '' THEN
        RETURN NULL;
    END IF;

    -- Schema, query e frammento non sono l'indirizzo della porta.
    v_resto := regexp_replace(v_resto, '^[a-z][a-z0-9+.-]*://', '');
    v_resto := regexp_replace(v_resto, '[?#].*$', '');

    -- L'host e' tutto fino alla prima barra; il resto e' il percorso.
    v_host     := split_part(v_resto, '/', 1);
    v_percorso := substr(v_resto, length(v_host) + 1);

    v_host := regexp_replace(v_host, ':[0-9]*$', '');  -- la porta TCP
    v_host := regexp_replace(v_host, '\.$', '');       -- il punto finale del nome
    v_host := regexp_replace(v_host, '^www\.', '');    -- www.x.it = x.it

    v_percorso := regexp_replace(v_percorso, '/{2,}', '/', 'g');
    v_percorso := regexp_replace(v_percorso, '/$', '');

    -- Etichette [a-z0-9-], senza trattino in testa o in coda; niente @.
    IF v_host !~ '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*$' THEN
        RETURN NULL;
    END IF;
    -- I caratteri di un segmento di percorso (RFC 3986), senza «.» e «..».
    IF v_percorso !~ '^(/[a-z0-9._~%!$&''()*+,;=:@-]+)*$'
       OR v_percorso ~ '/\.{1,2}(/|$)' THEN
        RETURN NULL;
    END IF;
    IF length(v_host || v_percorso) > 255 THEN
        RETURN NULL;
    END IF;

    RETURN v_host || v_percorso;
END;
$function$

COMMENT ON FUNCTION script.fn_porta_indirizzo_canonico(p_indirizzo text)
IS 'La forma canonica dell''indirizzo della porta di un''azienda (un host, o un host piu'' un percorso): minuscolo; senza schema, query e frammento; host senza porta TCP, senza punto finale e senza «www.» in testa; percorso senza barre doppie, senza barra finale e senza segmenti «.» o «..»; al massimo 255 caratteri. NULL se l''indirizzo non ha questa forma (vuoto, spazi, credenziali nell''host, caratteri fuori dalle etichette di un nome). Sede unica: la usano il CHECK di anagrafiche.emittenti_fiscali_porte, i verbi che la scrivono e script.fn_azienda_della_porta. IMMUTABLE, non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
