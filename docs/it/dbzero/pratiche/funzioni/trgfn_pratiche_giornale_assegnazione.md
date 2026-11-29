{% include-markdown "it/dbzero/pratiche/manual/trgfn_pratiche_giornale_assegnazione.md" %}
# ⚙️ Funzione `trgfn_pratiche_giornale_assegnazione`

```sql
CREATE FUNCTION trgfn_pratiche_giornale_assegnazione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.trgfn_pratiche_giornale_assegnazione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  -- tx_id: non si passa. Lo assegna dbops.trgfn_tx_id_managed sul giornale (via unica).
  INSERT INTO pratiche.giornale
    (pratica_id, flusso_id, azione, origine, dettaglio)
  VALUES (
    NEW.id,
    NULL,
    'ASSEGNAZIONE_CAMBIATA',
    'SISTEMA',
    jsonb_build_object(
      'risorsa_umana_precedente_id', OLD.risorsa_umana_id,
      'risorsa_umana_nuova_id', NEW.risorsa_umana_id,
      'unita_organizzativa_precedente_id', OLD.unita_organizzativa_id,
      'unita_organizzativa_nuova_id', NEW.unita_organizzativa_id
    )
  );
  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pratiche.trgfn_pratiche_giornale_assegnazione()
IS 'AFTER UPDATE su pratiche: logga ASSEGNAZIONE_CAMBIATA quando risorsa/UO cambia.';
```

</div>

---
{% include-markdown "signature-core.md" %}
