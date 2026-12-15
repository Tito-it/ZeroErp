{% include-markdown "it/dbzero/dbops/manual/fn_pgtap_crea_riga_contabile.md" %}
# ⚙️ Funzione `fn_pgtap_crea_riga_contabile`

```sql
CREATE FUNCTION fn_pgtap_crea_riga_contabile(p_dati jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_crea_riga_contabile(p_dati jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_righe    CONSTANT regclass := 'pagamenti.vendite_contabili_righe'::regclass;
    v_stato_id pagamenti.vendite_contabili_righe_stati.id%TYPE;
    v_riga     jsonb;  -- la riga scritta, per nome
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fixture dei test: una riga contabile nello stato che
    --   serve al caso. Rende la riga scritta.
    --
    -- Regole:
    --   - stato in cui si nasce, o assente: una scrittura sola;
    --   - ogni altro stato: la riga nasce DA_ABBINARE e poi
    --     passa allo stato chiesto;
    --   - ambiente, vincoli e trigger: quelli di
    --     dbops.fn_pgtap_scrivi_pagamenti, a ogni passo.
    -- =========================================================
    SELECT s.id INTO v_stato_id
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.id = (p_dati ->> 'stato_id')::bigint
       AND s.nascita_ammessa IS NOT TRUE;

    IF v_stato_id IS NULL THEN
        RETURN dbops.fn_pgtap_scrivi_pagamenti(c_righe, p_dati);
    END IF;

    v_riga := dbops.fn_pgtap_scrivi_pagamenti(
                  c_righe,
                  p_dati || jsonb_build_object('stato_id',
                      (SELECT s.id
                         FROM pagamenti.vendite_contabili_righe_stati s
                        WHERE s.codice_interno = 'DA_ABBINARE')));

    RETURN dbops.fn_pgtap_scrivi_pagamenti(
               c_righe,
               jsonb_build_object('stato_id', v_stato_id),
               jsonb_build_object('id', (v_riga ->> 'id')::bigint));
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_crea_riga_contabile(p_dati jsonb)
IS 'Fixture dei test (pgTAP e test Django sul database vero): crea una riga di una distinta contabile (pagamenti.vendite_contabili_righe) nello stato che serve al caso, e rende la riga scritta. In p_dati le colonne, per nome. Se in quello stato una riga nasce (vendite_contabili_righe_stati.nascita_ammessa), o se lo stato manca, e'' una scrittura sola; altrimenti la riga nasce DA_ABBINARE e poi passa allo stato chiesto, come nel dominio: serve per una riga SOSPESA o SCARTATA. Scrive da dbops.fn_pgtap_scrivi_pagamenti, che porta il cancello dell''ambiente (E_DATI_DI_SVILUPPO_IN_PRODUZIONE); giudicano i trigger e i vincoli della tabella a ogni passo, quindi uno stato con movimento resta rifiutato. Per provare la nascita stessa, o una modifica, si usa direttamente quella fixture; i gesti dell''operatore si provano dai verbi (pagamenti.fn_crea_riga_contabile e compagni). SECURITY DEFINER ed eseguibile dall''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
