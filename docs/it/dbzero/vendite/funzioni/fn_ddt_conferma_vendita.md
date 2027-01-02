{% include-markdown "it/dbzero/vendite/manual/fn_ddt_conferma_vendita.md" %}
# ⚙️ Funzione `fn_ddt_conferma_vendita`

```sql
CREATE FUNCTION fn_ddt_conferma_vendita(p_ddt_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_ddt_conferma_vendita(p_ddt_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'vendite.fn_ddt_conferma_vendita';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE := script.fn_utente_di_sessione(c_chi);
BEGIN
    -- Scopo: un operatore conferma la vendita di una bolla senza ordine a un
    --   cliente sospeso. La bolla nata da un ordine si conferma sull'ordine.
    PERFORM script.fn_guard_azione(v_utente, 'emetti_ordine');

    PERFORM 1 FROM vendite.ddt d WHERE d.id = p_ddt_id FOR UPDATE;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', c_chi,
        vendite.fn_check_ddt_vendita_confermabile(p_ddt_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('ddt_id', p_ddt_id));

    UPDATE vendite.ddt d
       SET vendita_confermata_at              = clock_timestamp(),
           vendita_confermata_da_auth_user_id = v_utente
     WHERE d.id = p_ddt_id;

    RETURN p_ddt_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_ddt_conferma_vendita(p_ddt_id bigint)
IS 'Verbo dell''operatore, gemello di vendite.fn_ordine_conferma_vendita per la bolla senza ordine: conferma la vendita, e scrive sulla bolla quando e chi. Vale sulla sola bozza. Serve quando il cliente e'' sospeso: finche'' la vendita non e'' confermata la bolla non si emette (E_DDT_VENDITA_DA_CONFERMARE). Rende l''id. Permesso: l''azione emetti_ordine (E_PERMESSO_NEGATO). Errori: E_DDT_NOT_FOUND (non c''e'', o e'' di un''azienda fuori dal perimetro dell''operatore); E_DDT_VENDITA_SI_CONFERMA_SULL_ORDINE (le righe della bolla evadono righe d''ordine: il segno che vale e'' quello dell''ordine); E_ORDINE_VENDITA_GIA_CONFERMATA; E_DDT_VENDITA_NON_IN_BOZZA. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
