{% include-markdown "it/dbzero/script/manual/trgfn_codice_maiuscolo.md" %}
# ⚙️ Funzione `trgfn_codice_maiuscolo`

```sql
CREATE FUNCTION trgfn_codice_maiuscolo()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_codice_maiuscolo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- text: il trigger serve colonne codice di tipi diversi, e il
    -- valore normalizzato deve poter superare la colonna.
    v_codice    text;
    -- text: il passaggio viene da TG_ARGV, non da una colonna.
    v_passaggio text;
    v_max       pg_catalog.pg_attribute.atttypmod%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il codice di una riga si salva nella forma di
    --   script.fn_codice_normalizzato. Due montaggi, un argomento:
    --     forma    (a01): normalizza se ci sta, non solleva mai;
    --     giudizio (a15): normalizza cio' che i generatori a10
    --                     hanno scritto dopo l'a01, e rifiuta il
    --                     codice che in maiuscolo non ci sta.
    --   Un UPDATE che non cambia il codice non lo tocca.
    -- =========================================================
    -- Il montaggio senza argomento e' quello di prima dei due
    -- passaggi (a15): vale giudizio, il suo significato. Non e'
    -- un ripiego che indovina: il perimetro lo vede divergente e
    -- la convergenza lo rimonta con l'argomento.
    v_passaggio := CASE TG_NARGS WHEN 0 THEN 'giudizio'
                                 WHEN 1 THEN TG_ARGV[0] END;

    IF v_passaggio IS NULL OR v_passaggio NOT IN ('forma', 'giudizio') THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object(
                'table',  TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'tgargs', to_jsonb(TG_ARGV)),
            NULL::uuid,
            TG_NAME || ': TG_ARGV[0] deve essere forma o giudizio');
    END IF;

    IF TG_OP = 'UPDATE'
       AND NEW.codice IS NOT DISTINCT FROM OLD.codice THEN
        RETURN NEW;
    END IF;

    IF NEW.codice IS NULL THEN
        RETURN NEW;
    END IF;

    v_codice := script.fn_codice_normalizzato(NEW.codice);

    IF v_codice = NEW.codice THEN
        RETURN NEW;
    END IF;

    -- ⛔ La mappatura completa puo' allungare il codice (ß -> SS).
    --   NEW.codice ci sta gia' nella colonna: si guarda la
    --   lunghezza ammessa solo se il risultato e' piu' lungo.
    --   varchar(n): atttypmod = n + 4; text e varchar: -1.
    IF char_length(v_codice) > char_length(NEW.codice) THEN
        SELECT CASE WHEN a.atttypmod > 4 THEN a.atttypmod - 4 END
          INTO v_max
          FROM pg_catalog.pg_attribute a
         WHERE a.attrelid = TG_RELID
           AND a.attname  = 'codice'
           AND NOT a.attisdropped;

        IF char_length(v_codice) > v_max THEN
            -- La forma non decide: lascia il codice com'e', e lo
            -- rifiuta il giudizio, dopo l'immutabilita' e i guard.
            IF v_passaggio = 'forma' THEN
                RETURN NEW;
            END IF;

            PERFORM script.fn_log_and_raise_error(
                'database', 'script.trgfn_codice_maiuscolo',
                'E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO',
                jsonb_build_object(
                    'campo',              'codice',
                    'tabella',            TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                    'codice',             NEW.codice,
                    'codice_normalizzato', v_codice,
                    'lunghezza_massima',  v_max),
                NULL::uuid,
                NEW.codice::text, v_codice, v_max::text);
        END IF;
    END IF;

    NEW.codice := v_codice;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_codice_maiuscolo()
IS 'Trigger function dell''automazione CODICE_MAIUSCOLO: salva NEW.codice nella forma di script.fn_codice_normalizzato — senza spazi ai lati, in maiuscolo con la mappatura Unicode completa (straße -> STRASSE). Un codice dell''operatore e'' un identificativo e non distingue le maiuscole: col valore normalizzato, l''indice UNIQUE della colonna e'' un''unicita'' senza distinzione di maiuscole e nessun lettore ripete la formula (linee-guida-sql §8.5). Montata due volte su ogni tabella, BEFORE INSERT OR UPDATE senza OF; l''argomento dice il passaggio (un argomento diverso da forma e giudizio solleva E_TRIGGER_ARGOMENTI_INVALIDI; il montaggio senza argomento e'' quello di prima dei due passaggi e vale giudizio, e il perimetro lo conta come da rimontare). forma, fase a01: normalizza prima di ogni guard, cosi'' il lucchetto di colonna (script.trgfn_lock_columns, a03) non vede un cambio dove c''e'' solo una scrittura diversa dello stesso codice; non solleva mai, e un codice che in maiuscolo non ci sta lo lascia com''e''. giudizio, fase a15: normalizza cio'' che i generatori a10_gen_codice hanno scritto dopo l''a01 (il prefisso di config.sistema_codici e'' un testo libero), e se la mappatura allunga il codice oltre una colonna varchar(n) solleva E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO (DATO_ERRATO, campo codice) invece del 22001 dell''assegnazione: parla dopo l''immutabilita'' e dopo i guard di valore. La lunghezza si legge da pg_attribute solo quando il testo si e'' allungato. Un UPDATE che non cambia il codice non lo tocca; NULL resta NULL. Le colonne non si allungano. Non si monta a mano: la monta dbops.fn_run_automations_codice_maiuscolo su ogni tabella dell''ambito con la colonna codice, tranne le eccezioni di dbops.automazione_codice_eccezioni.';
```

</div>

---
{% include-markdown "signature-core.md" %}
