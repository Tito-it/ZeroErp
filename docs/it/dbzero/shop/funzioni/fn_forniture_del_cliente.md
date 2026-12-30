# ⚙️ Funzione `fn_forniture_del_cliente`

```sql
CREATE FUNCTION fn_forniture_del_cliente(p_chi text, p_cliente_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_forniture_del_cliente(p_chi text, p_cliente_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(cliente_id bigint, utility_id integer, utility_descrizione character varying, fornitura_indirizzo text, consegna_origine text, consegna_indirizzo_id bigint, consegna_indirizzo text, consegna_scelta boolean, consegna_modificabile boolean, fatturazione_indirizzo text)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_identita  anagrafiche.identita_digitali.id%TYPE := script.fn_identita_di_sessione(p_chi);
    v_perimetro bigint[];  -- gli id dei conti della veste: un elenco, non una colonna
BEGIN
    -- Scopo: le forniture che la veste CLIENTE della sessione legge (tutte,
    --   o la sola p_cliente_id), con la consegna abituale e la fatturazione.
    --   Senza una veste CLIENTE: zero righe.
    IF v_identita IS NULL
       OR script.fn_ruolo_applicativo_di_sessione(p_chi) IS DISTINCT FROM 'CLIENTE'::config.ruolo_applicativo THEN
        RETURN;
    END IF;
    v_perimetro := script.fn_get_identita_ba_perimetro(v_identita);

    RETURN QUERY
    SELECT c.id, c.utility_id, u.descrizione,
           (SELECT r.snapshot ->> 'display'
              FROM script.fn_resolve_indirizzo_documento(
                       c.soggetto_ruolo_id, c.istanza_utility_id, 'FORNITURA') r),
           a.origine, a.indirizzo_id, a.indirizzo, coalesce(a.scelta, false),
           shop.fn_negozio_aperto(c.id),
           (SELECT s.snapshot ->> 'display'
              FROM config.tipi_indirizzi t
             CROSS JOIN LATERAL script.fn_resolve_indirizzo_slot(
                            'ORDINE_VENDITA', t.id, c.soggetto_ruolo_id, c.istanza_utility_id) s
             WHERE t.codice_interno = 'FATT')
      FROM anagrafiche.clienti c
      JOIN config.utilities u ON u.id = c.utility_id
      LEFT JOIN LATERAL shop.fn_consegna_abituale(c.id) a ON true
     WHERE script.fn_scope_ba_perimetro(v_perimetro, c.billing_account_id)
       AND (p_cliente_id IS NULL OR c.id = p_cliente_id)
     ORDER BY u.descrizione, c.id;
END;
$function$

COMMENT ON FUNCTION shop.fn_forniture_del_cliente(p_chi text, p_cliente_id bigint)
IS 'Le forniture che la veste CLIENTE della sessione legge (tutte, o la sola p_cliente_id): i clienti dei conti del suo perimetro (script.fn_get_identita_ba_perimetro), anche quelli per cui il negozio e'' chiuso. Per ognuna: l''utility con la sua descrizione, l''indirizzo della fornitura, la consegna abituale (shop.fn_consegna_abituale: consegna_origine e consegna_indirizzo_id sono la chiave, consegna_indirizzo il testo, consegna_scelta dice se l''ha scelta il cliente o viene dall''anagrafica; vuota se l''anagrafica non ne ha una), consegna_modificabile (vero se il negozio e'' aperto per quel cliente, shop.fn_negozio_aperto: la consegna abituale vale per i soli ordini del negozio) e l''indirizzo di fatturazione, risolto come su un ordine (script.fn_resolve_indirizzo_slot, ORDINE_VENDITA e FATT). I testi sono gia'' composti. Ordine: utility, cliente. Senza una veste CLIENTE: zero righe. Sede unica per shop.fn_forniture e shop.fn_consegna_abituale_scegli. p_chi e'' il nome di chi chiama, per i messaggi. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
