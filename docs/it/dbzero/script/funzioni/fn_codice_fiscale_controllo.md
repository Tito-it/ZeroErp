{% include-markdown "it/dbzero/script/manual/fn_codice_fiscale_controllo.md" %}
# ⚙️ Funzione `fn_codice_fiscale_controllo`

```sql
CREATE FUNCTION fn_codice_fiscale_controllo(p_corpo text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_codice_fiscale_controllo(p_corpo text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
    v_corpo text := upper(p_corpo);  -- il corpo in maiuscolo: nessuna colonna
    v_c     text;     -- un carattere del corpo: nessuna colonna
    v_i     integer;  -- la posizione: nessuna colonna
    v_somma integer := 0;  -- la somma dei valori: nessuna colonna
BEGIN
    IF v_corpo IS NULL OR v_corpo !~ '^[A-Z0-9]{15}$' THEN
        RETURN NULL;
    END IF;

    FOR v_i IN 1 .. 15 LOOP
        v_c := substr(v_corpo, v_i, 1);
        IF v_i % 2 = 1 THEN
            -- Le posizioni dispari: la tabella dei dispari.
            v_somma := v_somma + CASE v_c
                WHEN '0' THEN  1 WHEN '1' THEN  0 WHEN '2' THEN  5 WHEN '3' THEN  7
                WHEN '4' THEN  9 WHEN '5' THEN 13 WHEN '6' THEN 15 WHEN '7' THEN 17
                WHEN '8' THEN 19 WHEN '9' THEN 21
                WHEN 'A' THEN  1 WHEN 'B' THEN  0 WHEN 'C' THEN  5 WHEN 'D' THEN  7
                WHEN 'E' THEN  9 WHEN 'F' THEN 13 WHEN 'G' THEN 15 WHEN 'H' THEN 17
                WHEN 'I' THEN 19 WHEN 'J' THEN 21 WHEN 'K' THEN  2 WHEN 'L' THEN  4
                WHEN 'M' THEN 18 WHEN 'N' THEN 20 WHEN 'O' THEN 11 WHEN 'P' THEN  3
                WHEN 'Q' THEN  6 WHEN 'R' THEN  8 WHEN 'S' THEN 12 WHEN 'T' THEN 14
                WHEN 'U' THEN 16 WHEN 'V' THEN 10 WHEN 'W' THEN 22 WHEN 'X' THEN 25
                WHEN 'Y' THEN 24 WHEN 'Z' THEN 23
            END;
        ELSIF v_c BETWEEN '0' AND '9' THEN
            -- Le pari: la cifra vale se stessa…
            v_somma := v_somma + v_c::integer;
        ELSE
            -- …e la lettera la sua posizione, A = 0.
            v_somma := v_somma + ascii(v_c) - ascii('A');
        END IF;
    END LOOP;

    RETURN chr(ascii('A') + v_somma % 26);
END;
$function$

COMMENT ON FUNCTION script.fn_codice_fiscale_controllo(p_corpo text)
IS 'Il carattere di controllo del codice fiscale italiano (il sedicesimo) dai primi quindici: le posizioni dispari valgono secondo la tabella dei dispari, le pari la cifra o la posizione della lettera (A = 0), e la somma modulo 26 e'' la lettera. Vale anche per un corpo omocodico (lettere al posto delle cifre). Minuscole ammesse. Un corpo che non e'' di quindici caratteri A-Z o 0-9: NULL. Sede unica dell''algoritmo: la leggono script.fn_valida_codice_fiscale, script.fn_codice_fiscale_calcolato e la fixture dbops.fn_pgtap_cf_libero. IMMUTABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
