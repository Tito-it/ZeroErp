{% include-markdown "it/dbzero/pagamenti/manual/fn_get_cliente_fattura_da_abbinare.md" %}
# ⚙️ Funzione `fn_get_cliente_fattura_da_abbinare`

```sql
CREATE FUNCTION fn_get_cliente_fattura_da_abbinare(p_utente integer, p_fattura_id bigint, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_cliente_fattura_da_abbinare(p_utente integer, p_fattura_id bigint, p_chi text)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il cliente che una riga contabile prende dalla fattura a cui si
--   abbina, se la fattura c'e' ed e' nel perimetro di chi agisce.
-- ⭐ «Non esiste» e «non e' tua» rispondono uguale.
DECLARE
    v_cliente vendite.fatture.billing_account_id%TYPE;
BEGIN
    SELECT f.billing_account_id
      INTO v_cliente
      FROM vendite.fatture f
     WHERE f.id = p_fattura_id;

    IF NOT FOUND
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              p_utente,
              script.fn_resolve_emittente_fiscale_id('fattura', p_fattura_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi,
            'E_FATTURA_NON_TROVATA',
            jsonb_build_object('detail', 'fattura inesistente o fuori perimetro',
                               'campo', 'fattura_id',
                               'fattura_id', p_fattura_id),
            NULL::uuid,
            COALESCE(p_fattura_id::text, '(nessuna)'));
    END IF;

    RETURN v_cliente;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_get_cliente_fattura_da_abbinare(p_utente integer, p_fattura_id bigint, p_chi text)
IS 'Il cliente (billing account) della fattura a cui si sta per abbinare una riga contabile, se la fattura esiste ed e'' nel perimetro di p_utente; altrimenti E_FATTURA_NON_TROVATA, uguale nei due casi. p_chi e'' il verbo che chiama, per il log. La usano i gesti che danno una fattura a una riga: pagamenti.fn_crea_riga_contabile, pagamenti.fn_abbina_riga_contabile, pagamenti.fn_ripensa_righe. Il cliente di una riga non si riceve mai da chi chiama: e'' quello della fattura, e lo pretende pagamenti.trgfn_vendite_contabili_righe_guard_cliente. INVOKER, riservata al proprietario: gira coi diritti del verbo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
