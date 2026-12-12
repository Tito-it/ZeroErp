# ⚙️ Funzione `fn_pgtap_inserisci_veste`

```sql
CREATE FUNCTION fn_pgtap_inserisci_veste(p_campi jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_inserisci_veste(p_campi jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_ammesse  CONSTANT text[] := ARRAY['auth_user_id', 'soggetto_ruolo_id', 'ruolo_applicativo',
                                        'emittente_soggetto_ruolo_id', 'attivo',
                                        'valido_dal', 'valido_al'];
    v_ambiente dbops.installazione.ambiente%TYPE;
    v_fuori    text[];  -- chiavi di p_campi: nomi, non una colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fixture dei test: inserire una veste nuda con le
    --   colonne di p_campi. Rende l'id.
    --
    -- Regole:
    --   - in PRODUZIONE: E_DATI_DI_SVILUPPO_IN_PRODUZIONE,
    --     prima di ogni scrittura;
    --   - p_campi non oggetto o vuoto, una chiave fuori elenco:
    --     E_SCRIPT_CHIAMATA_NON_VALIDA;
    --   - tutto il resto: i trigger e i vincoli della tabella.
    -- =========================================================
    v_ambiente := script.fn_ambiente_installazione();
    IF NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_inserisci_veste',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    IF p_campi IS NULL OR jsonb_typeof(p_campi) <> 'object' OR p_campi = '{}'::jsonb THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_inserisci_veste', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('campi', p_campi),
            NULL::uuid,
            'dbops.fn_pgtap_inserisci_veste',
            'colonne della veste mancanti');
    END IF;

    SELECT array_agg(k ORDER BY k)
      INTO v_fuori
      FROM jsonb_object_keys(p_campi) k
     WHERE k <> ALL (c_ammesse);

    IF v_fuori IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_inserisci_veste', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('fuori_elenco', to_jsonb(v_fuori),
                               'ammesse', to_jsonb(c_ammesse)),
            NULL::uuid,
            'dbops.fn_pgtap_inserisci_veste',
            'colonne non ammesse: ' || array_to_string(v_fuori, ', '));
    END IF;

    RETURN (script.fn_scrivi_riga_da_jsonb(
                'anagrafiche.identita_digitali'::regclass, p_campi) ->> 'id')::bigint;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_inserisci_veste(p_campi jsonb)
IS 'Fixture dei test (pgTAP e test Django sul database vero): inserisce una veste nuda con le colonne nominate in p_campi, fra auth_user_id, soggetto_ruolo_id, ruolo_applicativo, emittente_soggetto_ruolo_id, attivo, valido_dal e valido_al; le altre prendono il DEFAULT. Serve dove il caso e'' la tabella: una seconda veste OPERATORE, un tipo ritirato, un ruolo incoerente. Giudicano i trigger e i vincoli della tabella, come per ogni inserimento. La veste esterna di un caso normale nasce da dbops.fn_pgtap_crea_veste, l''operatore da dbops.fn_pgtap_crea_operatore_umano. Il segno della revoca non si scrive da qui. Rende l''id. SECURITY DEFINER ed eseguibile dall''applicazione, che non inserisce identita_digitali direttamente: per questo parte solo dove sono ammessi i dati di sviluppo (dbops.fn_dati_di_sviluppo_ammessi_su_valori sull''ambiente dell''installazione), e in PRODUZIONE solleva E_DATI_DI_SVILUPPO_IN_PRODUZIONE. p_campi vuoto o con una chiave fuori elenco: E_SCRIPT_CHIAMATA_NON_VALIDA. Le gemelle: dbops.fn_pgtap_imposta_veste e dbops.fn_pgtap_cancella_veste.';
```

</div>

---
{% include-markdown "signature-core.md" %}
