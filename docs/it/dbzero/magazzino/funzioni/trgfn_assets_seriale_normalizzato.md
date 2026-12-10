# ⚙️ Funzione `trgfn_assets_seriale_normalizzato`

```sql
CREATE FUNCTION trgfn_assets_seriale_normalizzato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.trgfn_assets_seriale_normalizzato()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- text: il valore normalizzato deve poter superare la colonna
    v_seriale text;
    v_max     pg_catalog.pg_attribute.atttypmod%TYPE;
BEGIN
    -- Scopo: la matricola si salva nella forma di
    --   script.fn_codice_normalizzato, come ogni codice dell'operatore.
    --   Un UPDATE che non la cambia non la tocca.
    IF NEW.seriale IS NULL
       OR (TG_OP = 'UPDATE' AND NEW.seriale IS NOT DISTINCT FROM OLD.seriale) THEN
        RETURN NEW;
    END IF;

    v_seriale := script.fn_codice_normalizzato(NEW.seriale);

    -- La mappatura completa puo' allungare (ß -> SS): solo allora si guarda
    -- quanto tiene la colonna. varchar(n): atttypmod = n + 4.
    IF char_length(v_seriale) > char_length(NEW.seriale) THEN
        SELECT CASE WHEN a.atttypmod > 4 THEN a.atttypmod - 4 END
          INTO v_max
          FROM pg_catalog.pg_attribute a
         WHERE a.attrelid = TG_RELID
           AND a.attname  = 'seriale'
           AND NOT a.attisdropped;
        IF char_length(v_seriale) > v_max THEN
            PERFORM script.fn_log_and_raise_error(
                'magazzino', 'magazzino.trgfn_assets_seriale_normalizzato',
                'E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO',
                jsonb_build_object('campo', 'seriale',
                                   'tabella', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                                   'codice', NEW.seriale,
                                   'codice_normalizzato', v_seriale,
                                   'lunghezza_massima', v_max),
                NULL::uuid,
                NEW.seriale::text, v_seriale, v_max::text);
        END IF;
    END IF;

    NEW.seriale := v_seriale;
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION magazzino.trgfn_assets_seriale_normalizzato()
IS 'La matricola si salva nella forma di script.fn_codice_normalizzato: senza spazi ai lati e in maiuscolo, quindi sn1 e SN1 sono lo stesso seriale. Una matricola che in maiuscolo non sta nella colonna e'' E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO. Montata BEFORE INSERT OR UPDATE OF seriale. E'' la gemella di script.trgfn_codice_maiuscolo, che serve le sole colonne codice.';
```

</div>

---
{% include-markdown "signature-core.md" %}
