# ⚙️ Funzione `fn_trigger_padri_mancanti`

```sql
CREATE FUNCTION fn_trigger_padri_mancanti(p_tabella oid, p_trigger name, p_nuova jsonb, p_vecchia jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_trigger_padri_mancanti(p_tabella oid, p_trigger name, p_nuova jsonb, p_vecchia jsonb)
 RETURNS TABLE(fk_col name, padre text, ref_col name, ref_val text, dettaglio text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi    CONSTANT dbops.error_log.function_name%TYPE := 'dbops.fn_trigger_padri_mancanti';
    v_radice pg_catalog.pg_class.oid%TYPE;
    v_fk     record;  -- una FK della tabella, dal catalogo
    v_t      record;  -- riga di dbops.fn_padre_trovato
    -- la chiave come la scrive la figlia: testo, il tipo lo da' la colonna del padre
    v_val    text;
BEGIN
    -- =========================================================
    -- Scopo:
    --   La prima FK monocolonna della tabella la cui chiave,
    --   scritta all'INSERT o cambiata all'UPDATE, il padre non
    --   ha. Zero righe: tutte le chiavi esistono (o la FK tace).
    --
    -- Uso (dalla funzione trigger):
    --   SELECT * FROM dbops.fn_trigger_padri_mancanti(
    --       TG_RELID, TG_NAME, to_jsonb(NEW), to_jsonb(OLD) | NULL);
    --
    -- Tace (la FK parla da se'): chiave NULL, chiave invariata
    -- all'UPDATE, FK differibile, FK verso la propria tabella,
    -- padre che il proprietario non puo' leggere o legge solo in
    -- parte (sotto row security anche per lui).
    -- Solleva E_DBOPS_CHIAMATA_NON_VALIDA se il trigger non e' del
    -- BB o la tabella non e' del proprietario.
    -- =========================================================

    PERFORM dbops.fn_trigger_lettura_ammessa(
                v_chi, p_tabella, p_trigger,
                ARRAY['script.trgfn_padri_esistenti'],
                'un trigger PADRI_ESISTENTI');

    -- Una partizione nomina se stessa attraverso la radice.
    v_radice := COALESCE(pg_catalog.pg_partition_root(p_tabella), p_tabella);

    FOR v_fk IN
        SELECT a_c.attname AS fk_col,
               c.confrelid,
               a_p.attname AS ref_col,
               np.nspname || '.' || cp.relname AS padre
          FROM pg_catalog.pg_constraint c
          JOIN pg_catalog.pg_attribute a_c
            ON a_c.attrelid = c.conrelid
           AND a_c.attnum   = c.conkey[1]
          JOIN pg_catalog.pg_attribute a_p
            ON a_p.attrelid = c.confrelid
           AND a_p.attnum   = c.confkey[1]
          JOIN pg_catalog.pg_class cp     ON cp.oid = c.confrelid
          JOIN pg_catalog.pg_namespace np ON np.oid = cp.relnamespace
         WHERE c.conrelid = p_tabella
           AND c.contype  = 'f'
           AND cardinality(c.conkey) = 1
           AND NOT c.condeferrable
           -- l'autoriferimento: la FK giudica a fine istruzione, e
           -- accetta il padre scritto piu' avanti nella stessa
           AND c.confrelid NOT IN (p_tabella, v_radice)
         ORDER BY a_c.attnum, c.conname
    LOOP
        v_val := p_nuova ->> v_fk.fk_col;

        CONTINUE WHEN v_val IS NULL;
        CONTINUE WHEN p_vecchia IS NOT NULL
                  AND (p_vecchia ->> v_fk.fk_col) IS NOT DISTINCT FROM v_val;
        -- un padre che il proprietario non legge: parla la FK
        CONTINUE WHEN NOT pg_catalog.has_table_privilege(v_fk.confrelid, 'SELECT');
        -- un padre che il proprietario legge solo in parte (FORCE):
        -- un «non trovato» sarebbe falso, parla la FK, che legge senza RLS
        CONTINUE WHEN pg_catalog.row_security_active(v_fk.confrelid);

        SELECT * INTO v_t
          FROM dbops.fn_padre_trovato(v_chi, v_fk.confrelid, v_fk.ref_col, v_val, NULL);

        IF NOT v_t.configurato THEN
            RETURN QUERY SELECT v_fk.fk_col, v_fk.padre, v_fk.ref_col, v_val, v_t.dettaglio;
            RETURN;
        END IF;

        IF NOT v_t.trovato THEN
            RETURN QUERY SELECT v_fk.fk_col, v_fk.padre, v_fk.ref_col, v_val, NULL::text;
            RETURN;
        END IF;
    END LOOP;
END
$function$

COMMENT ON FUNCTION dbops.fn_trigger_padri_mancanti(p_tabella oid, p_trigger name, p_nuova jsonb, p_vecchia jsonb)
IS 'Per il trigger dell''automazione PADRI_ESISTENTI (script.trgfn_padri_esistenti): la prima FK monocolonna della tabella, in ordine di colonna, la cui chiave scritta all''INSERT o cambiata all''UPDATE il padre non ha. Restituisce la colonna, il padre (schema.tabella), la colonna referenziata (anche una UNIQUE che non e'' la chiave primaria) e il valore; dettaglio non NULL se la lettura non e'' configurata. Zero righe se ogni chiave esiste. Le FK le legge dal catalogo a ogni chiamata, quindi una FK nuova e'' coperta senza rigenerare niente. Tace, e lascia parlare la FK, dove un controllo riga per riga direbbe altro da lei: sulla chiave NULL, sulla chiave invariata all''UPDATE, sulla FK differibile (il padre puo'' arrivare piu'' avanti nella transazione), sulla FK verso la propria tabella o la radice della partizionata (la FK giudica a fine istruzione, e accetta il padre scritto piu'' avanti nella stessa), sul padre che il proprietario non puo'' leggere e su quello che legge solo in parte, sotto row security anche per lui. VOLATILE: vede le righe gia'' scritte dall''istruzione in corso; non quelle che scrivera'' dopo. Fuori dalla row security, come la FK: DEFINER del proprietario, risponde solo per il trigger del BB su una tabella del proprietario (dbops.fn_trigger_lettura_ammessa); il padre lo legge dbops.fn_padre_trovato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
