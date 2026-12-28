{% include-markdown "it/dbzero/anagrafiche/manual/fn_imposta_immagine_soggetto.md" %}
# ⚙️ Funzione `fn_imposta_immagine_soggetto`

```sql
CREATE FUNCTION fn_imposta_immagine_soggetto(p_soggetto_id uuid, p_mime_type character varying, p_file_name text, p_file_size_bytes bigint, p_storage_key text, p_sha256 character varying)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_imposta_immagine_soggetto(p_soggetto_id uuid, p_mime_type character varying, p_file_name text, p_file_size_bytes bigint, p_storage_key text, p_sha256 character varying)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_prima     anagrafiche.soggetti_immagini.storage_key%TYPE;
    v_mime_type anagrafiche.soggetti_immagini.mime_type%TYPE := lower(btrim(p_mime_type));
BEGIN
    -- =========================================================
    -- Scopo: mettere o sostituire l'immagine di un soggetto.
    -- Rende la chiave dello storage di prima, NULL se non c'era:
    --   il file lo cancella chi chiama, dopo il commit.
    -- =========================================================
    IF num_nulls(p_soggetto_id, p_mime_type, p_file_name, p_file_size_bytes,
                 p_storage_key, p_sha256) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_imposta_immagine_soggetto', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id', p_soggetto_id, 'mime_type', p_mime_type,
                               'file_name', p_file_name, 'file_size_bytes', p_file_size_bytes,
                               'storage_key', p_storage_key, 'sha256', p_sha256),
            NULL::uuid,
            'anagrafiche.fn_imposta_immagine_soggetto',
            'soggetto o descrizione del file mancante');
    END IF;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche', 'anagrafiche.fn_imposta_immagine_soggetto',
        anagrafiche.fn_check_immagine_soggetto_modificabile(p_soggetto_id),
        NULL,
        NULL::uuid,
        -- Il soggetto come bersaglio: e' l'oggetto che «Chiedi all'amministratore» nomina.
        jsonb_build_object(
            'soggetto_id', p_soggetto_id,
            'bersaglio',   script.fn_bersaglio_di_riga(
                               'anagrafiche', 'soggetti', 'id', p_soggetto_id::text)));

    IF NOT EXISTS (SELECT 1
                     FROM config.soggetti_immagini_formati a
                     JOIN config.formati_file f ON f.id = a.formato_file_id
                    WHERE f.mime_type = v_mime_type) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_imposta_immagine_soggetto', 'E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO',
            jsonb_build_object('soggetto_id', p_soggetto_id,
                               'mime_type',   p_mime_type,
                               'campo',       'mime_type'),
            NULL::uuid,
            p_file_name,
            p_mime_type);
    END IF;

    -- Due caricamenti sullo stesso soggetto si mettono in fila qui: il secondo
    --   legge la chiave scritta dal primo.
    PERFORM 1 FROM anagrafiche.soggetti s WHERE s.id = p_soggetto_id FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_imposta_immagine_soggetto', 'E_SOGGETTO_NOT_FOUND',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            p_soggetto_id::text);
    END IF;

    SELECT si.storage_key
      INTO v_prima
      FROM anagrafiche.soggetti_immagini si
     WHERE si.soggetto_id = p_soggetto_id;

    IF NOT FOUND THEN
        INSERT INTO anagrafiche.soggetti_immagini
            (soggetto_id, mime_type, file_name, file_size_bytes, storage_key, sha256)
        VALUES
            (p_soggetto_id, v_mime_type, p_file_name, p_file_size_bytes, p_storage_key, p_sha256);
        RETURN NULL;
    END IF;

    -- La stessa chiave: chi chiama cancellerebbe il file appena scritto.
    IF v_prima = p_storage_key THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_imposta_immagine_soggetto', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id', p_soggetto_id, 'storage_key', p_storage_key),
            NULL::uuid,
            'anagrafiche.fn_imposta_immagine_soggetto',
            'il file nuovo ha la chiave di quello da sostituire');
    END IF;

    UPDATE anagrafiche.soggetti_immagini si
       SET mime_type       = v_mime_type,
           file_name       = p_file_name,
           file_size_bytes = p_file_size_bytes,
           storage_key     = p_storage_key,
           sha256          = p_sha256
     WHERE si.soggetto_id = p_soggetto_id;

    RETURN v_prima;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_imposta_immagine_soggetto(p_soggetto_id uuid, p_mime_type character varying, p_file_name text, p_file_size_bytes bigint, p_storage_key text, p_sha256 character varying)
IS 'Verbo: mette l''immagine di un soggetto, o sostituisce quella che c''e''. Ritorna la chiave dello storage di prima, NULL se il soggetto non ne aveva: il file di prima lo cancella chi chiama, dopo il commit, perche'' il database non tocca lo storage. Chi puo'' lo dice anagrafiche.fn_check_immagine_soggetto_modificabile, di cui solleva il primo motivo (E_PERMESSO_NEGATO, E_MODIFICA_RISERVATA_AMMINISTRATORE, col soggetto come bersaglio). Il formato e'' uno di config.soggetti_immagini_formati, confrontato in minuscolo: E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO, col nome del file e il formato. Soggetto assente: E_SOGGETTO_NOT_FOUND. Un argomento NULL, o la stessa chiave dell''immagine da sostituire: E_SCRIPT_CHIAMATA_NON_VALIDA. Due chiamate sullo stesso soggetto si mettono in fila sulla sua riga. SECURITY DEFINER, search_path fissato: la tabella la scrive solo il proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
