{% include-markdown "it/dbzero/dbops/manual/fn_pgtap_scrivi_registro.md" %}
# ⚙️ Funzione `fn_pgtap_scrivi_registro`

```sql
CREATE FUNCTION fn_pgtap_scrivi_registro(p_tabella regclass, p_dati jsonb, p_dove jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_scrivi_registro(p_tabella regclass, p_dati jsonb, p_dove jsonb DEFAULT NULL::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_ammesse  CONSTANT regclass[] := ARRAY[
                   'dbops.processi'::regclass,
                   'dbops.coda_lavori_tipi'::regclass,
                   'dbops.pipeline_task_registry'::regclass,
                   'dbops.lock_columns_conditional'::regclass,
                   'dbops.automazione_chiusura_scadenze'::regclass,
                   'dbops.riferimenti_morti_esenzioni'::regclass,
                   'dbops.storico_scope_policy'::regclass];
    v_ambiente dbops.installazione.ambiente%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fixture dei test: inserire (p_dove NULL) o modificare
    --   (p_dove {colonna: valore}) una riga di un registro di
    --   dbops che l'app legge soltanto. Rende la riga scritta,
    --   NULL se l'UPDATE non trova righe.
    --
    -- Regole:
    --   - in PRODUZIONE: E_DATI_DI_SVILUPPO_IN_PRODUZIONE,
    --     prima di ogni scrittura;
    --   - tabella fuori elenco, p_dati non oggetto, p_dove
    --     vuoto: E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - tutto il resto: i trigger e i vincoli della tabella.
    -- =========================================================
    v_ambiente := script.fn_ambiente_installazione();
    IF NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_scrivi_registro',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    IF p_tabella IS NULL OR p_tabella <> ALL (c_ammesse) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_scrivi_registro', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tabella', p_tabella::text,
                               'ammesse', to_jsonb(c_ammesse::text[])),
            NULL::uuid,
            'dbops.fn_pgtap_scrivi_registro',
            'tabella fuori elenco: ' || COALESCE(p_tabella::text, 'NULL'));
    END IF;

    IF p_dati IS NULL OR jsonb_typeof(p_dati) <> 'object'
       OR (p_dove IS NOT NULL AND (jsonb_typeof(p_dove) <> 'object' OR p_dove = '{}'::jsonb)) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_scrivi_registro', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('dati', p_dati, 'dove', p_dove),
            NULL::uuid,
            'dbops.fn_pgtap_scrivi_registro',
            'dati non oggetto o condizione vuota');
    END IF;

    RETURN script.fn_scrivi_riga_da_jsonb(p_tabella, p_dati, p_dove);
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_scrivi_registro(p_tabella regclass, p_dati jsonb, p_dove jsonb)
IS 'Fixture dei test (pgTAP e test Django sul database vero): scrive una riga di un registro di dbops che l''applicazione legge soltanto (processi, coda_lavori_tipi, pipeline_task_registry, lock_columns_conditional, automazione_chiusura_scadenze, riferimenti_morti_esenzioni, storico_scope_policy), dalla primitiva script.fn_scrivi_riga_da_jsonb: p_dove NULL inserisce con le colonne di p_dati (le altre al DEFAULT), p_dove {colonna: valore} modifica le righe con quei valori. Rende la riga scritta, NULL se la modifica non trova righe. Serve a un test che deve girare come applicazione, sotto RLS, e costruisce il caso con una riga di registro; un test il cui soggetto e'' il registro gira col runner owner e scrive da se''. I registri il cui testo diventa DDL del proprietario (fk_index_policy, automazione_overlap) sono fuori elenco. Giudicano i trigger e i vincoli della tabella. SECURITY DEFINER ed eseguibile dall''applicazione: per questo parte solo dove sono ammessi i dati di sviluppo (dbops.fn_dati_di_sviluppo_ammessi_su_valori sull''ambiente dell''installazione), e in PRODUZIONE solleva E_DATI_DI_SVILUPPO_IN_PRODUZIONE. Tabella fuori elenco, p_dati che non e'' un oggetto, p_dove vuoto: E_SCRIPT_CHIAMATA_NON_VALIDA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
