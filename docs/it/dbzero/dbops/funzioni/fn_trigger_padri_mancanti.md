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
    v_fk     record;  -- riga di dbops.fn_padri_esistenti_fk
    v_t      record;  -- riga di dbops.fn_padre_trovato
    -- la chiave come la scrive la figlia: testo, il tipo lo da' la colonna del padre
    v_val    text;
BEGIN
    -- =========================================================
    -- Scopo:
    --   La prima FK della tabella, fra quelle che
    --   dbops.fn_padri_esistenti_fk non fa tacere, la cui
    --   chiave, scritta all'INSERT o cambiata all'UPDATE, il
    --   padre non ha. Zero righe: tutte le chiavi esistono (o
    --   la FK tace).
    --
    -- Uso (dalla funzione trigger):
    --   SELECT * FROM dbops.fn_trigger_padri_mancanti(
    --       TG_RELID, TG_NAME, to_jsonb(NEW), to_jsonb(OLD) | NULL);
    --
    -- Tace (la FK parla da se'): chiave NULL, chiave invariata
    -- all'UPDATE, e ogni FK per cui il BB da' un motivo.
    -- Solleva E_DBOPS_CHIAMATA_NON_VALIDA se il trigger non e' del
    -- BB o la tabella non e' del proprietario.
    -- =========================================================

    PERFORM dbops.fn_trigger_lettura_ammessa(
                v_chi, p_tabella, p_trigger,
                ARRAY['script.trgfn_padri_esistenti'],
                'un trigger PADRI_ESISTENTI');

    FOR v_fk IN
        SELECT f.fk_col, f.padre, f.padre_nome, f.ref_col
          FROM dbops.fn_padri_esistenti_fk(p_tabella) AS f
         WHERE f.tace IS NULL
         ORDER BY f.fk_attnum, f.vincolo
    LOOP
        v_val := p_nuova ->> v_fk.fk_col;

        CONTINUE WHEN v_val IS NULL;
        CONTINUE WHEN p_vecchia IS NOT NULL
                  AND (p_vecchia ->> v_fk.fk_col) IS NOT DISTINCT FROM v_val;

        SELECT * INTO v_t
          FROM dbops.fn_padre_trovato(v_chi, v_fk.padre, v_fk.ref_col, v_val, NULL);

        IF NOT v_t.configurato THEN
            RETURN QUERY SELECT v_fk.fk_col, v_fk.padre_nome, v_fk.ref_col, v_val, v_t.dettaglio;
            RETURN;
        END IF;

        IF NOT v_t.trovato THEN
            RETURN QUERY SELECT v_fk.fk_col, v_fk.padre_nome, v_fk.ref_col, v_val, NULL::text;
            RETURN;
        END IF;
    END LOOP;
END
$function$

COMMENT ON FUNCTION dbops.fn_trigger_padri_mancanti(p_tabella oid, p_trigger name, p_nuova jsonb, p_vecchia jsonb)
IS 'Per il trigger dell''automazione PADRI_ESISTENTI (script.trgfn_padri_esistenti): la prima FK della tabella, in ordine di colonna, fra quelle che dbops.fn_padri_esistenti_fk non fa tacere (sede della regola: di una colonna, non differibile, non verso la propria tabella o la radice della partizionata, padre che il proprietario legge per intero), la cui chiave scritta all''INSERT o cambiata all''UPDATE il padre non ha. Restituisce la colonna, il padre (schema.tabella), la colonna referenziata (anche una UNIQUE che non e'' la chiave primaria) e il valore; dettaglio non NULL se la lettura non e'' configurata. Zero righe se ogni chiave esiste. Le FK le legge dal catalogo a ogni chiamata, quindi una FK nuova e'' coperta senza rigenerare niente. Tace anche sulla chiave NULL e su quella invariata all''UPDATE. VOLATILE: vede le righe gia'' scritte dall''istruzione in corso; non quelle che scrivera'' dopo. Fuori dalla row security, come la FK: DEFINER del proprietario, risponde solo per il trigger del BB su una tabella del proprietario (dbops.fn_trigger_lettura_ammessa); il padre lo legge dbops.fn_padre_trovato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
