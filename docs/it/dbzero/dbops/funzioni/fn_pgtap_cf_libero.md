{% include-markdown "it/dbzero/dbops/manual/fn_pgtap_cf_libero.md" %}
# ⚙️ Funzione `fn_pgtap_cf_libero`

```sql
CREATE FUNCTION fn_pgtap_cf_libero(p_cognome text, p_nome text, p_sesso character, p_data_nascita date, p_comune_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_cf_libero(p_cognome text, p_nome text, p_sesso character DEFAULT NULL::bpchar, p_data_nascita date DEFAULT NULL::date, p_comune_id integer DEFAULT NULL::integer)
 RETURNS text
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_lettere  text  := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';  -- l'alfabeto: nessuna colonna
    v_omocodia text  := 'LMNPQRSTUV';                  -- le lettere delle cifre 0 … 9: nessuna colonna
    v_pos      int[] := ARRAY[7, 8, 10, 11, 13, 14, 15];  -- le posizioni delle cifre: nessuna colonna
    v_testa    text;   -- cognome e nome, sei caratteri: nessuna colonna
    v_luogo    text;   -- quattro caratteri del luogo: nessuna colonna
    v_corpo    text;   -- i primi quindici caratteri: nessuna colonna
    v_cf       anagrafiche.soggetti.codice_fiscale%TYPE;
    v_data     anagrafiche.soggetti.data_nascita%TYPE;
    v_maschera int;    -- quali cifre si scrivono come lettere: nessuna colonna
    v_k        int;    -- il candidato: nessuna colonna
    v_p        int;    -- la posizione: nessuna colonna
    v_j        int;    -- il carattere di controllo: nessuna colonna
BEGIN
    v_testa := coalesce(script.fn_codice_fiscale_cognome(p_cognome), 'XXX')
               || coalesce(script.fn_codice_fiscale_nome(p_nome), 'XXX');
    v_luogo := coalesce(script.fn_codice_fiscale_luogo(p_comune_id), 'H501');

    FOR v_k IN 0 .. CASE WHEN p_data_nascita IS NULL THEN 36524 ELSE 127 END LOOP
        v_data     := coalesce(p_data_nascita, DATE '1950-01-01' + v_k);
        v_maschera := CASE WHEN p_data_nascita IS NULL THEN 0 ELSE v_k END;
        v_corpo    := v_testa || script.fn_codice_fiscale_data(v_data, p_sesso) || v_luogo;

        -- L'omocodia: la cifra della posizione p diventa la sua
        --   lettera se il bit p della maschera e' acceso.
        FOR v_p IN 1 .. 7 LOOP
            IF (v_maschera >> (v_p - 1)) & 1 = 1
               AND substr(v_corpo, v_pos[v_p], 1) ~ '[0-9]' THEN
                v_corpo := overlay(v_corpo
                                   PLACING substr(v_omocodia, substr(v_corpo, v_pos[v_p], 1)::int + 1, 1)
                                   FROM v_pos[v_p] FOR 1);
            END IF;
        END LOOP;

        FOR v_j IN 1 .. 26 LOOP
            v_cf := v_corpo || substr(v_lettere, v_j, 1);
            CONTINUE WHEN NOT script.fn_valida_codice_fiscale(v_cf);
            -- Il controllo e' uno solo per corpo: se il codice
            -- valido e' occupato si passa al corpo seguente.
            IF NOT EXISTS (SELECT 1 FROM anagrafiche.soggetti s
                            WHERE s.codice_fiscale = v_cf
                               OR s.id_fiscale_univoco_cf_piva = v_cf) THEN
                RETURN v_cf;
            END IF;
            EXIT;
        END LOOP;
    END LOOP;

    RAISE EXCEPTION 'fn_pgtap_cf_libero: nessun codice fiscale libero per % %', p_cognome, p_nome;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_cf_libero(p_cognome text, p_nome text, p_sesso character, p_data_nascita date, p_comune_id integer)
IS 'Fixture pgTAP: un codice fiscale valido, libero (nessun soggetto lo porta) e coerente coi dati che il test scrive sul soggetto, composto con script.fn_codice_fiscale_cognome, _nome, _data, _luogo, come lo confronta script.fn_check_codice_fiscale_coerente. Senza data di nascita varia sulla data dal 1950-01-01; con la data varia sull''omocodia (128 combinazioni). Luogo: quello del comune, altrimenti H501. Il carattere di controllo si cerca con script.fn_valida_codice_fiscale. Si chiama subito prima di scrivere il soggetto, una volta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
