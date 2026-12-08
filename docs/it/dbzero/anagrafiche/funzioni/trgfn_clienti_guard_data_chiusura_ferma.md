{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_clienti_guard_data_chiusura_ferma.md" %}
# ⚙️ Funzione `trgfn_clienti_guard_data_chiusura_ferma`

```sql
CREATE FUNCTION trgfn_clienti_guard_data_chiusura_ferma()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_clienti_guard_data_chiusura_ferma()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: da uno stato chiuso la data di chiusura del cliente non cambia.
--   Dice fino a quando il cliente ha occupato la fornitura: la misura del
--   periodo, del vincolo sul PDP e della chiave del cliente manuale. Da
--   chiuso si va solo a chiuso e fatturato, chiuso anch'esso: nessuno
--   stato riapre la data, quindi fase a03, prima della chiave inesistente
--   (a09) e dei guard di valore (a10).
-- Montaggio: BEFORE UPDATE, WHEN la data di chiusura cambia.
DECLARE
    v_da      config.stati_cliente.codice_interno%TYPE;
    v_cliente anagrafiche.billing_account.codice%TYPE;
BEGIN
    SELECT sc.codice_interno
      INTO v_da
      FROM config.stati_cliente sc
     WHERE sc.id = OLD.stato_cliente_id;

    IF v_da = ANY (anagrafiche.fn_stati_cliente_chiusi()) THEN
        -- Come l'operatore riconosce il cliente: il codice del suo BA.
        SELECT ba.codice
          INTO v_cliente
          FROM anagrafiche.billing_account ba
         WHERE ba.id = OLD.billing_account_id;

        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'trgfn_clienti_guard_data_chiusura_ferma',
            'E_CLIENTE_DATA_CHIUSURA_IMMUTABILE',
            jsonb_build_object(
                'campo',      'data_chiusura',
                'cliente_id', OLD.id),
            NULL::uuid,
            COALESCE(v_cliente, '#' || OLD.id::text), OLD.data_chiusura::text);
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_clienti_guard_data_chiusura_ferma()
IS 'Guard BEFORE UPDATE di anagrafiche.clienti, fase a03: da uno stato chiuso (anagrafiche.fn_stati_cliente_chiusi) la data di chiusura non cambia -> E_CLIENTE_DATA_CHIUSURA_IMMUTABILE. Da chiuso si va solo a chiuso e fatturato, quindi nessuno stato riapre la data: parla prima della chiave inesistente e dei guard di valore, anche quando la stessa scrittura cambia lo stato. Lo stato e'' quello di partenza (OLD). Il cliente nella frase e'' il codice del suo billing account. Montato WHEN la data cambia.';
```

</div>

---
{% include-markdown "signature-core.md" %}
