{% include-markdown "it/dbzero/vendite/manual/fn_riga_documento_dell_attivita.md" %}
# ⚙️ Funzione `fn_riga_documento_dell_attivita`

```sql
CREATE FUNCTION fn_riga_documento_dell_attivita(p_sorgente_tipo_id bigint, p_sorgente_riga bigint, p_articolo_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_riga_documento_dell_attivita(p_sorgente_tipo_id bigint, p_sorgente_riga bigint, p_articolo_id uuid)
 RETURNS TABLE(descrizione text)
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_righe_schema  pg_catalog.pg_namespace.nspname%TYPE;
    v_righe_tabella pg_catalog.pg_class.relname%TYPE;
    v_ha_descr      boolean;  -- nudo: la tabella delle righe ha la descrizione
BEGIN
    -- =========================================================
    -- Scopo:
    --   La riga di documento che un'attivita' di commessa E': la
    --   sorgente_riga, nella tabella delle righe del tipo di
    --   sorgente, se porta lo stesso articolo dell'attivita'. Una
    --   riga in uscita, con la descrizione della riga di documento
    --   (NULL se vuota o se la tabella non ha la colonna).
    --   Nessuna riga se l'attivita' non e' quella riga: il pezzo di
    --   un kit (l'articolo del componente, la riga del kit), una
    --   provenienza senza riga o senza tabella delle righe, una
    --   riga che chi chiama non vede.
    --
    -- Uso:
    --   SELECT r.descrizione
    --     FROM vendite.fn_riga_documento_dell_attivita(
    --              ca.sorgente_tipo_id, ca.sorgente_riga, ca.articolo_id) r;
    --
    -- SECURITY INVOKER: legge la riga con gli occhi di chi chiama.
    -- Pura, non solleva.
    -- =========================================================
    IF p_sorgente_tipo_id IS NULL OR p_sorgente_riga IS NULL OR p_articolo_id IS NULL THEN
        RETURN;
    END IF;

    SELECT l.righe_schema, l.righe_tabella,
           EXISTS (SELECT 1
                     FROM pg_catalog.pg_attribute a
                    WHERE a.attrelid = l.righe_relid
                      AND a.attname  = 'descrizione'
                      AND a.attnum   > 0
                      AND NOT a.attisdropped)
      INTO v_righe_schema, v_righe_tabella, v_ha_descr
      FROM config.fn_sorgente_livelli(p_sorgente_tipo_id) l
     WHERE EXISTS (SELECT 1
                     FROM pg_catalog.pg_attribute a
                    WHERE a.attrelid = l.righe_relid
                      AND a.attname  = 'articolo_id'
                      AND a.attnum   > 0
                      AND NOT a.attisdropped);

    IF v_righe_tabella IS NULL THEN
        RETURN;
    END IF;

    RETURN QUERY EXECUTE format(
        'SELECT %s FROM %I.%I r WHERE r.id = $1 AND r.articolo_id = $2',
        CASE WHEN v_ha_descr THEN 'NULLIF(btrim(r.descrizione), '''')::text'
             ELSE 'NULL::text' END,
        v_righe_schema, v_righe_tabella)
      USING p_sorgente_riga, p_articolo_id;
END
$function$

COMMENT ON FUNCTION vendite.fn_riga_documento_dell_attivita(p_sorgente_tipo_id bigint, p_sorgente_riga bigint, p_articolo_id uuid)
IS 'Building block: la riga di documento che un''attività di commessa è. La riga p_sorgente_riga, nella tabella delle righe del tipo di sorgente p_sorgente_tipo_id (config.fn_sorgente_livelli), se porta lo stesso articolo dell''attività (p_articolo_id): una riga in uscita, con la descrizione della riga di documento (NULL se vuota o se la tabella non ha la colonna, come le righe di contratto). Nessuna riga se l''attività non è quella riga: il pezzo di un kit, che ha l''articolo del componente e cita la riga del kit; una provenienza senza riga o senza tabella delle righe; una riga che chi chiama non vede. Dice da dove l''attività prende descrizione (vendite.fn_upsert_commessa_attivita) e note di riga (vendite.fn_emit_attivita_fatturabili_da_commessa): il pezzo di un kit prende la descrizione del suo articolo. Le stesse funzioni la chiamano anche con l''articolo del kit al posto di quello del pezzo: la riga in uscita è allora la riga del kit, da cui il pezzo porta il nome (kit_descrizione) e le note con l''ancora KIT. SECURITY INVOKER, pura, non solleva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
