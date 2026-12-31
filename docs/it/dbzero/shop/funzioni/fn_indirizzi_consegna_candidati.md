# ⚙️ Funzione `fn_indirizzi_consegna_candidati`

```sql
CREATE FUNCTION fn_indirizzi_consegna_candidati(p_soggetto_ruolo_id bigint, p_soggetto_id uuid, p_istanza_utility_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_indirizzi_consegna_candidati(p_soggetto_ruolo_id bigint, p_soggetto_id uuid, p_istanza_utility_id bigint)
 RETURNS TABLE(origine text, indirizzo_id bigint, tipo_indirizzo_id integer, indirizzo text, snapshot jsonb, risolta boolean)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: gli indirizzi d'anagrafica fra cui un cliente sceglie la
    --   consegna. Quelli del suo ruolo (del ruolo, o della sua fornitura);
    --   se il ruolo non ne ha, quelli del soggetto. In ogni caso c'e'
    --   l'indirizzo che un ordine scritto a mano prenderebbe come consegna.
    WITH risolta AS MATERIALIZED (
        -- Lo slot di consegna dell'ordine, col suo ripiego: la regola sta
        -- in script.fn_resolve_indirizzo_slot, qui non si ricopia.
        SELECT s.snapshot, s.origine_indirizzo_id
          FROM config.tipi_indirizzi t
         CROSS JOIN LATERAL script.fn_resolve_indirizzo_slot(
                        'ORDINE_VENDITA', t.id, p_soggetto_ruolo_id, p_istanza_utility_id) s
         WHERE t.codice_interno = 'CON'
    ), del_ruolo AS (
        SELECT 'RUOLO'::text AS origine, i.id AS indirizzo_id, i.tipo_indirizzo_id, s.snapshot,
               EXISTS (SELECT 1 FROM risolta r WHERE r.origine_indirizzo_id = i.id) AS risolta
          FROM anagrafiche.indirizzi i
         CROSS JOIN LATERAL script.fn_snapshot_indirizzo(i.id) s
         WHERE i.soggetto_ruolo_id = p_soggetto_ruolo_id
           AND (i.istanza_utility_id IS NULL
                OR i.istanza_utility_id = p_istanza_utility_id)
    ), del_soggetto AS (
        -- Lo slot risolto sul soggetto non porta l'id della riga: la si
        -- riconosce dalla fotografia, che le due letture compongono con la
        -- stessa funzione sulla stessa riga.
        SELECT 'SOGGETTO'::text AS origine, i.id AS indirizzo_id, i.tipo_indirizzo_id, s.snapshot,
               EXISTS (SELECT 1 FROM risolta r
                        WHERE r.origine_indirizzo_id IS NULL
                          AND r.snapshot = s.snapshot) AS risolta
          FROM anagrafiche.indirizzi_soggetti i
         CROSS JOIN LATERAL script.fn_snapshot_indirizzo_soggetto(i.soggetto_id, i.tipo_indirizzo_id) s
         WHERE i.soggetto_id = p_soggetto_id
    )
    SELECT x.origine, x.indirizzo_id, x.tipo_indirizzo_id, x.snapshot ->> 'display', x.snapshot, x.risolta
      FROM (SELECT r.* FROM del_ruolo r
            UNION ALL
            SELECT d.* FROM del_soggetto d
             WHERE d.risolta
                OR NOT EXISTS (SELECT 1 FROM del_ruolo)) x
$function$

COMMENT ON FUNCTION shop.fn_indirizzi_consegna_candidati(p_soggetto_ruolo_id bigint, p_soggetto_id uuid, p_istanza_utility_id bigint)
IS 'Gli indirizzi d''anagrafica fra cui un cliente sceglie la consegna nel negozio: quelli del suo ruolo cliente (anagrafiche.indirizzi: del ruolo, o della sua fornitura), con origine RUOLO; se il ruolo non ne ha nessuno, quelli del suo soggetto (anagrafiche.indirizzi_soggetti), con origine SOGGETTO: e'' il caso di chi si e'' iscritto da se''. C''e'' sempre anche l''indirizzo che un ordine scritto a mano prenderebbe come consegna (script.fn_resolve_indirizzo_slot, ORDINE_VENDITA e CON, col suo ripiego), anche quando e'' del soggetto e il ruolo ha indirizzi suoi: risolta lo segna, ed e'' vero su una riga al piu'' per origine RUOLO; sul soggetto la riga si riconosce dalla fotografia, e due indirizzi del soggetto identici sono segnati tutti e due. La chiave e'' la coppia origine e indirizzo_id, perche'' sono id di due tabelle. Con lo snapshot canonico (script.fn_snapshot_indirizzo, script.fn_snapshot_indirizzo_soggetto) e il suo testo. Sede unica dell''elenco: la leggono shop.fn_indirizzi_consegna, shop.fn_carrello_consegna e shop.fn_consegna_abituale_scegli (E_SHOP_INDIRIZZO_NON_AMMESSO), shop.fn_consegna_abituale, il carrello e la conferma, che rilegge l''indirizzo scelto. Uno slot di consegna non configurato per l''ordine: E_CONFIG_MANCANTE. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
