# ⚙️ Funzione `fn_business_ha_listino_con_prezzo`

```sql
CREATE FUNCTION fn_business_ha_listino_con_prezzo(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_business_ha_listino_con_prezzo(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
    -- Listino acceso dell'azienda e dell'utility, con la versione in vigore
    -- oggi (al piu' una per listino) e almeno un articolo dentro.
    -- La variazione non conta: qui si chiede se un prezzo c'e', non quanto.
    SELECT EXISTS (
        SELECT 1
          FROM vendite.listini l
         CROSS JOIN LATERAL (
                SELECT vendite.fn_listino_versione_in_vigore(
                           l.id, script.fn_data_operativa()) AS versione_id) v
         WHERE l.emittente_soggetto_ruolo_id = p_emittente_soggetto_ruolo_id
           AND l.utility_id                  = p_utility_id
           AND l.attivo IS TRUE
           AND v.versione_id IS NOT NULL
           AND EXISTS (
                 SELECT 1
                   FROM vendite.fn_espandi_listino_versione(
                            v.versione_id, NULL, NULL))
    );
$function$

COMMENT ON FUNCTION vendite.fn_business_ha_listino_con_prezzo(p_emittente_soggetto_ruolo_id bigint, p_utility_id integer)
IS 'L''azienda ha un prezzo da cui partire per l''utility: true se un suo listino acceso di quell''utility ha una versione in vigore oggi (vendite.fn_listino_versione_in_vigore alla data operativa) con almeno un articolo (vendite.fn_espandi_listino_versione). Azienda o utility NULL: false. INVOKER: vede i listini che vede chi chiama. La chiama anagrafiche.fn_business_pronto, per l''avviso NESSUN_LISTINO_CON_PREZZO. STABLE, LANGUAGE sql, non STRICT.';
```

</div>

---
{% include-markdown "signature-core.md" %}
