# ⚙️ Funzione `fn_indirizzi_ruoli_non_ammessi_conta`

```sql
CREATE FUNCTION fn_indirizzi_ruoli_non_ammessi_conta(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint)
 RETURNS TABLE(quanti integer, tipo text, ruolo character varying)
 LANGUAGE sql
 STABLE SECURITY DEFINER ROWS 1
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    -- Scopo: gli indirizzi dei ruoli del soggetto di un tipo che la natura
    --   non ammette, in ogni azienda: quanti, e tipo e ruolo del primo.
    SELECT count(*)::integer,
           (array_agg(ti.descrizione ORDER BY ti.id, i.id))[1],
           (array_agg(tr.descrizione ORDER BY ti.id, i.id))[1]
      FROM anagrafiche.indirizzi i
      JOIN anagrafiche.soggetti_ruoli sr ON sr.id = i.soggetto_ruolo_id
      JOIN config.tipi_ruoli tr          ON tr.id = sr.tipo_ruolo_id
      JOIN config.tipi_indirizzi ti      ON ti.id = i.tipo_indirizzo_id
     WHERE sr.soggetto_id = p_soggetto_id
       AND NOT anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(
                   p_tipo_soggetto_dettaglio_id, i.tipo_indirizzo_id,
                   script.fn_data_operativa())
$function$

COMMENT ON FUNCTION anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint)
IS 'Gli indirizzi dei ruoli del soggetto, in ogni azienda, di un tipo che la natura di dettaglio data non ammette (anagrafiche.fn_tipo_indirizzo_ammesso_per_natura): una riga con quanti sono, e tipo e ruolo del primo per tipo e per riga; quanti = 0 se non ce ne sono. SECURITY DEFINER: anagrafiche.indirizzi ha la row security, e chi cambia la natura non vedrebbe gli indirizzi del ruolo cliente di un''altra azienda. La legge anagrafiche.fn_check_cambio_natura_soggetto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
