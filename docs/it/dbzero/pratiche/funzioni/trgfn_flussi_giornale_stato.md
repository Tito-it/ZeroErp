{% include-markdown "it/dbzero/pratiche/manual/trgfn_flussi_giornale_stato.md" %}
# ⚙️ Funzione `trgfn_flussi_giornale_stato`

```sql
CREATE FUNCTION trgfn_flussi_giornale_stato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.trgfn_flussi_giornale_stato()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  -- tx_id: non si passa. Lo assegna dbops.trgfn_tx_id_managed sul giornale (via unica).
  INSERT INTO pratiche.giornale
    (pratica_id, flusso_id, azione, origine, dettaglio)
  VALUES (
    NEW.pratica_id,
    NEW.id,
    'FLUSSO_STATO_CAMBIATO',
    'SISTEMA',
    jsonb_build_object(
      'stato_precedente_id', OLD.stato_id,
      'stato_nuovo_id', NEW.stato_id,
      'esito', NEW.esito
    )
  );
  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pratiche.trgfn_flussi_giornale_stato()
IS 'AFTER UPDATE su flussi: logga FLUSSO_STATO_CAMBIATO quando stato_id cambia.';
```

</div>

---
{% include-markdown "signature-core.md" %}
