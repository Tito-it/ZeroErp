{% include-markdown "it/dbzero/script/manual/fn_iscrizione_parametri.md" %}
# ⚙️ Funzione `fn_iscrizione_parametri`

```sql
CREATE FUNCTION fn_iscrizione_parametri()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_iscrizione_parametri()
 RETURNS TABLE(freno_max_domande integer, freno_blocco_minuti integer, freno_finestra_minuti integer, token_ore integer)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: i parametri dell'iscrizione, dal default nudo di config.parameters.
--   Fail-loud: un parametro assente, vuoto o non intero positivo e' una
--   installazione rotta (E_CONFIG_MANCANTE, dalla regola unica
--   script.fn_intero_positivo_da_testo), mai un valore di ripiego.
DECLARE
    -- i valori grezzi dei quattro parametri, per codice: un oggetto
    -- costruito qui, nessuna colonna
    v_valori jsonb;
BEGIN
    SELECT jsonb_object_agg(p.code, p.default_value)
      INTO v_valori
      FROM config.parameters p
     WHERE p.code IN ('iscrizione_freno_max_domande',
                      'iscrizione_freno_blocco_minuti',
                      'iscrizione_freno_finestra_minuti',
                      'iscrizione_token_ore');

    -- Un parametro alla volta: il primo sbagliato e' quello che si segnala.
    freno_max_domande := script.fn_intero_positivo_da_testo(
        v_valori ->> 'iscrizione_freno_max_domande',
        'iscrizione_freno_max_domande', 'script.fn_iscrizione_parametri');
    freno_blocco_minuti := script.fn_intero_positivo_da_testo(
        v_valori ->> 'iscrizione_freno_blocco_minuti',
        'iscrizione_freno_blocco_minuti', 'script.fn_iscrizione_parametri');
    freno_finestra_minuti := script.fn_intero_positivo_da_testo(
        v_valori ->> 'iscrizione_freno_finestra_minuti',
        'iscrizione_freno_finestra_minuti', 'script.fn_iscrizione_parametri');
    token_ore := script.fn_intero_positivo_da_testo(
        v_valori ->> 'iscrizione_token_ore',
        'iscrizione_token_ore', 'script.fn_iscrizione_parametri');
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION script.fn_iscrizione_parametri()
IS 'I parametri dell''iscrizione da se'', dal default di config.parameters: le domande ammesse da una provenienza dentro la finestra (iscrizione_freno_max_domande), la durata del freno (iscrizione_freno_blocco_minuti), la finestra (iscrizione_freno_finestra_minuti) e le ore di validita'' del link di conferma (iscrizione_token_ore). Fail-loud: un parametro assente, vuoto o non intero positivo e'' E_CONFIG_MANCANTE (script.fn_intero_positivo_da_testo). Parametri suoi e non quelli del login: il login conta fallimenti, l''iscrizione conta domande. La legge anagrafiche.fn_registra_iscrizione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
