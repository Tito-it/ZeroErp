{% include-markdown "it/dbzero/dbops/manual/fn_pgtap_apri_distinta.md" %}
# ⚙️ Funzione `fn_pgtap_apri_distinta`

```sql
CREATE FUNCTION fn_pgtap_apri_distinta(p_centro_riscossione_id bigint, p_data_contabile date, p_data_registrazione date, p_ente_incasso_id bigint, p_lotto_id bigint, p_codice_stato_interno text, p_meta jsonb, p_origine character varying, p_emittente_fiscale_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_apri_distinta(p_centro_riscossione_id bigint, p_data_contabile date, p_data_registrazione date DEFAULT script.fn_data_operativa(), p_ente_incasso_id bigint DEFAULT NULL::bigint, p_lotto_id bigint DEFAULT NULL::bigint, p_codice_stato_interno text DEFAULT 'BOZZA'::text, p_meta jsonb DEFAULT '{}'::jsonb, p_origine character varying DEFAULT 'GENERATA'::character varying, p_emittente_fiscale_id bigint DEFAULT NULL::bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ambiente dbops.installazione.ambiente%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fixture dei test: la distinta di cui il caso ha bisogno,
    --   GENERATA o MANUALE, dal
    --   building block del get-or-create chiamato come
    --   proprietario. Rende l'id.
    --
    -- Regole:
    --   - in PRODUZIONE: E_DATI_DI_SVILUPPO_IN_PRODUZIONE,
    --     prima di ogni scrittura;
    --   - tutto il resto: il get-or-create e i trigger della
    --     tabella, nascita compresa.
    -- =========================================================
    v_ambiente := script.fn_ambiente_installazione();
    IF NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_apri_distinta',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    RETURN pagamenti.fn_get_or_create_vendite_contabile(
        p_centro_riscossione_id => p_centro_riscossione_id,
        p_data_contabile        => p_data_contabile,
        p_data_registrazione    => p_data_registrazione,
        p_ente_incasso_id       => p_ente_incasso_id,
        p_lotto_id              => p_lotto_id,
        p_codice_stato_interno  => p_codice_stato_interno,
        p_meta                  => p_meta,
        p_origine               => p_origine,
        p_emittente_fiscale_id  => p_emittente_fiscale_id);
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_apri_distinta(p_centro_riscossione_id bigint, p_data_contabile date, p_data_registrazione date, p_ente_incasso_id bigint, p_lotto_id bigint, p_codice_stato_interno text, p_meta jsonb, p_origine character varying, p_emittente_fiscale_id bigint)
IS 'Fixture dei test (pgTAP e test Django sul database vero): apre o riusa una distinta contabile con la firma di pagamenti.fn_get_or_create_vendite_contabile, che chiama come proprietario: il building block non e'' eseguibile dall''applicazione, e la testata e'' di sola lettura per lei. Serve dove il caso ha bisogno di una distinta che l''operatore non apre: GENERATA legata a un lotto, VALIDATA del fondo. La distinta MANUALE dell''operatore si apre dal verbo pagamenti.fn_apri_distinta. Giudicano il get-or-create e i trigger della tabella: la nascita in uno stato o da una strada che nessun processo produce resta E_CONTABILE_NASCITA_NON_AMMESSA anche da qui. L''emittente la distinta lo prende dal parametro, dal lotto o dalla sessione, e il guard di perimetro della tabella la giudica sull''utente di sessione. SECURITY DEFINER ed eseguibile dall''applicazione: per questo parte solo dove sono ammessi i dati di sviluppo (dbops.fn_dati_di_sviluppo_ammessi_su_valori sull''ambiente dell''installazione), e in PRODUZIONE solleva E_DATI_DI_SVILUPPO_IN_PRODUZIONE. Per una modifica diretta della testata o dei legami: dbops.fn_pgtap_scrivi_pagamenti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
