# ⚙️ Funzione `fn_pgtap_registra_distinta`

```sql
CREATE FUNCTION fn_pgtap_registra_distinta(p_contabile_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_registra_distinta(p_contabile_id bigint)
 RETURNS TABLE(movimenti_creati integer, righe_postate integer, righe_da_attribuire integer, righe_scartate integer, totale_postato numeric, totale_da_attribuire numeric, esito text)
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ambiente        dbops.installazione.ambiente%TYPE;
    -- NUDI di proposito: conteggi, non colonne.
    v_righe_abbinate  integer;
    v_righe_sospese   integer;
    v_totale_abbinate pagamenti.vendite_contabili_righe.importo%TYPE;
    v_totale_sospese  pagamenti.vendite_contabili_righe.importo%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fixture dei test: registrare una distinta col verbo
    --   pagamenti.fn_posta_contabile, con la dichiarazione
    --   calcolata dalle righe che chi chiama vede.
    --
    -- Regole:
    --   - in PRODUZIONE: E_DATI_DI_SVILUPPO_IN_PRODUZIONE,
    --     prima di ogni lettura;
    --   - la partizione e' quella del nucleo: abbinate le righe
    --     attive il cui stato alla registrazione pretende la
    --     fattura, sospese quelle il cui stato alla
    --     registrazione non la pretende;
    --   - tutto il resto: il verbo.
    -- =========================================================
    v_ambiente := script.fn_ambiente_installazione();
    IF NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_registra_distinta',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    SELECT COUNT(*) FILTER (WHERE arrivo.richiede_abbinamento IS TRUE)::integer,
           COALESCE(SUM(cr.importo) FILTER (WHERE arrivo.richiede_abbinamento IS TRUE), 0),
           COUNT(*) FILTER (WHERE arrivo.richiede_abbinamento IS NOT TRUE)::integer,
           COALESCE(SUM(cr.importo) FILTER (WHERE arrivo.richiede_abbinamento IS NOT TRUE), 0)
      INTO v_righe_abbinate, v_totale_abbinate,
           v_righe_sospese, v_totale_sospese
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili_righe_stati partenza ON partenza.id = cr.stato_id
      JOIN pagamenti.vendite_contabili_righe_stati arrivo
        ON arrivo.codice_interno = partenza.codice_interno_alla_registrazione
     WHERE cr.contabile_id = p_contabile_id
       AND cr.attivo IS TRUE;

    RETURN QUERY
    SELECT * FROM pagamenti.fn_posta_contabile(
        p_contabile_id,
        v_righe_abbinate, v_totale_abbinate,
        v_righe_sospese,  v_totale_sospese);
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_registra_distinta(p_contabile_id bigint)
IS 'Fixture dei test (pgTAP e test Django sul database vero): registra una distinta contabile col verbo pagamenti.fn_posta_contabile, passandogli la dichiarazione calcolata dalle righe come la calcola il nucleo pagamenti.fn_registra_distinta_interna: righe e totale delle abbinate (le righe attive il cui stato alla registrazione pretende la fattura) e delle sospese (quelle il cui stato alla registrazione non la pretende). Rende l''esito del verbo. Serve ai test che registrano per arrivare al loro caso (un saldo, una rata, una porta); i test della dichiarazione chiamano il verbo coi numeri scritti. SECURITY INVOKER: legge le righe e registra come chi la chiama, e permesso, perimetro e distinta non trovata li giudica il verbo. Eseguibile dall''applicazione: per questo parte solo dove sono ammessi i dati di sviluppo (dbops.fn_dati_di_sviluppo_ammessi_su_valori sull''ambiente dell''installazione), e in PRODUZIONE solleva E_DATI_DI_SVILUPPO_IN_PRODUZIONE, perche'' fuori dai test la dichiarazione e'' quella che l''operatore ha visto. Le gemelle: dbops.fn_pgtap_apri_distinta, dbops.fn_pgtap_scrivi_pagamenti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
