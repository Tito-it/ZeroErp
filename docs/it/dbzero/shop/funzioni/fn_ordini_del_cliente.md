# ⚙️ Funzione `fn_ordini_del_cliente`

```sql
CREATE FUNCTION fn_ordini_del_cliente(p_chi text, p_ordine_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_ordini_del_cliente(p_chi text, p_ordine_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(ordine_id bigint, numero character varying, data date, stato character varying, stato_descrizione character varying, cliente_id bigint, utility_descrizione character varying, fornitura_indirizzo text, totale_con_iva numeric, anno smallint, serie character varying, progressivo bigint)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_identita  anagrafiche.identita_digitali.id%TYPE := script.fn_identita_di_sessione(p_chi);
    v_perimetro bigint[];
BEGIN
    -- Scopo: gli ordini che la veste CLIENTE della sessione legge (tutti,
    --   o il solo p_ordine_id): quelli dei conti del suo perimetro, fra
    --   quelli che il cliente legge (script.fn_scope_ordine_letto_dal_cliente).
    --   Senza una veste CLIENTE: zero righe.
    IF v_identita IS NULL
       OR script.fn_ruolo_applicativo_di_sessione(p_chi) IS DISTINCT FROM 'CLIENTE'::config.ruolo_applicativo THEN
        RETURN;
    END IF;
    v_perimetro := script.fn_get_identita_ba_perimetro(v_identita);

    RETURN QUERY
    SELECT o.id, o.numero, o.data, st.codice_interno, st.descrizione,
           c.id, u.descrizione,
           (SELECT r.snapshot ->> 'display'
              FROM script.fn_resolve_indirizzo_documento(
                       c.soggetto_ruolo_id, c.istanza_utility_id, 'FORNITURA') r),
           round(o.totale_doc, 2), o.anno, o.serie, o.progressivo
      FROM vendite.ordini o
      JOIN config.stati_doc_ordini st ON st.id = o.stato_doc_ordine_id
      JOIN config.utilities u         ON u.id  = o.utility_id
      LEFT JOIN anagrafiche.clienti c ON c.billing_account_id = o.billing_account_id
     WHERE script.fn_scope_ba_perimetro(v_perimetro, o.billing_account_id)
       AND script.fn_scope_ordine_letto_dal_cliente(o.stato_doc_ordine_id)
       AND (p_ordine_id IS NULL OR o.id = p_ordine_id);
END;
$function$

COMMENT ON FUNCTION shop.fn_ordini_del_cliente(p_chi text, p_ordine_id bigint)
IS 'Gli ordini che la veste CLIENTE della sessione legge nel negozio (tutti, o il solo p_ordine_id): quelli dei conti del suo perimetro (script.fn_get_identita_ba_perimetro), fra quelli che il cliente legge (script.fn_scope_ordine_letto_dal_cliente: fuori dallo stato iniziale). Ci sono gli ordini nati dal carrello e quelli scritti da un operatore, gli annullati si'', le bozze mai. Non chiede il negozio aperto: il cliente cessato legge ancora i suoi ordini. Per ognuno: numero, data, stato (codice e descrizione), il cliente del conto con la descrizione dell''utility e l''indirizzo della fornitura, totale, e anno, serie e progressivo per l''ordinamento. Senza una veste CLIENTE: zero righe. Sede unica del perimetro per shop.fn_ordini e shop.fn_ordine. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
