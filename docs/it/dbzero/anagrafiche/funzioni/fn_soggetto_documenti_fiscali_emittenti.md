{% include-markdown "it/dbzero/anagrafiche/manual/fn_soggetto_documenti_fiscali_emittenti.md" %}
# ⚙️ Funzione `fn_soggetto_documenti_fiscali_emittenti`

```sql
CREATE FUNCTION fn_soggetto_documenti_fiscali_emittenti(p_soggetto_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_soggetto_documenti_fiscali_emittenti(p_soggetto_id uuid)
 RETURNS TABLE(emittente_soggetto_ruolo_id bigint)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    -- Scopo: le aziende dei documenti fiscali che portano l'identita' del soggetto.
    -- Il soggetto come CLIENTE: la fattura del conto di testata, o la
    --   ricevuta dello shop, che nasce emessa. L'azienda e' quella del conto.
    SELECT efba.emittente_soggetto_ruolo_id
      FROM anagrafiche.soggetti_ruoli sr
      JOIN anagrafiche.billing_account ba ON ba.soggetto_ruolo_id = sr.id
      LEFT JOIN anagrafiche.emittenti_fiscali_billing_account efba
             ON efba.billing_account_id = ba.id
     WHERE sr.soggetto_id = p_soggetto_id
       AND (EXISTS (
                SELECT 1
                  FROM vendite.fatture f
                  JOIN config.stati_doc_fiscale st ON st.id = f.stato_doc_fiscale_id
                 WHERE f.billing_account_id = ba.id
                   AND NOT st.is_abortito
                   AND (f.numero IS NOT NULL OR f.cliente_snapshot IS NOT NULL))
         OR EXISTS (
                SELECT 1
                  FROM shop.ricevute r
                 WHERE r.billing_account_id = ba.id))
    UNION
    -- Il soggetto come AZIENDA che emette la fattura: l'azienda e' lui.
    SELECT sr.id
      FROM anagrafiche.soggetti_ruoli sr
     WHERE sr.soggetto_id = p_soggetto_id
       AND EXISTS (
               SELECT 1
                 FROM vendite.fatture f
                 JOIN config.stati_doc_fiscale st ON st.id = f.stato_doc_fiscale_id
                WHERE f.emittente_soggetto_ruolo_id = sr.id
                  AND NOT st.is_abortito
                  AND (f.numero IS NOT NULL OR f.emittente_snapshot IS NOT NULL))
$function$

COMMENT ON FUNCTION anagrafiche.fn_soggetto_documenti_fiscali_emittenti(p_soggetto_id uuid)
IS 'Le aziende (anagrafiche.emittenti_fiscali.soggetto_ruolo_id) dei documenti fiscali che portano già l''identità del soggetto, una riga per azienda: nessuna riga, nessun documento. Un documento fiscale è una fattura non in uno stato abortivo (config.stati_doc_fiscale.is_abortito) che l''ha copiata o numerata, anche in bozza, dal lato del cliente (conto di testata, cliente_snapshot) o dell''azienda che la emette (emittente_soggetto_ruolo_id, emittente_snapshot); oppure una ricevuta dello shop di un suo conto, che nasce emessa. L''azienda è quella del conto, NULL se il conto non ne ha una. È la sede unica del predicato: una famiglia fiscale nuova (vendite.famiglie_documento.ammette_regole_fiscali) si aggiunge qui. SECURITY INVOKER: le due funzioni DEFINER che la leggono, anagrafiche.fn_soggetto_ha_documento_fiscale e anagrafiche.fn_check_correzione_id_fiscale, vedono ogni azienda; chiamata dall''applicazione vedrebbe solo i documenti visibili a chi agisce.';
```

</div>

---
{% include-markdown "signature-core.md" %}
