{% include-markdown "it/dbzero/script/manual/fn_messaggio_errore_composto.md" %}
# ⚙️ Funzione `fn_messaggio_errore_composto`

```sql
CREATE FUNCTION fn_messaggio_errore_composto(p_codice text, p_valori text[], p_lingua text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_messaggio_errore_composto(p_codice text, p_valori text[], p_lingua text DEFAULT NULL::text)
 RETURNS TABLE(messaggio text, causa text, soluzione text, errore_composizione text)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   La frase di un errore come la legge una persona: il
    --   modello di catalogo coi segnaposto riempiti, con causa e
    --   soluzione. Sempre una riga, mai un'eccezione.
    -- =========================================================
    SELECT r.messaggio, r.causa, r.soluzione
      INTO messaggio, causa, soluzione
      FROM script.fn_messaggio_errore_riga(p_codice, p_lingua) r;

    IF NOT FOUND THEN
        messaggio := '[MESSAGGIO NON DEFINITO: ' || p_codice || ']';
    END IF;

    -- Senza valori il modello esce com'e': format() con zero argomenti
    -- solleverebbe su un segnaposto.
    IF cardinality(p_valori) > 0 THEN
        BEGIN
            messaggio := format(messaggio, VARIADIC p_valori);
        EXCEPTION WHEN OTHERS THEN
            -- L'assegnazione e' fallita: messaggio e' ancora il modello.
            errore_composizione := SQLERRM;
        END;
    END IF;

    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION script.fn_messaggio_errore_composto(p_codice text, p_valori text[], p_lingua text)
IS 'La frase di un errore, con causa e soluzione: il modello di script.fn_messaggio_errore_riga coi segnaposto riempiti dai valori. Sempre una riga e mai un''eccezione: se i valori non bastano ai segnaposto il messaggio e'' il modello com''e'' e errore_composizione dice perche''; se il codice non e'' a catalogo il messaggio e'' «[MESSAGGIO NON DEFINITO: <codice>]». La usano script.fn_log_and_raise_error quando solleva e chi rilegge dbops.error_log, coi valori della riga e la propria lingua.';
```

</div>

---
{% include-markdown "signature-core.md" %}
