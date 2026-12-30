# ⚙️ Funzione `fn_aggiungi_immagine_articolo`

```sql
CREATE FUNCTION fn_aggiungi_immagine_articolo(p_articolo_id uuid, p_mime_type character varying, p_file_name text, p_file_size_bytes bigint, p_storage_key text, p_sha256 character varying)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.fn_aggiungi_immagine_articolo(p_articolo_id uuid, p_mime_type character varying, p_file_name text, p_file_size_bytes bigint, p_storage_key text, p_sha256 character varying)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'catalogo.fn_aggiungi_immagine_articolo';
    v_mime_type catalogo.articoli_immagini.mime_type%TYPE := lower(btrim(p_mime_type));
    v_ordine    catalogo.articoli_immagini.ordine%TYPE;
    v_id        catalogo.articoli_immagini.id%TYPE;
BEGIN
    -- Scopo: aggiunge un'immagine in coda a quelle dell'articolo. La prima
    --   nasce principale.
    IF num_nulls(p_articolo_id, p_mime_type, p_file_name, p_file_size_bytes,
                 p_storage_key, p_sha256) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('articolo_id', p_articolo_id, 'mime_type', p_mime_type,
                               'file_name', p_file_name, 'file_size_bytes', p_file_size_bytes,
                               'storage_key', p_storage_key, 'sha256', p_sha256),
            NULL::uuid,
            c_chi,
            'articolo o descrizione del file mancante');
    END IF;

    PERFORM catalogo.fn_articolo_contenuti_blocca(p_articolo_id, c_chi);

    IF NOT EXISTS (SELECT 1
                     FROM config.articoli_immagini_formati a
                     JOIN config.formati_file f ON f.id = a.formato_file_id
                    WHERE f.mime_type = v_mime_type) THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo', c_chi, 'E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO',
            jsonb_build_object('articolo_id', p_articolo_id,
                               'mime_type',   p_mime_type,
                               'campo',       'mime_type'),
            NULL::uuid,
            p_file_name,
            p_mime_type);
    END IF;

    SELECT COALESCE(max(i.ordine), 0) + 1 INTO v_ordine
      FROM catalogo.articoli_immagini i
     WHERE i.articolo_id = p_articolo_id;

    INSERT INTO catalogo.articoli_immagini
        (articolo_id, ordine, principale, mime_type, file_name, file_size_bytes, storage_key, sha256)
    VALUES
        (p_articolo_id, v_ordine,
         NOT EXISTS (SELECT 1 FROM catalogo.articoli_immagini i
                      WHERE i.articolo_id = p_articolo_id AND i.principale),
         v_mime_type, p_file_name, p_file_size_bytes, p_storage_key, p_sha256)
    RETURNING id INTO v_id;

    RETURN v_id;
END
$function$

COMMENT ON FUNCTION catalogo.fn_aggiungi_immagine_articolo(p_articolo_id uuid, p_mime_type character varying, p_file_name text, p_file_size_bytes bigint, p_storage_key text, p_sha256 character varying)
IS 'Verbo: aggiunge un''immagine a un articolo, in coda alle altre, e ne ritorna l''id. Riceve la descrizione del file gia'' salvato nello storage (tipo MIME, nome, peso, chiave, impronta): il file non passa dal database. La prima immagine dell''articolo nasce principale. Il formato deve essere fra quelli di config.articoli_immagini_formati (E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO). Un argomento vuoto: E_SCRIPT_CHIAMATA_NON_VALIDA. Permesso: il livello di scrittura sull''articolo (catalogo.fn_articolo_contenuti_blocca). Le immagini sono dell''articolo, comuni a tutte le aziende. SECURITY DEFINER: catalogo.articoli_immagini si scrive solo dai verbi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
