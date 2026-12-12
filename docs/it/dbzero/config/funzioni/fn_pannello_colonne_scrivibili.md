{% include-markdown "it/dbzero/config/manual/fn_pannello_colonne_scrivibili.md" %}
# ⚙️ Funzione `fn_pannello_colonne_scrivibili`

```sql
CREATE FUNCTION fn_pannello_colonne_scrivibili(p_tabella text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_pannello_colonne_scrivibili(p_tabella text)
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: dire quali colonne il pannello di configurazione scrive per una
--   tabella della lista (pannello = true), nell'ordine della tabella.
--   NULL se il pannello non gestisce la tabella.
-- Dove non nascono righe nuove (ammette_righe_nuove = false) ogni riga e'
--   del software, e si propongono solo le colonne dell'installazione: fuori
--   quelle del software e quelle libere (meta), che il seed riscrive a ogni
--   ricarica. Dove nascono, restano tutte: una riga nuova le vuole, e sulle
--   righe del software le ferma il trigger del primo impianto.
DECLARE
    -- Le colonne che scrive il DB per ogni riga: il pannello non le tocca.
    c_di_sistema CONSTANT text[] := ARRAY['id', 'uid']::text[] || script.fn_colonne_audit();
    v_relid      oid;
    v_nuove      config.tabelle_gestibili.ammette_righe_nuove%TYPE;
    v_colonne    text[];
    -- text[]: le colonne che il seed riscrive, del software e libere
    v_del_seed   text[] := ARRAY[]::text[];
BEGIN
    SELECT c.oid, tg.ammette_righe_nuove
      INTO v_relid, v_nuove
      FROM config.tabelle_gestibili tg
      JOIN pg_catalog.pg_namespace n ON n.nspname = tg.schema_tabella
      JOIN pg_catalog.pg_class c     ON c.relnamespace = n.oid
                                    AND c.relname = tg.nome_tabella
                                    AND c.relkind IN ('r', 'p')
     WHERE tg.codice_interno = p_tabella
       AND tg.pannello;

    IF v_relid IS NULL THEN
        RETURN NULL;
    END IF;

    IF NOT v_nuove THEN
        -- le libere le dice la grammatica del primo impianto, qualunque forma
        SELECT dbops.fn_seed_colonne_del_software(v_relid::regclass) || g.colonne_libere
          INTO v_del_seed
          FROM dbops.fn_seed_primo_impianto_argomenti(ARRAY['RIGA']) AS g;
    END IF;

    SELECT array_agg(a.attname::text ORDER BY a.attnum)
      INTO v_colonne
      FROM pg_catalog.pg_attribute a
     WHERE a.attrelid = v_relid
       AND a.attnum > 0
       AND NOT a.attisdropped
       AND a.attgenerated = ''
       AND a.attidentity <> 'a'
       AND a.attname::text <> ALL (c_di_sistema)
       AND a.attname::text <> ALL (v_del_seed);

    RETURN COALESCE(v_colonne, ARRAY[]::text[]);
END;
$function$

COMMENT ON FUNCTION config.fn_pannello_colonne_scrivibili(p_tabella text)
IS 'Check pura: le colonne che il pannello di configurazione scrive per una tabella di config.tabelle_gestibili con pannello = true (p_tabella = codice_interno, schema.tabella), nell''ordine della tabella. Escluse le colonne che scrive il DB per ogni riga (id, audit, tx_id, uid), le generate e le identity ALWAYS; e, dove non nascono righe nuove (ammette_righe_nuove = false), le colonne che il seed riscrive: quelle del software (dbops.fn_seed_colonne_del_software) e quelle libere, come meta (dbops.fn_seed_primo_impianto_argomenti). NULL se il pannello non gestisce la tabella (fuori lista, pannello = false, inesistente): a sollevare e'' il verbo. Sede unica della regola: la chiama config.fn_pannello_scrivi (passo 2) e la legge il metadata del backend per i campi del form. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
