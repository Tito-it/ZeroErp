# ⚙️ Funzione `fn_indirizzi_consegna_candidati`

```sql
CREATE FUNCTION fn_indirizzi_consegna_candidati(p_soggetto_ruolo_id bigint, p_soggetto_id uuid, p_istanza_utility_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_indirizzi_consegna_candidati(p_soggetto_ruolo_id bigint, p_soggetto_id uuid, p_istanza_utility_id bigint)
 RETURNS TABLE(origine text, indirizzo_id bigint, tipo_indirizzo_id integer, indirizzo text, snapshot jsonb)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: gli indirizzi d'anagrafica fra cui un cliente sceglie la
    --   consegna. Quelli del suo ruolo (del ruolo, o della sua fornitura);
    --   se il ruolo non ne ha, quelli del soggetto.
    WITH del_ruolo AS (
        SELECT 'RUOLO'::text AS origine, i.id AS indirizzo_id, i.tipo_indirizzo_id, s.snapshot
          FROM anagrafiche.indirizzi i
         CROSS JOIN LATERAL script.fn_snapshot_indirizzo(i.id) s
         WHERE i.soggetto_ruolo_id = p_soggetto_ruolo_id
           AND (i.istanza_utility_id IS NULL
                OR i.istanza_utility_id = p_istanza_utility_id)
    ), del_soggetto AS (
        SELECT 'SOGGETTO'::text AS origine, i.id AS indirizzo_id, i.tipo_indirizzo_id, s.snapshot
          FROM anagrafiche.indirizzi_soggetti i
         CROSS JOIN LATERAL script.fn_snapshot_indirizzo_soggetto(i.soggetto_id, i.tipo_indirizzo_id) s
         WHERE i.soggetto_id = p_soggetto_id
           AND NOT EXISTS (SELECT 1 FROM del_ruolo)
    )
    SELECT x.origine, x.indirizzo_id, x.tipo_indirizzo_id, x.snapshot ->> 'display', x.snapshot
      FROM (SELECT * FROM del_ruolo UNION ALL SELECT * FROM del_soggetto) x
$function$

COMMENT ON FUNCTION shop.fn_indirizzi_consegna_candidati(p_soggetto_ruolo_id bigint, p_soggetto_id uuid, p_istanza_utility_id bigint)
IS 'Gli indirizzi d''anagrafica fra cui un cliente sceglie la consegna di un ordine del negozio: quelli del suo ruolo cliente (anagrafiche.indirizzi: del ruolo, o della sua fornitura), con origine RUOLO; se il ruolo non ne ha nessuno, quelli del suo soggetto (anagrafiche.indirizzi_soggetti), con origine SOGGETTO: e'' il caso di chi si e'' iscritto da se''. La chiave e'' la coppia origine e indirizzo_id, perche'' sono id di due tabelle. Con lo snapshot canonico (script.fn_snapshot_indirizzo, script.fn_snapshot_indirizzo_soggetto) e il suo testo. Sede unica dell''elenco: la leggono shop.fn_indirizzi_consegna, shop.fn_carrello_consegna (E_SHOP_INDIRIZZO_NON_AMMESSO) e la conferma, che rilegge l''indirizzo scelto. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
