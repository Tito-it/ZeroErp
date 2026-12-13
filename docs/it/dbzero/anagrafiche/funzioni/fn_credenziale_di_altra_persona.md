{% include-markdown "it/dbzero/anagrafiche/manual/fn_credenziale_di_altra_persona.md" %}
# ⚙️ Funzione `fn_credenziale_di_altra_persona`

```sql
CREATE FUNCTION fn_credenziale_di_altra_persona(p_auth_user_id integer, p_soggetto_id uuid, p_codice_fiscale text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_credenziale_di_altra_persona(p_auth_user_id integer, p_soggetto_id uuid, p_codice_fiscale text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_cf   anagrafiche.soggetti.codice_fiscale%TYPE;
    v_tipo config.tipi_soggetto_dettaglio.tipo_soggetto_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   La credenziale p_auth_user_id ha una veste su una persona
    --   fisica diversa dalla persona indicata? La persona e' il
    --   soggetto p_soggetto_id, se c'e'; altrimenti il codice
    --   fiscale p_codice_fiscale (il soggetto non c'e' ancora).
    --
    -- Regole:
    --   - stesso soggetto: stessa persona;
    --   - altro soggetto, codice fiscale su tutti e due: decide
    --     il codice fiscale (il privato e la sua ditta
    --     individuale sono la stessa persona);
    --   - altro soggetto, un codice che manca: un'altra persona;
    --   - il soggetto indicato non e' una persona fisica: false,
    --     non si sa dire (decide il consenso).
    -- =========================================================
    IF p_soggetto_id IS NOT NULL THEN
        SELECT s.codice_fiscale, tsd.tipo_soggetto_id
          INTO v_cf, v_tipo
          FROM anagrafiche.soggetti s
          LEFT JOIN config.tipi_soggetto_dettaglio tsd ON tsd.id = s.tipo_soggetto_dettaglio_id
         WHERE s.id = p_soggetto_id;
        IF v_tipo IS DISTINCT FROM 'PF' THEN
            RETURN false;
        END IF;
    ELSE
        v_cf := p_codice_fiscale;
    END IF;
    v_cf := NULLIF(upper(btrim(v_cf)), '');

    RETURN EXISTS (
        SELECT 1
          FROM anagrafiche.identita_digitali idg
          JOIN anagrafiche.soggetti_ruoli sr      ON sr.id  = idg.soggetto_ruolo_id
          JOIN anagrafiche.soggetti s             ON s.id   = sr.soggetto_id
          JOIN config.tipi_soggetto_dettaglio tsd ON tsd.id = s.tipo_soggetto_dettaglio_id
         WHERE idg.auth_user_id = p_auth_user_id
           AND tsd.tipo_soggetto_id = 'PF'
           AND s.id IS DISTINCT FROM p_soggetto_id
           AND (CASE WHEN v_cf IS NOT NULL AND NULLIF(btrim(s.codice_fiscale), '') IS NOT NULL
                     THEN upper(btrim(s.codice_fiscale)) <> v_cf
                     ELSE true
                END));
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_credenziale_di_altra_persona(p_auth_user_id integer, p_soggetto_id uuid, p_codice_fiscale text)
IS 'La credenziale ha una veste su una persona fisica diversa dalla persona indicata? La persona e'' il soggetto, se c''e'', altrimenti il codice fiscale (il soggetto non c''e'' ancora). Sullo stesso soggetto e'' la stessa persona; su un altro soggetto decide il codice fiscale quando ce l''hanno tutti e due (il privato e la sua ditta individuale sono la stessa persona), e quando un codice manca due soggetti diversi sono due persone. Se il soggetto indicato non e'' una persona fisica (il referente di una societa'') risponde false: non si sa dire, e decide il consenso. La usano il guard anagrafiche.fn_guard_credenziale_stessa_persona e la decisione della conferma di una domanda d''iscrizione (anagrafiche.fn_esito_conferma_iscrizione), che senza soggetto le passa il codice fiscale della domanda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
