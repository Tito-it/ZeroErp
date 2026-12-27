{% include-markdown "it/dbzero/script/manual/fn_get_messaggio.md" %}
# ⚙️ Funzione `fn_get_messaggio`

```sql
CREATE FUNCTION fn_get_messaggio(p_codice text, p_valore text, p_lingua text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_messaggio(p_codice text, p_valore text DEFAULT NULL::text, p_lingua text DEFAULT NULL::text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il solo testo del messaggio, per chi non ha bisogno di
    --   causa e soluzione. Lingua, ripiego e composizione stanno
    --   in script.fn_messaggio_errore_composto.
    -- =========================================================
    RETURN (SELECT c.messaggio
              FROM script.fn_messaggio_errore_composto(
                       p_codice,
                       CASE WHEN p_valore IS NULL THEN ARRAY[]::text[]
                            ELSE ARRAY[p_valore] END,
                       p_lingua) c);
END;
$function$

COMMENT ON FUNCTION script.fn_get_messaggio(p_codice text, p_valore text, p_lingua text)
IS 'Il testo del messaggio di un codice, nella lingua chiesta, in quella di sessione o in italiano. Con p_valore riempie il segnaposto; senza, rende il modello com''e''. Codice fuori catalogo: «[MESSAGGIO NON DEFINITO: <codice>]». Non solleva. E'' la forma breve di script.fn_messaggio_errore_composto, che da'' anche causa e soluzione e accetta piu'' valori.';
```

</div>

---
{% include-markdown "signature-core.md" %}
