# ⚙️ Funzione `fn_famiglie_senza_registro`

```sql
CREATE FUNCTION fn_famiglie_senza_registro(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_famiglie_senza_registro(p_emittente_soggetto_ruolo_id bigint DEFAULT NULL::bigint, p_utility_id integer DEFAULT NULL::integer)
 RETURNS TABLE(emittente_soggetto_ruolo_id bigint, famiglia_documento character varying, descrizione character varying)
 LANGUAGE sql
 STABLE
AS $function$
    -- p_emittente_soggetto_ruolo_id NULL = tutti gli emittenti attivi.
    -- Solo famiglie attive. La FATTURA non entra: il suo registro dipende da
    -- tipo documento e natura (vendite.fn_coppie_fattura_scoperte).
    -- «Coperta» = fn_lookup_registro_documento risponde: con p_utility_id
    -- vale il registro di quella utility oppure quello comune; senza, solo
    -- quello comune.
    SELECT ef.soggetto_ruolo_id, fd.codice_interno, fd.descrizione
      FROM anagrafiche.emittenti_fiscali ef
     CROSS JOIN vendite.famiglie_documento fd
     WHERE (p_emittente_soggetto_ruolo_id IS NULL
            OR ef.soggetto_ruolo_id = p_emittente_soggetto_ruolo_id)
       AND ef.attivo IS TRUE
       AND fd.attivo IS TRUE
       AND fd.codice_interno <> 'FATTURA'
       AND NOT EXISTS (
             SELECT 1
               FROM vendite.fn_lookup_registro_documento(
                        p_famiglia_documento          => fd.codice_interno,
                        p_emittente_soggetto_ruolo_id => ef.soggetto_ruolo_id,
                        p_utility_id                  => p_utility_id) k
              WHERE k.registro_id IS NOT NULL)
     ORDER BY ef.soggetto_ruolo_id, fd.codice_interno;
$function$

COMMENT ON FUNCTION vendite.fn_famiglie_senza_registro(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer)
IS 'LETTORE: per ogni emittente attivo (o per quello indicato), le famiglie di documento attive, fattura esclusa, che non hanno un registro di numerazione acceso: quelle su cui vendite.fn_get_registro_documento solleverebbe E_CONFIG_MANCANTE alla nascita del documento. La copertura la decide vendite.fn_lookup_registro_documento, chiamato e non riscritto. Con p_utility_id vale il registro di quella utility oppure quello comune; senza, solo quello comune. La fattura ha il suo lettore, vendite.fn_coppie_fattura_scoperte. La chiama anagrafiche.fn_business_pronto. STABLE, LANGUAGE sql.';
```

</div>

---
{% include-markdown "signature-core.md" %}
