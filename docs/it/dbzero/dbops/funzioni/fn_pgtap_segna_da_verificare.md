# ⚙️ Funzione `fn_pgtap_segna_da_verificare`

```sql
CREATE FUNCTION fn_pgtap_segna_da_verificare(p_soggetto_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_segna_da_verificare(p_soggetto_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ambiente dbops.installazione.ambiente%TYPE;
BEGIN
    v_ambiente := script.fn_ambiente_installazione();
    IF NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_segna_da_verificare',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_segna_da_verificare', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            'dbops.fn_pgtap_segna_da_verificare',
            'soggetto mancante');
    END IF;

    UPDATE anagrafiche.soggetti s
       SET da_verificare = true
     WHERE s.id = p_soggetto_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_segna_da_verificare', 'E_SOGGETTO_NOT_FOUND',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            p_soggetto_id::text);
    END IF;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_segna_da_verificare(p_soggetto_id uuid)
IS 'Fixture dei test (pgTAP e test Django sul database vero): accende il segno da_verificare sul soggetto, come fara'' la conferma di un''iscrizione che lo crea. Gli altri trigger della tabella scattano come per ogni scrittura. SECURITY DEFINER ed eseguibile dall''applicazione, che il segno non lo scrive (E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO): parte solo dove sono ammessi i dati di sviluppo (dbops.fn_dati_di_sviluppo_ammessi_su_valori sull''ambiente dell''installazione), e in PRODUZIONE solleva E_DATI_DI_SVILUPPO_IN_PRODUZIONE. Id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA; soggetto assente: E_SOGGETTO_NOT_FOUND. Lo spegne il verbo, anagrafiche.fn_verifica_soggetto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
