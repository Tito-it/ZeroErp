{% include-markdown "it/dbzero/script/manual/fn_check_codice_fiscale_coerente.md" %}
# ⚙️ Funzione `fn_check_codice_fiscale_coerente`

```sql
CREATE FUNCTION fn_check_codice_fiscale_coerente(p_codice_fiscale text, p_cognome text, p_nome text, p_data_nascita date, p_sesso character, p_comune_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_codice_fiscale_coerente(p_codice_fiscale text, p_cognome text, p_nome text, p_data_nascita date, p_sesso character, p_comune_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public'
AS $function$
DECLARE
    v_cf         anagrafiche.soggetti.codice_fiscale%TYPE;  -- nella forma confrontata
    v_cifre      text;     -- le sette posizioni delle cifre, omocodia sciolta: nessuna colonna
    v_atteso     text;     -- una parte attesa: nessuna colonna
    v_letto      text;     -- la stessa parte letta dal codice: nessuna colonna
    v_giorno     int;      -- il giorno letto, con l'eventuale +40: nessuna colonna
    v_sesso_cf   anagrafiche.soggetti.sesso%TYPE;
    v_comune     config.comuni.descrizione%TYPE;
    v_noto       boolean;  -- il codice letto e' a catalogo: esito di EXISTS
    v_motivi     jsonb := '[]'::jsonb;  -- l'array dei motivi: nessuna colonna
BEGIN
    v_cf := upper(regexp_replace(coalesce(p_codice_fiscale, ''), '\s', '', 'g'));

    -- La forma la giudica script.fn_valida_codice_fiscale.
    IF v_cf !~ '^[A-Z0-9]{16}$' THEN
        RETURN v_motivi;
    END IF;

    -- Anno (7-8), giorno (10-11), numero del luogo (13-15):
    --   una lettera di omocodia vale la sua cifra.
    v_cifre := translate(substr(v_cf, 7, 2) || substr(v_cf, 10, 2) || substr(v_cf, 13, 3),
                         'LMNPQRSTUV', '0123456789');
    v_giorno := CASE WHEN substr(v_cifre, 3, 2) ~ '^[0-9]{2}$'
                     THEN substr(v_cifre, 3, 2)::int END;

    -- ---- 1. Il cognome ----------------------------------------
    v_atteso := script.fn_codice_fiscale_cognome(p_cognome);
    v_letto  := substr(v_cf, 1, 3);
    IF v_atteso IS NOT NULL AND v_atteso <> v_letto THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',    'E_CF_INCOERENTE_COGNOME',
            'reason',    'COGNOME',
            'dettaglio', jsonb_build_object('campo', 'cognome',
                                            'atteso', v_atteso, 'letto', v_letto),
            'valori',    jsonb_build_array(v_cf, p_cognome));
    END IF;

    -- ---- 2. Il nome -------------------------------------------
    v_atteso := script.fn_codice_fiscale_nome(p_nome);
    v_letto  := substr(v_cf, 4, 3);
    IF v_atteso IS NOT NULL AND v_atteso <> v_letto THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',    'E_CF_INCOERENTE_NOME',
            'reason',    'NOME',
            'dettaglio', jsonb_build_object('campo', 'nome',
                                            'atteso', v_atteso, 'letto', v_letto),
            'valori',    jsonb_build_array(v_cf, p_nome));
    END IF;

    -- ---- 3. La data: anno, mese, giorno a meno di 40 -----------
    v_atteso := script.fn_codice_fiscale_data(p_data_nascita, 'M');
    v_letto  := substr(v_cifre, 1, 2) || substr(v_cf, 9, 1)
                || CASE WHEN v_giorno > 40 THEN lpad((v_giorno - 40)::text, 2, '0')
                        ELSE substr(v_cifre, 3, 2) END;
    IF v_atteso IS NOT NULL AND v_atteso <> v_letto THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',    'E_CF_INCOERENTE_DATA_NASCITA',
            'reason',    'DATA_NASCITA',
            'dettaglio', jsonb_build_object('campo', 'data_nascita',
                                            'atteso', v_atteso, 'letto', v_letto),
            'valori',    jsonb_build_array(v_cf, to_char(p_data_nascita, 'DD/MM/YYYY')));
    END IF;

    -- ---- 4. Il sesso: un giorno oltre 40 e' di una donna ------
    v_sesso_cf := CASE WHEN v_giorno > 40 THEN 'F' WHEN v_giorno IS NOT NULL THEN 'M' END;
    IF p_sesso IN ('M', 'F') AND v_sesso_cf IS NOT NULL AND p_sesso <> v_sesso_cf THEN
        v_motivi := v_motivi || jsonb_build_object(
            'codice',    'E_CF_INCOERENTE_SESSO',
            'reason',    'SESSO',
            'dettaglio', jsonb_build_object('campo', 'sesso',
                                            'atteso', p_sesso, 'letto', v_sesso_cf),
            'valori',    jsonb_build_array(v_cf));
    END IF;

    -- ---- 5. Il luogo, solo se il codice letto e' a catalogo ---
    v_atteso := script.fn_codice_fiscale_luogo(p_comune_id);
    v_letto  := substr(v_cf, 12, 1) || substr(v_cifre, 5, 3);
    IF v_atteso IS NOT NULL AND v_atteso <> v_letto THEN
        SELECT EXISTS (SELECT 1 FROM config.comuni c
                        WHERE c.extra_country ->> 'codice_catastale' = v_letto)
            OR EXISTS (SELECT 1 FROM config.stati st
                        WHERE st.extra_country ->> 'codice_catastale' = v_letto)
          INTO v_noto;

        IF v_noto THEN
            SELECT c.descrizione INTO v_comune FROM config.comuni c WHERE c.id = p_comune_id;
            v_motivi := v_motivi || jsonb_build_object(
                'codice',    'E_CF_INCOERENTE_LUOGO_NASCITA',
                'reason',    'LUOGO_NASCITA',
                'dettaglio', jsonb_build_object('campo', 'comune_id',
                                                'atteso', v_atteso, 'letto', v_letto),
                'valori',    jsonb_build_array(v_cf, v_comune));
        END IF;
    END IF;

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_codice_fiscale_coerente(p_codice_fiscale text, p_cognome text, p_nome text, p_data_nascita date, p_sesso character, p_comune_id integer)
IS 'Check pura: i motivi per cui un codice fiscale italiano di persona non corrisponde ai dati; [] = coerente. Si confronta solo il dato presente, con le parti attese di script.fn_codice_fiscale_cognome, _nome, _data, _luogo e l''omocodia sciolta (L … V = 0 … 9 nelle posizioni delle cifre). In ordine: E_CF_INCOERENTE_COGNOME, E_CF_INCOERENTE_NOME, E_CF_INCOERENTE_DATA_NASCITA (anno, mese, giorno a meno di 40), E_CF_INCOERENTE_SESSO (giorno oltre 40 = F; solo col sesso M o F), E_CF_INCOERENTE_LUOGO_NASCITA (solo se il codice letto e'' il codice catastale di un comune o di uno stato a catalogo: un comune soppresso non si giudica). Dettaglio: il campo del dato, il codice atteso e quello letto. Valori: il codice fiscale e il dato (il sesso: solo il codice). Un codice che non e'' di sedici lettere e cifre: [] (la forma e'' di script.fn_valida_codice_fiscale). Stato e natura li decide chi chiama: anagrafiche.trgfn_soggetti_guard_cf_coerente, che vale per ogni scrittura del soggetto, e il backend, che avvisa nel form. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
