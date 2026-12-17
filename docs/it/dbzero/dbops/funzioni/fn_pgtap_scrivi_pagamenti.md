# ⚙️ Funzione `fn_pgtap_scrivi_pagamenti`

```sql
CREATE FUNCTION fn_pgtap_scrivi_pagamenti(p_tabella regclass, p_dati jsonb, p_dove jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_scrivi_pagamenti(p_tabella regclass, p_dati jsonb, p_dove jsonb DEFAULT NULL::jsonb)
 RETURNS jsonb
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
                   'pagamenti.vendite_contabili_lotti'::regclass,
                   'pagamenti.vendite_contabili_righe'::regclass,
                   'pagamenti.enti_incasso'::regclass];
    v_ambiente dbops.installazione.ambiente%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fixture dei test: inserire (p_dove NULL) o modificare
    --   (p_dove {colonna: valore}) una riga di una tabella di
    --   pagamenti che l'app legge soltanto. Rende la riga
    --   scritta, NULL se l'UPDATE non trova righe.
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
            'dbops', 'dbops.fn_pgtap_scrivi_pagamenti',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    IF p_tabella IS NULL OR p_tabella <> ALL (c_ammesse) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_scrivi_pagamenti', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('tabella', p_tabella::text,
                               'ammesse', to_jsonb(c_ammesse::text[])),
            NULL::uuid,
            'dbops.fn_pgtap_scrivi_pagamenti',
            'tabella fuori elenco: ' || COALESCE(p_tabella::text, 'NULL'));
    END IF;

    IF p_dati IS NULL OR jsonb_typeof(p_dati) <> 'object'
       OR (p_dove IS NOT NULL AND (jsonb_typeof(p_dove) <> 'object' OR p_dove = '{}'::jsonb)) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_scrivi_pagamenti', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('dati', p_dati, 'dove', p_dove),
            NULL::uuid,
            'dbops.fn_pgtap_scrivi_pagamenti',
            'dati non oggetto o condizione vuota');
    END IF;

    RETURN script.fn_scrivi_riga_da_jsonb(p_tabella, p_dati, p_dove);
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_scrivi_pagamenti(p_tabella regclass, p_dati jsonb, p_dove jsonb)
IS 'Fixture dei test (pgTAP e test Django sul database vero): scrive una riga di una tabella di pagamenti che l''applicazione legge soltanto (vendite_movimenti, sistemazioni, le due matrici delle transizioni, i due cataloghi degli stati, centri_riscossione, enti_incasso, sepa_mandati, la testata della distinta vendite_contabili, i suoi legami vendite_contabili_lotti e le sue righe vendite_contabili_righe), dalla primitiva script.fn_scrivi_riga_da_jsonb: p_dove NULL inserisce con le colonne di p_dati (le altre al DEFAULT), p_dove {colonna: valore} modifica le righe con quei valori. Rende la riga scritta, NULL se la modifica non trova righe. Serve dove il caso e'' la tabella: un movimento a mano, un centro di compensazione, un mandato da far avanzare, un cambio di stato della distinta da far giudicare ai suoi trigger. La distinta intera la apre dbops.fn_pgtap_apri_distinta. Giudicano i trigger e i vincoli della tabella, come per ogni scrittura; la riga si scrive col proprietario, fuori dalla row security, e il guard di perimetro (script.trgfn_guard_emittente_scope, dove la tabella lo monta) la giudica sull''utente di sessione. Le scritture del dominio si provano dai verbi (pagamenti.fn_posta_contabile, pagamenti.fn_crea_sistemazione, pagamenti.fn_conferma_sistemazione, pagamenti.fn_apri_distinta, pagamenti.fn_modifica_distinta, pagamenti.fn_cambia_stato_distinta, pagamenti.fn_crea_riga_contabile, pagamenti.fn_modifica_riga_contabile, pagamenti.fn_abbina_riga_contabile, pagamenti.fn_cambia_stato_riga_contabile, pagamenti.fn_elimina_riga_contabile). SECURITY DEFINER ed eseguibile dall''applicazione: per questo parte solo dove sono ammessi i dati di sviluppo (dbops.fn_dati_di_sviluppo_ammessi_su_valori sull''ambiente dell''installazione), e in PRODUZIONE solleva E_DATI_DI_SVILUPPO_IN_PRODUZIONE. Tabella fuori elenco, p_dati che non e'' un oggetto, p_dove vuoto: E_SCRIPT_CHIAMATA_NON_VALIDA. La gemella che cancella: dbops.fn_pgtap_cancella_pagamenti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
