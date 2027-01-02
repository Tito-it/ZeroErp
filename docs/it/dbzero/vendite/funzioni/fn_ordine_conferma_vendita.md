{% include-markdown "it/dbzero/vendite/manual/fn_ordine_conferma_vendita.md" %}
# ⚙️ Funzione `fn_ordine_conferma_vendita`

```sql
CREATE FUNCTION fn_ordine_conferma_vendita(p_ordine_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_ordine_conferma_vendita(p_ordine_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'vendite.fn_ordine_conferma_vendita';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE := script.fn_utente_di_sessione(c_chi);
BEGIN
    -- Scopo: un operatore conferma la vendita di un ordine a un cliente
    --   sospeso. Da li' le sue bolle si emettono.
    PERFORM script.fn_guard_azione(v_utente, 'emetti_ordine');

    PERFORM 1 FROM vendite.ordini o WHERE o.id = p_ordine_id FOR UPDATE;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', c_chi,
        vendite.fn_check_ordine_vendita_confermabile(p_ordine_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('ordine_id', p_ordine_id));

    UPDATE vendite.ordini o
       SET vendita_confermata_at              = clock_timestamp(),
           vendita_confermata_da_auth_user_id = v_utente
     WHERE o.id = p_ordine_id;

    RETURN p_ordine_id;
END;
$function$

COMMENT ON FUNCTION vendite.fn_ordine_conferma_vendita(p_ordine_id bigint)
IS 'Verbo dell''operatore: conferma la vendita di un ordine, e scrive sull''ordine quando e chi (vendita_confermata_at, vendita_confermata_da_auth_user_id). Serve quando il cliente e'' sospeso: finche'' la vendita non e'' confermata le bolle dell''ordine non si emettono (script.fn_check_ddt_emittibile, E_DDT_VENDITA_DA_CONFERMARE). Vale in ogni stato dell''ordine tranne l''annullato, e non ne cambia lo stato. Rende l''id. Permesso: l''azione emetti_ordine (script.fn_guard_azione, E_PERMESSO_NEGATO). Errori: E_ORD_NOT_FOUND (non c''e'', o e'' di un''azienda fuori dal perimetro dell''operatore); E_ORDINE_VENDITA_GIA_CONFERMATA; E_ORDINE_VENDITA_ORDINE_ANNULLATO. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
