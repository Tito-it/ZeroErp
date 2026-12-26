{% include-markdown "it/dbzero/anagrafiche/manual/fn_soggetto_ha_documento_fiscale.md" %}
# ⚙️ Funzione `fn_soggetto_ha_documento_fiscale`

```sql
CREATE FUNCTION fn_soggetto_ha_documento_fiscale(p_soggetto_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_soggetto_ha_documento_fiscale(p_soggetto_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    -- Le condizioni stanno in anagrafiche.fn_soggetto_documenti_fiscali_emittenti, sede unica.
    SELECT EXISTS (SELECT 1 FROM anagrafiche.fn_soggetto_documenti_fiscali_emittenti(p_soggetto_id))
$function$

COMMENT ON FUNCTION anagrafiche.fn_soggetto_ha_documento_fiscale(p_soggetto_id uuid)
IS 'Il soggetto ha gia'' un documento fiscale che porta la sua identita'': una fattura non in uno stato abortivo (config.stati_doc_fiscale.is_abortito) che l''ha copiata o numerata, dal lato del cliente (conto di testata, cliente_snapshot) o dell''azienda che la emette (emittente_soggetto_ruolo_id, emittente_snapshot), anche in bozza; oppure una ricevuta dello shop di un suo conto, che nasce emessa. L''istantanea si prende al passo DRAFT del lotto (vendite.fn_snapshot_intestazione_fattura), prima del numero. Chiude la finestra di correzione dell''identificativo (anagrafiche.fn_check_correzione_id_fiscale): da li'' codice fiscale, partita IVA e stato li corregge solo il SUPER_ADMIN. La sola famiglia fiscale e'' FATTURA (vendite.famiglie_documento.ammette_regole_fiscali): una famiglia fiscale nuova si aggiunge in anagrafiche.fn_soggetto_documenti_fiscali_emittenti, che questa funzione legge. Soggetto NULL o inesistente: false. SECURITY DEFINER: conta anche il documento di un''altra azienda, e rende solo un booleano.';
```

</div>

---
{% include-markdown "signature-core.md" %}
