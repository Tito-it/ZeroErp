{% include-markdown "it/dbzero/script/manual/fn_codice_fiscale_calcolato.md" %}
# ⚙️ Funzione `fn_codice_fiscale_calcolato`

```sql
CREATE FUNCTION fn_codice_fiscale_calcolato(p_cognome text, p_nome text, p_data_nascita date, p_sesso character, p_comune_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_codice_fiscale_calcolato(p_cognome text, p_nome text, p_data_nascita date, p_sesso character, p_comune_id integer)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public'
AS $function$
DECLARE
    v_chi     text := 'script.fn_codice_fiscale_calcolato';  -- un nome: nessuna colonna
    v_cognome text;  -- i tre caratteri del cognome: nessuna colonna
    v_nome    text;  -- i tre caratteri del nome: nessuna colonna
    v_luogo   text;  -- i quattro caratteri del luogo: nessuna colonna
    v_corpo   text;  -- i primi quindici caratteri: nessuna colonna
    v_comune  config.comuni.descrizione%TYPE;
BEGIN
    v_cognome := script.fn_codice_fiscale_cognome(p_cognome);
    IF v_cognome IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_CF_CALCOLO_COGNOME_MANCANTE',
            jsonb_build_object('campo', 'cognome'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    v_nome := script.fn_codice_fiscale_nome(p_nome);
    IF v_nome IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_CF_CALCOLO_NOME_MANCANTE',
            jsonb_build_object('campo', 'nome'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- Il sesso: solo M o F. X o NULL nel calcolo sarebbero un M inventato.
    IF p_sesso IS NULL OR p_sesso NOT IN ('M', 'F') THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_CF_CALCOLO_SESSO_NON_VALIDO',
            jsonb_build_object('campo', 'sesso', 'sesso', p_sesso),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF p_data_nascita IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_CF_CALCOLO_DATA_NASCITA_MANCANTE',
            jsonb_build_object('campo', 'data_nascita'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT c.descrizione INTO v_comune
      FROM config.comuni c
     WHERE c.id = p_comune_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_CF_CALCOLO_COMUNE_MANCANTE',
            jsonb_build_object('campo', 'comune_id', 'comune_id', p_comune_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- Il luogo: il codice del comune, o dello stato per chi e' nato all'estero.
    v_luogo := script.fn_codice_fiscale_luogo(p_comune_id);
    IF v_luogo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_CF_CALCOLO_LUOGO_SENZA_CODICE',
            jsonb_build_object('campo', 'comune_id', 'comune_id', p_comune_id),
            NULL::uuid,
            v_comune);
    END IF;

    v_corpo := v_cognome || v_nome || script.fn_codice_fiscale_data(p_data_nascita, p_sesso) || v_luogo;
    RETURN v_corpo || script.fn_codice_fiscale_controllo(v_corpo);
END;
$function$

COMMENT ON FUNCTION script.fn_codice_fiscale_calcolato(p_cognome text, p_nome text, p_data_nascita date, p_sesso character, p_comune_id integer)
IS 'Il codice fiscale italiano calcolato dai dati della persona: le parti di script.fn_codice_fiscale_cognome, _nome, _data, _luogo e il carattere di controllo di script.fn_codice_fiscale_controllo. Il luogo e'' il codice del comune, o dello stato per chi e'' nato all''estero. Rende il codice base, senza omocodia, e non guarda se e'' gia'' di un altro soggetto. Un dato che manca e'' un rifiuto col suo campo, nell''ordine: E_CF_CALCOLO_COGNOME_MANCANTE (cognome senza lettere), E_CF_CALCOLO_NOME_MANCANTE, E_CF_CALCOLO_SESSO_NON_VALIDO (solo M o F), E_CF_CALCOLO_DATA_NASCITA_MANCANTE, E_CF_CALCOLO_COMUNE_MANCANTE (comune NULL o che non c''e''), E_CF_CALCOLO_LUOGO_SENZA_CODICE (il catalogo non sa il codice del comune). La legge il modulo del soggetto per proporre il codice. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
