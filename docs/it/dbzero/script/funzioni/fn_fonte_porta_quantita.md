{% include-markdown "it/dbzero/script/manual/fn_fonte_porta_quantita.md" %}
# ⚙️ Funzione `fn_fonte_porta_quantita`

```sql
CREATE FUNCTION fn_fonte_porta_quantita(p_fonte character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_fonte_porta_quantita(p_fonte character varying)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- FISSA: la quantita' e' quella della riga (qta_operativa -> quantita).
    -- Ogni altra fonte (MANUALE, LETTURE, TIMESHEET) la porta a valle.
    -- Rev 2026-10-21: DERIVATA_COMPONENTI ritirata (brief-db-offerta-
    -- emissione-ed-erogazione §I.1): i componenti seguono la quantita' del
    -- padre, mai il contrario.
    SELECT p_fonte = 'FISSA';
$function$

COMMENT ON FUNCTION script.fn_fonte_porta_quantita(p_fonte character varying)
IS 'Building block: true se la fonte (fonte_quantita_attesa) porta la quantita'' sulla riga, cioe'' FISSA; false se la quantita'' arriva a valle, come MANUALE, LETTURE, TIMESHEET e ogni fonte nuova finche'' non si aggiunge qui; NULL su fonte NULL. La leggono script.trgfn_righe_guard_quantita_per_fonte, che rifiuta qta_operativa con una fonte a valle, e script.trgfn_qta_from_operativa, che con una fonte a valle porta quantita a NULL. ⚠️ I CHECK chk_contrighe_quantita_per_fonte e chk_offerte_eccezioni_quantita_per_fonte tengono lo stesso elenco: li confronta il pgTAP vendite/test-righe-quantita-per-fonte-v1. IMMUTABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
