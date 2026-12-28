{% include-markdown "it/dbzero/pratiche/manual/fn_pratica_flussi_aperti.md" %}
# ⚙️ Funzione `fn_pratica_flussi_aperti`

```sql
CREATE FUNCTION fn_pratica_flussi_aperti(p_pratica_id bigint, p_escludi_flusso_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_pratica_flussi_aperti(p_pratica_id bigint, p_escludi_flusso_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(flusso_id bigint, template_flusso_id integer, codice character varying, stato_codice_interno character varying)
 LANGUAGE sql
 STABLE
AS $function$
-- Scopo: i flussi ISTANZIATI della pratica ancora aperti = lavoro pendente.
--   Non solleva. Quando uno stato e' aperto lo dice
--   pratiche.vw_stati_flusso_aperti.
--   p_escludi_flusso_id: ignora un'istanza (es. il flusso che sta
--   completando, ancora aperto nel guard BEFORE).
    SELECT f.id, f.template_flusso_id, tf.codice, sa.codice_interno
      FROM pratiche.flussi f
      JOIN pratiche.vw_stati_flusso_aperti sa ON sa.stato_id = f.stato_id
      LEFT JOIN pratiche.template_flussi tf ON tf.id = f.template_flusso_id
     WHERE f.pratica_id = p_pratica_id
       AND (p_escludi_flusso_id IS NULL OR f.id <> p_escludi_flusso_id);
$function$

COMMENT ON FUNCTION pratiche.fn_pratica_flussi_aperti(p_pratica_id bigint, p_escludi_flusso_id bigint)
IS 'I flussi istanziati di una pratica ancora aperti, cioe'' il lavoro pendente: quelli in uno stato di pratiche.vw_stati_flusso_aperti. Non solleva. p_escludi_flusso_id ignora un''istanza: il flusso che si sta completando. La leggono pratiche.fn_check_pratica_chiudibile e il guard di chiusura pratiche.trgfn_pratiche_guard_chiusura_flussi. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
