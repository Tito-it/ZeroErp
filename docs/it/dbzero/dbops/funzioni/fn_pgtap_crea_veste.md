# ⚙️ Funzione `fn_pgtap_crea_veste`

```sql
CREATE FUNCTION fn_pgtap_crea_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_attivo boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_crea_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_attivo boolean)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ambiente dbops.installazione.ambiente%TYPE;
    v_azienda  anagrafiche.identita_digitali.emittente_soggetto_ruolo_id%TYPE := p_emittente_soggetto_ruolo_id;
    v_aziende  bigint[];  -- gli emittenti dei conti del ruolo: %TYPE[] non e' sintassi
BEGIN
    -- La porta dei dati di sviluppo: in produzione una fixture non scrive.
    v_ambiente := script.fn_ambiente_installazione();
    IF NOT dbops.fn_dati_di_sviluppo_ammessi_su_valori(v_ambiente) THEN
        PERFORM script.fn_log_and_raise_error(
            'dbops', 'dbops.fn_pgtap_crea_veste',
            'E_DATI_DI_SVILUPPO_IN_PRODUZIONE',
            jsonb_build_object('ambiente', v_ambiente),
            NULL::uuid,
            v_ambiente);
    END IF;

    -- La veste CLIENTE senza azienda prende quella dei conti del ruolo,
    --   se e' una sola (D-VC-8: la veste vede i conti con la sua azienda).
    IF p_ruolo_applicativo = 'CLIENTE'::config.ruolo_applicativo AND v_azienda IS NULL THEN
        SELECT array_agg(DISTINCT script.fn_get_ba_emittente_sr_id_installazione(ba.id))
          INTO v_aziende
          FROM anagrafiche.billing_account ba
         WHERE ba.soggetto_ruolo_id = p_soggetto_ruolo_id;
        IF coalesce(cardinality(v_aziende), 0) <> 1 THEN
            PERFORM script.fn_log_and_raise_error(
                'dbops', 'dbops.fn_pgtap_crea_veste', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
                jsonb_build_object('soggetto_ruolo_id', p_soggetto_ruolo_id,
                                   'aziende_dei_conti', to_jsonb(v_aziende)),
                NULL::uuid,
                'dbops.fn_pgtap_crea_veste',
                'la veste CLIENTE senza azienda vuole un ruolo coi conti su un''azienda sola');
        END IF;
        v_azienda := v_aziende[1];
    END IF;

    -- Gli argomenti li controlla la madre, il resto i guard della tabella.
    RETURN anagrafiche.fn_crea_veste(p_auth_user_id, p_soggetto_ruolo_id, p_ruolo_applicativo,
                                     v_azienda, p_attivo);
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_crea_veste(p_auth_user_id integer, p_soggetto_ruolo_id bigint, p_ruolo_applicativo config.ruolo_applicativo, p_emittente_soggetto_ruolo_id bigint, p_attivo boolean)
IS 'Fixture dei test (pgTAP e test Django sul database vero): fa nascere una veste esterna dalla madre anagrafiche.fn_crea_veste (CLIENTE con l''azienda, FORNITORE_PORTALE senza), accesa o spenta, e ne rende l''id. Una veste CLIENTE con l''azienda NULL prende quella dei conti del ruolo, se e'' una sola (script.fn_get_ba_emittente_sr_id_installazione): e'' il caso dei clienti nati dai builder; nessun conto o conti su piu'' aziende, E_SCRIPT_CHIAMATA_NON_VALIDA. Senza permesso, come la madre: la nascita col permesso e'' il verbo anagrafiche.fn_invita_veste. Parte solo dove sono ammessi i dati di sviluppo (dbops.fn_dati_di_sviluppo_ammessi_su_valori sull''ambiente dell''installazione); in PRODUZIONE E_DATI_DI_SVILUPPO_IN_PRODUZIONE. SECURITY DEFINER ed eseguibile dall''applicazione, perche'' la madre non lo e''. Le gemelle: dbops.fn_pgtap_imposta_veste e dbops.fn_pgtap_cancella_veste.';
```

</div>

---
{% include-markdown "signature-core.md" %}
