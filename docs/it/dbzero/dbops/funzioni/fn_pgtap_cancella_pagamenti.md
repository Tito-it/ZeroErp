# ⚙️ Funzione `fn_pgtap_cancella_pagamenti`

```sql
CREATE FUNCTION fn_pgtap_cancella_pagamenti(p_tabella regclass, p_dove jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_cancella_pagamenti(p_tabella regclass, p_dove jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_ammesse  CONSTANT regclass[] := ARRAY[
                   'pagamenti.vendite_movimenti'::regclass,
                   'pagamenti.sistemazioni'::regclass,
                   'pagamenti.transizioni_stati_contabile'::regclass,
                   'pagamenti.transizioni_stati_contabile_riga'::regclass,
                   'pagamenti.vendite_contabili_stati'::regclass,
                   'pagamenti.vendite_contabili_righe_stati'::regclass,
                   'pagamenti.centri_riscossione'::regclass,
                   'pagamenti.sepa_mandati'::regclass,
                   'pagamenti.vendite_contabili'::regclass,
                   'pagamenti.vendite_contabili_righe'::regclass,
                   'pagamenti.enti_incasso'::regclass];
    v_ambiente dbops.installazione.ambiente%TYPE;
    v_righe    bigint;  -- ROW_COUNT: un conteggio, non una colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fixture dei test: cancellare le righe di una tabella di
    --   pagamenti che l'app non cancella, quelle che
    --   contengono p_dove (to_jsonb(riga) @> p_dove). Rende
    --   quante.
    --
    -- Regole:
    --   - in PRODUZIONE: E_DATI_DI_SVILUPPO_IN_PRODUZIONE,
    --     prima di ogni cancellazione;
    --   - tabella fuori elenco, p_dove non oggetto o vuoto
    --     (cancellerebbe tutto): E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - tutto il resto: i trigger e i vincoli della tabella.
    -- =========================================================
    v_ambiente := script.fn_ambiente_installazione();
    IF NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_cancella_pagamenti',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    IF p_tabella IS NULL OR p_tabella <> ALL (c_ammesse) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_cancella_pagamenti', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tabella', p_tabella::text,
                               'ammesse', to_jsonb(c_ammesse::text[])),
            NULL::uuid,
            'dbops.fn_pgtap_cancella_pagamenti',
            'tabella fuori elenco: ' || COALESCE(p_tabella::text, 'NULL'));
    END IF;

    IF p_dove IS NULL OR jsonb_typeof(p_dove) <> 'object' OR p_dove = '{}'::jsonb THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_cancella_pagamenti', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('dove', p_dove),
            NULL::uuid,
            'dbops.fn_pgtap_cancella_pagamenti',
            'condizione mancante o vuota');
    END IF;

    EXECUTE format('DELETE FROM %s t WHERE to_jsonb(t) @> $1', p_tabella)
      USING p_dove;
    GET DIAGNOSTICS v_righe = ROW_COUNT;
    RETURN v_righe;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_cancella_pagamenti(p_tabella regclass, p_dove jsonb)
IS 'Fixture dei test (pgTAP e test Django sul database vero): cancella le righe di una tabella di pagamenti che l''applicazione non cancella (vendite_movimenti, sistemazioni, le due matrici delle transizioni, i due cataloghi degli stati, centri_riscossione, enti_incasso, sepa_mandati, vendite_contabili, vendite_contabili_righe) che contengono p_dove: to_jsonb(riga) @> p_dove, quindi anche dentro meta ({"meta": {"test_scope": ...}}). Rende quante righe. Serve a ripulire le righe di prova e a provare i guard di cancellazione: giudicano i trigger e i vincoli della tabella; la cancellazione si fa col proprietario, senza il perimetro della sessione. SECURITY DEFINER ed eseguibile dall''applicazione: per questo parte solo dove sono ammessi i dati di sviluppo (dbops.fn_dati_di_sviluppo_ammessi_su_valori sull''ambiente dell''installazione), e in PRODUZIONE solleva E_DATI_DI_SVILUPPO_IN_PRODUZIONE. Tabella fuori elenco, p_dove mancante, non oggetto o vuoto (cancellerebbe tutto): E_SCRIPT_CHIAMATA_NON_VALIDA. La gemella che scrive: dbops.fn_pgtap_scrivi_pagamenti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
