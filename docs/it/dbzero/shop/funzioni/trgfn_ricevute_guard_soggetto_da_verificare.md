{% include-markdown "it/dbzero/shop/manual/trgfn_ricevute_guard_soggetto_da_verificare.md" %}
# ⚙️ Funzione `trgfn_ricevute_guard_soggetto_da_verificare`

```sql
CREATE FUNCTION trgfn_ricevute_guard_soggetto_da_verificare()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.trgfn_ricevute_guard_soggetto_da_verificare()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_soggetto anagrafiche.soggetti.id%TYPE;
    v_cliente  anagrafiche.soggetti.ragione_sociale_completa%TYPE;
BEGIN
    v_soggetto := anagrafiche.fn_soggetto_da_verificare_del_billing_account(NEW.billing_account_id);

    IF v_soggetto IS NOT NULL THEN
        SELECT s.ragione_sociale_completa
          INTO v_cliente
          FROM anagrafiche.soggetti s
         WHERE s.id = v_soggetto;

        PERFORM script.fn_log_and_raise_error(
            'shop',
            'shop.trgfn_ricevute_guard_soggetto_da_verificare',
            'E_RICEVUTA_SOGGETTO_DA_VERIFICARE',
            jsonb_build_object('campo',              'billing_account_id',
                               'billing_account_id', NEW.billing_account_id,
                               'soggetto_id',        v_soggetto),
            NULL::uuid,
            COALESCE(v_cliente::text, v_soggetto::text));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION shop.trgfn_ricevute_guard_soggetto_da_verificare()
IS 'Guard di shop.ricevute, alla nascita: la ricevuta e'' un documento fiscale emesso quando nasce, e il soggetto del suo conto che porta il segno da_verificare non la riceve finche'' un operatore non lo verifica (anagrafiche.fn_verifica_soggetto). E_RICEVUTA_SOGGETTO_DA_VERIFICARE, campo billing_account_id, col nome del cliente. La strada dal conto al soggetto e'' anagrafiche.fn_soggetto_da_verificare_del_billing_account, la stessa del freno della fattura (script.fn_check_fattura_emettibile).';
```

</div>

---
{% include-markdown "signature-core.md" %}
