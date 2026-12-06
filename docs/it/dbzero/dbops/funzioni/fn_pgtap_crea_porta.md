# ⚙️ Funzione `fn_pgtap_crea_porta`

```sql
CREATE FUNCTION fn_pgtap_crea_porta(p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_crea_porta(p_emittente_soggetto_ruolo_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_prima jsonb;  -- il contesto da rimettere
    v_id    anagrafiche.emittenti_fiscali_porte.id%TYPE;
BEGIN
    v_prima := dbops.fn_pgtap_entra_come_super_admin('porta pgTAP');
    BEGIN
        v_id := anagrafiche.fn_crea_porta_emittente(
            p_emittente_soggetto_ruolo_id,
            'https://pgtap-' || substring(md5(clock_timestamp()::text || random()::text) from 1 for 12)
                || '.test');
    EXCEPTION WHEN OTHERS THEN
        PERFORM dbops.fn_pgtap_rimetti_contesto(v_prima);
        RAISE;
    END;
    PERFORM dbops.fn_pgtap_rimetti_contesto(v_prima);

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_crea_porta(p_emittente_soggetto_ruolo_id bigint)
IS 'Fixture dei test (pgTAP e test Django sul database vero): apre una porta accesa per l''azienda, su un indirizzo casuale sotto .test, col verbo del super admin (anagrafiche.fn_crea_porta_emittente, da un SUPER_ADMIN di fixture: dbops.fn_pgtap_entra_come_super_admin), e ne rende l''id. La porta e'' principale se l''azienda non ne ha una: e'' la regola del verbo. Rimette il contesto di sessione di prima, anche quando il verbo fallisce. Serve ai test che invitano una veste CLIENTE (anagrafiche.fn_invita_veste vuole la porta principale dell''azienda).';
```

</div>

---
{% include-markdown "signature-core.md" %}
