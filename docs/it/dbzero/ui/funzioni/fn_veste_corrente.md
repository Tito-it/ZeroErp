{% include-markdown "it/dbzero/ui/manual/fn_veste_corrente.md" %}
# ⚙️ Funzione `fn_veste_corrente`

```sql
CREATE FUNCTION fn_veste_corrente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION ui.fn_veste_corrente()
 RETURNS config.ruolo_applicativo
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: la veste corrente della sessione, per la configurazione delle
-- schermate (liste, dashboard, ricerca libera).
--
-- NULL = tutte le vesti dell'utente: GUC assente o vuota.
-- Un valore fuori da config.ruolo_applicativo e' un chiamante rotto:
-- E_SCRIPT_CHIAMATA_NON_VALIDA, dalla sede della lettura.
--
-- ⚠️ Semantica di PRESENTAZIONE, non di permesso: senza veste le funzioni
--   di `script` che decidono un accesso non aprono a tutte le vesti.
BEGIN
  RETURN script.fn_ruolo_applicativo_di_sessione('ui.fn_veste_corrente');
END;
$function$

COMMENT ON FUNCTION ui.fn_veste_corrente()
IS 'La veste corrente della sessione per la configurazione delle schermate, da script.fn_ruolo_applicativo_di_sessione. NULL vuol dire tutte le vesti dell''utente: GUC assente o vuota. Un valore fuori da config.ruolo_applicativo è un chiamante rotto e dà E_SCRIPT_CHIAMATA_NON_VALIDA. La leggono ui.fn_resolve_lista_config, ui.fn_resolve_dashboard_config, ui.fn_ordinamento_lista, ui.fn_misura_lista e ui.fn_lista_colonne_ricerca_full. ⚠️ Semantica di presentazione, non di permesso: senza veste le funzioni di script che decidono un accesso non aprono a tutte le vesti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
