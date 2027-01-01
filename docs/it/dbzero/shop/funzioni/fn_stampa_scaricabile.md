# ⚙️ Funzione `fn_stampa_scaricabile`

```sql
CREATE FUNCTION fn_stampa_scaricabile(p_sorgente character varying, p_sorgente_id bigint, p_tipo_output character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_stampa_scaricabile(p_sorgente character varying, p_sorgente_id bigint, p_tipo_output character varying)
 RETURNS TABLE(storage_key text, file_name text, mime_type character varying, sha256 character varying, documento_generato_id bigint)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: il file principale dell'ultima stampa di un documento, del tipo
    --   chiesto, che puo' uscire dall'azienda. Una riga, o nessuna. Non
    --   guarda chi chiede.
    SELECT f.storage_key, f.file_name, f.mime_type, f.sha256, d.id
      FROM config.sorgenti s
      JOIN documenti.documenti_generati d
        ON d.sorgente_tipo_id = s.id
       AND d.sorgente_id = p_sorgente_id
      -- Il tipo lo nomina chi chiama: una stampa di un altro tipo della
      -- stessa sorgente non esce al suo posto.
      JOIN documenti.tipi_documento_output t
        ON t.id = d.tipo_documento_output_id
       AND t.codice_interno = p_tipo_output
      JOIN documenti.documenti_generati_file f
        ON f.documento_generato_id = d.id
       AND f.is_principale
     WHERE s.codice_interno = p_sorgente
       -- Superata, o di una fattura che lo SDI non ha ancora ricevuto: la
       -- regola e' quella della mail, e sta nel suo building block.
       AND script.fn_motivo_stampa_non_spedibile(d.id) IS NULL
     ORDER BY d.progressivo_sorgente DESC, d.id DESC
     LIMIT 1
$function$

COMMENT ON FUNCTION shop.fn_stampa_scaricabile(p_sorgente character varying, p_sorgente_id bigint, p_tipo_output character varying)
IS 'Il file che un cliente puo'' ricevere per un suo documento: il PDF principale dell''ultima stampa (documenti.documenti_generati, per progressivo) del documento p_sorgente_id della sorgente p_sorgente (codice_interno di config.sorgenti), fra le sole stampe del tipo p_tipo_output (codice_interno di documenti.tipi_documento_output) che possono uscire dall''azienda. Il tipo lo nomina chi chiama: la stessa sorgente puo'' avere stampe di piu'' tipi, e una di un altro tipo non esce al posto di quella chiesta, nemmeno se e'' piu'' recente. Una stampa esce con la regola della mail, script.fn_motivo_stampa_non_spedibile: non e'' superata, e se e'' di una fattura la fattura e'' gia'' inviata allo SDI. Rende storage_key, file_name, mime_type, sha256 e documento_generato_id (la stampa a cui il file appartiene); nessuna riga se il documento non ha ancora una stampa cosi'', o se sorgente o tipo non sono a catalogo. Non produce la stampa e non guarda chi chiede: il perimetro lo decide chi la chiama. La leggono lo scarico (shop.fn_ordine_pdf, shop.fn_fattura_pdf), le letture che dicono se il PDF c''e'' (shop.fn_ordine_componi, shop.fn_fattura_componi), la richiesta di mail di una fattura (shop.fn_check_fattura_mail_richiedibile) e il processo che la manda (shop.fn_invio_lavoro). INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio, e li'' legge le stampe da proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
