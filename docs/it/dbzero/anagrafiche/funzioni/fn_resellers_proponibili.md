{% include-markdown "it/dbzero/anagrafiche/manual/fn_resellers_proponibili.md" %}
# ⚙️ Funzione `fn_resellers_proponibili`

```sql
CREATE FUNCTION fn_resellers_proponibili(p_billing_account_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_resellers_proponibili(p_billing_account_id bigint)
 RETURNS TABLE(reseller_id bigint, codice character varying, descrizione character varying)
 LANGUAGE sql
 STABLE
AS $function$
    -- ⚠️ L'EXISTS sul billing account: per un id che non c'e'
    --   script.fn_get_ba_emittente_sr_id_installazione risponde con
    --   l'azienda predefinita, e il picker ne proporrebbe i reseller.
    SELECT r.id, r.codice, r.descrizione
      FROM anagrafiche.resellers r
     WHERE EXISTS (SELECT 1
                     FROM anagrafiche.billing_account ba
                    WHERE ba.id = p_billing_account_id)
       AND r.emittente_soggetto_ruolo_id
               = script.fn_get_ba_emittente_sr_id_installazione(p_billing_account_id)
       AND r.attivo
       AND NOT script.fn_e_obsoleto(r.obsoleto_dal)
     ORDER BY r.codice, r.id;
$function$

COMMENT ON FUNCTION anagrafiche.fn_resellers_proponibili(p_billing_account_id bigint)
IS 'Il picker del reseller di un billing account: i reseller della sua azienda (il collegamento del billing account, script.fn_get_ba_emittente_sr_id_installazione), accesi e non ritirati (script.fn_e_obsoleto alla data operativa), per codice. Una riga per reseller: reseller_id (il valore di anagrafiche.billing_account.reseller_id e di anagrafiche.fn_assegna_reseller_billing_account), codice e descrizione. Billing account NULL, inesistente o fuori dal perimetro di chi chiama: nessuna riga (per un id che non c''e'' il risolutore dell''azienda risponderebbe con la predefinita). Il reseller gia'' dato a un billing account ma poi ritirato non torna: lo mostra la riga del billing account. INVOKER: legge sotto la row level security del reseller, che lo fa vedere all''operatore della sua azienda. Non solleva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
