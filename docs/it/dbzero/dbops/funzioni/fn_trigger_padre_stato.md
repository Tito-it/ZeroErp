{% include-markdown "it/dbzero/dbops/manual/fn_trigger_padre_stato.md" %}
# ⚙️ Funzione `fn_trigger_padre_stato`

```sql
CREATE FUNCTION fn_trigger_padre_stato(p_tabella oid, p_trigger name, p_valore text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_trigger_padre_stato(p_tabella oid, p_trigger name, p_valore text)
 RETURNS TABLE(configurato boolean, trovato boolean, valore jsonb, dettaglio text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi   CONSTANT dbops.error_log.function_name%TYPE := 'dbops.fn_trigger_padre_stato';
    v_m     record;  -- riga di dbops.fn_trigger_lettura_ammessa
    v_g     record;  -- riga di dbops.fn_trigger_attivo_argomenti
    v_padre pg_catalog.pg_class.oid%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Lo stato del padre di un trigger require (la colonna che il
    --   montaggio dichiara: attivo, oppure obsoleto_dal), e se la
    --   riga padre esiste, letti fuori dalla row security.
    --
    -- Uso (dalla funzione trigger):
    --   SELECT * FROM dbops.fn_trigger_padre_stato(TG_RELID, TG_NAME, v_fk);
    --
    -- configurato = false (con dettaglio): il montaggio nomina una
    --   tabella o una colonna che non c'e'; il trigger sceglie il codice.
    -- Solleva E_DBOPS_CHIAMATA_NON_VALIDA se il trigger non e' un
    --   require, se la sua tabella non e' del proprietario
    --   (dbops.fn_trigger_lettura_ammessa), o se il padre e' sotto
    --   row security anche per il proprietario (dbops.fn_padre_trovato).
    -- =========================================================

    SELECT * INTO v_m
      FROM dbops.fn_trigger_lettura_ammessa(
               v_chi, p_tabella, p_trigger,
               ARRAY['dbops.trgfn_child_requires_active_parent',
                     'dbops.trgfn_child_requires_non_obsolete_parent'],
               'un trigger require ATTIVO');

    SELECT * INTO v_g
      FROM dbops.fn_trigger_attivo_argomenti(v_m.funzione, dbops.fn_trigger_argomenti(v_m.tgargs));

    IF NOT v_g.valido THEN
        RETURN QUERY SELECT false, NULL::boolean, NULL::jsonb, v_g.dettaglio;
        RETURN;
    END IF;

    SELECT c.oid
      INTO v_padre
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE n.nspname = v_g.padre_schema
       AND c.relname = v_g.padre_tabella
       AND c.relkind IN ('r', 'p');

    IF v_padre IS NULL THEN
        RETURN QUERY SELECT false, NULL::boolean, NULL::jsonb,
            format('la tabella padre %s.%s non esiste', v_g.padre_schema, v_g.padre_tabella);
        RETURN;
    END IF;

    RETURN QUERY
        SELECT t.configurato, t.trovato, t.valore, t.dettaglio
          FROM dbops.fn_padre_trovato(v_chi, v_padre, v_g.ref_col, p_valore, v_g.stato_col) AS t;
END
$function$

COMMENT ON FUNCTION dbops.fn_trigger_padre_stato(p_tabella oid, p_trigger name, p_valore text)
IS 'Lo stato del padre di un trigger require ATTIVO (dbops.trgfn_child_requires_active_parent, dbops.trgfn_child_requires_non_obsolete_parent), letto fuori dalla row security: configurato, trovato, valore (jsonb: la colonna di stato che il montaggio dichiara, attivo o obsoleto_dal) e dettaglio. Riceve il trigger (tabella e nome) e la chiave del padre come la scrive la figlia; gli argomenti li legge dal montaggio con dbops.fn_trigger_attivo_argomenti, mai dal chiamante. configurato = false, con il motivo in dettaglio, se il montaggio nomina una tabella o una colonna che non esiste: il codice lo sceglie il trigger. trovato = false se nessuna riga padre ha quella chiave (possibile solo dove il collegamento non e'' una FK). Solleva E_DBOPS_CHIAMATA_NON_VALIDA se il trigger non e'' un require ATTIVO o se la sua tabella non e'' del proprietario di questa funzione (dbops.fn_trigger_lettura_ammessa: gli argomenti devono averli scritti le migrazioni), o se il padre e'' sotto row security anche per il proprietario (dbops.fn_padre_trovato, che fa anche la lettura). 🔴 Fuori dalla row security perche'' lo stato di un padre non dipende da chi guarda, e il require differito legge al commit, col contesto di chi chiude la transazione. ⚠️ DEFINER del PROPRIETARIO, non di un superuser: attraversa la row security perche'' il proprietario delle tabelle e'' anche il suo, con la RLS abilitata e non forzata; lo presidia dbops/test-guard-attivo-occhi-del-proprietario-v1.';
```

</div>

---
{% include-markdown "signature-core.md" %}
