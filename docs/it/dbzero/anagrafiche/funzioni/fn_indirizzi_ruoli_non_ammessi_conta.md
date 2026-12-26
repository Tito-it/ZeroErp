# ⚙️ Funzione `fn_indirizzi_ruoli_non_ammessi_conta`

```sql
CREATE FUNCTION fn_indirizzi_ruoli_non_ammessi_conta(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint)
 RETURNS TABLE(visibile boolean, quanti integer, tipo text, ruolo character varying)
 LANGUAGE sql
 STABLE SECURITY DEFINER ROWS 2
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    -- Scopo: gli indirizzi dei ruoli del soggetto di un tipo che la natura
    --   non ammette, in ogni azienda, divisi fra i ruoli che chi agisce vede
    --   e gli altri: quanti, e tipo e ruolo del primo.
    SELECT x.visibile,
           count(*)::integer,
           (array_agg(x.tipo ORDER BY x.tipo_id, x.id))[1],
           (array_agg(x.ruolo ORDER BY x.tipo_id, x.id))[1]
      FROM (SELECT i.id, ti.id AS tipo_id, ti.descrizione AS tipo, tr.descrizione AS ruolo,
                   script.fn_ruolo_visibile_a_chi_agisce(sr.id) AS visibile
              FROM anagrafiche.indirizzi i
              JOIN anagrafiche.soggetti_ruoli sr ON sr.id = i.soggetto_ruolo_id
              JOIN config.tipi_ruoli tr          ON tr.id = sr.tipo_ruolo_id
              JOIN config.tipi_indirizzi ti      ON ti.id = i.tipo_indirizzo_id
             WHERE sr.soggetto_id = p_soggetto_id
               AND NOT anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(
                           p_tipo_soggetto_dettaglio_id, i.tipo_indirizzo_id,
                           script.fn_data_operativa())) x
     GROUP BY x.visibile
     ORDER BY x.visibile DESC
$function$

COMMENT ON FUNCTION anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint)
IS 'Gli indirizzi dei ruoli del soggetto, in ogni azienda, di un tipo che la natura di dettaglio data non ammette (anagrafiche.fn_tipo_indirizzo_ammesso_per_natura). Al più due righe: prima quelli dei ruoli che chi agisce vede (visibile = true, script.fn_ruolo_visibile_a_chi_agisce), poi gli altri; ognuna con quanti sono, e tipo e ruolo del primo per tipo e per riga. Nessun indirizzo vietato: nessuna riga. SECURITY DEFINER: anagrafiche.indirizzi ha la row security, e chi cambia la natura non vedrebbe gli indirizzi del ruolo cliente di un''altra azienda. ⚠️ Tipo e ruolo della riga non visibile non si mostrano a chi agisce: chi la legge passa il motivo da script.fn_motivo_fuori_perimetro, come fa anagrafiche.fn_check_cambio_natura_soggetto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
