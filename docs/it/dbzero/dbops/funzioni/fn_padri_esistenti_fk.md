# ⚙️ Funzione `fn_padri_esistenti_fk`

```sql
CREATE FUNCTION fn_padri_esistenti_fk(p_tabella oid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_padri_esistenti_fk(p_tabella oid)
 RETURNS TABLE(vincolo name, fk_attnum smallint, fk_col name, padre oid, padre_nome text, ref_col name, per_struttura boolean, trigger_vivo boolean, tace text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    -- Scopo: per ogni FK della tabella, se il trigger
    --   PADRI_ESISTENTI la giudica (tace NULL) o perche' tace.
    WITH tab AS (
        SELECT p_tabella AS relid,
               -- una partizione nomina se stessa attraverso la radice
               COALESCE(pg_catalog.pg_partition_root(p_tabella)::oid,
                        p_tabella) AS radice
    ),
    fk AS (
        SELECT c.conname,
               c.conkey[1] AS fk_attnum,
               a_c.attname AS fk_col,
               c.confrelid,
               np.nspname || '.' || cp.relname AS padre_nome,
               a_p.attname AS ref_col,
               CASE
                   WHEN cardinality(c.conkey) <> 1 THEN 'PIU_COLONNE'
                   WHEN c.condeferrable THEN 'DIFFERIBILE'
                   -- la FK giudica a fine istruzione, e accetta il
                   -- padre scritto piu' avanti nella stessa
                   WHEN c.confrelid IN (t.relid, t.radice) THEN 'AUTORIFERIMENTO'
               END AS tace_struttura
          FROM tab t
          JOIN pg_catalog.pg_constraint c
            ON c.conrelid = t.relid
           AND c.contype  = 'f'
          JOIN pg_catalog.pg_class cp     ON cp.oid = c.confrelid
          JOIN pg_catalog.pg_namespace np ON np.oid = cp.relnamespace
          LEFT JOIN pg_catalog.pg_attribute a_c
            ON cardinality(c.conkey) = 1
           AND a_c.attrelid = c.conrelid
           AND a_c.attnum   = c.conkey[1]
          LEFT JOIN pg_catalog.pg_attribute a_p
            ON cardinality(c.confkey) = 1
           AND a_p.attrelid = c.confrelid
           AND a_p.attnum   = c.confkey[1]
         -- la FK verso una partizionata: PostgreSQL la realizza con
         -- un clone verso ogni partizione del padre, sulla stessa
         -- tabella. Non sono FK sue: si giudica la radice, che vede
         -- tutte le partizioni (una per una, una chiave di un'altra
         -- partizione sarebbe «inesistente»)
         WHERE NOT EXISTS (SELECT 1
                             FROM pg_catalog.pg_constraint pc
                            WHERE pc.oid     = c.conparentid
                              AND pc.conrelid = c.conrelid)
    )
    SELECT f.conname,
           f.fk_attnum,
           f.fk_col,
           f.confrelid,
           f.padre_nome,
           f.ref_col,
           f.tace_struttura IS NULL,
           EXISTS (SELECT 1
                     FROM pg_catalog.pg_trigger tg
                     JOIN pg_catalog.pg_proc p ON p.oid = tg.tgfoid
                     JOIN pg_catalog.pg_namespace pn ON pn.oid = p.pronamespace
                    WHERE tg.tgrelid = p_tabella
                      AND NOT tg.tgisinternal
                      AND pn.nspname = 'script'
                      AND p.proname = 'trgfn_padri_esistenti'),
           CASE
               WHEN f.tace_struttura IS NOT NULL THEN f.tace_struttura
               -- un padre che il proprietario non legge: parla la FK
               WHEN NOT pg_catalog.has_table_privilege(f.confrelid, 'SELECT')
                    THEN 'PADRE_NON_LEGGIBILE'
               -- un padre che il proprietario legge solo in parte (FORCE):
               -- un «non trovato» sarebbe falso, la FK legge senza RLS
               WHEN pg_catalog.row_security_active(f.confrelid)
                    THEN 'PADRE_SOTTO_RLS'
           END
      FROM fk f
     ORDER BY f.fk_attnum, f.conname;
$function$

COMMENT ON FUNCTION dbops.fn_padri_esistenti_fk(p_tabella oid)
IS 'Automazione PADRI_ESISTENTI, la regola per FK: una riga per ogni FK della tabella (anche di piu'' colonne; non i cloni che PostgreSQL crea, sulla stessa tabella, verso ogni partizione di un padre partizionato: si giudica la FK verso la radice), in ordine di prima colonna e di nome, con la colonna, il padre (oid e schema.tabella), la colonna referenziata (anche una UNIQUE che non e'' la chiave primaria; NULL sulla FK di piu'' colonne), per_struttura, trigger_vivo e tace. tace NULL: il trigger script.trgfn_padri_esistenti giudica la chiave di questa FK. Altrimenti il motivo per cui tace e lascia parlare la FK: PIU_COLONNE, DIFFERIBILE (il padre puo'' arrivare piu'' avanti nella transazione), AUTORIFERIMENTO (verso la tabella o la radice della partizionata: la FK giudica a fine istruzione), PADRE_NON_LEGGIBILE (il proprietario non ha SELECT sul padre), PADRE_SOTTO_RLS (il proprietario legge il padre solo in parte, FORCE ROW LEVEL SECURITY). per_struttura: nessuno dei primi tre, che decidono se il trigger e'' dovuto (dbops.fn_padri_esistenti_perimetro); gli ultimi due cambiano senza un DDL sulla figlia e li legge la sola dbops.fn_trigger_padri_mancanti, a ogni scrittura. trigger_vivo: la tabella ha un trigger su script.trgfn_padri_esistenti (anche il clone su una partizione). Una FK e'' coperta quando tace e'' NULL e trigger_vivo e'' vero. SECURITY DEFINER del proprietario: i due motivi del proprietario valgono per lui, chiunque chieda, come per il trigger; legge solo il catalogo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
