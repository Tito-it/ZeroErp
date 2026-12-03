{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_istanze_utilities_require_utility_dichiarata.md" %}
# ⚙️ Funzione `trgfn_istanze_utilities_require_utility_dichiarata`

```sql
CREATE FUNCTION trgfn_istanze_utilities_require_utility_dichiarata()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_istanze_utilities_require_utility_dichiarata()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  -- Constraint trigger al COMMIT: l'istanza appena inserita
  -- deve avere il suo billing account. Prima e dopo l'INSERT
  -- dell'istanza, nella stessa transazione, l'ordine e' libero.
  PERFORM anagrafiche.fn_guard_istanza_ha_ba(NEW.id);
  RETURN NULL;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_istanze_utilities_require_utility_dichiarata()
IS 'Constraint trigger function (DEFERRABLE INITIALLY DEFERRED, AFTER INSERT su anagrafiche.istanze_utilities): al COMMIT l''istanza appena nata ha almeno un billing account, perche'' istanza e billing account nascono insieme. Delega ad anagrafiche.fn_guard_istanza_ha_ba (E_ISTANZA_SENZA_BA), lo stesso guard del constraint trigger sulla cancellazione del billing account. La utility dell''istanza la dichiara il billing account di quella utility: dati precontrattuali e clienti non bastano.';
```

</div>

---
{% include-markdown "signature-core.md" %}
