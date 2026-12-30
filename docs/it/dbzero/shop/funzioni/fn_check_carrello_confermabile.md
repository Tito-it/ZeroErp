# ⚙️ Funzione `fn_check_carrello_confermabile`

```sql
CREATE FUNCTION fn_check_carrello_confermabile(p_stati text[], p_consegna_scelta boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_check_carrello_confermabile(p_stati text[], p_consegna_scelta boolean)
 RETURNS TABLE(posizione integer, codice text, motivo_key text, righe integer)
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: i motivi per cui un carrello non si conferma, nell'ordine in
    --   cui la conferma li solleva. Nessuna riga: si conferma.
    SELECT m.posizione, m.codice, m.motivo_key, m.righe
      FROM (VALUES
            (1, 'E_SHOP_CARRELLO_VUOTO',       'carrello_vuoto',
                CASE WHEN coalesce(cardinality(p_stati), 0) = 0 THEN 0 END),
            (2, 'E_SHOP_RIGA_NON_VENDIBILE',   'riga_non_vendibile',
                nullif(coalesce(cardinality(array_positions(p_stati, 'NON_VENDIBILE')), 0), 0)),
            (3, 'E_SHOP_RIGA_RIFIUTATA',       'riga_rifiutata',
                nullif(coalesce(cardinality(array_positions(p_stati, 'RIFIUTATA')), 0), 0)),
            (4, 'E_SHOP_RIGA_IN_ATTESA',       'riga_in_attesa',
                nullif(coalesce(cardinality(array_positions(p_stati, 'IN_ATTESA')), 0), 0)),
            (5, 'E_SHOP_RIGA_SCADUTA',         'riga_scaduta',
                nullif(coalesce(cardinality(array_positions(p_stati, 'SCADUTA')), 0), 0)),
            (6, 'E_SHOP_RIGA_SENZA_PREZZO',    'riga_senza_prezzo',
                nullif(coalesce(cardinality(array_positions(p_stati, 'SENZA_PREZZO')), 0), 0)),
            (7, 'E_SHOP_RIGA_NON_ORDINABILE',  'riga_non_ordinabile',
                nullif(coalesce(cardinality(array_positions(p_stati, 'NON_ORDINABILE')), 0), 0)),
            (8, 'E_SHOP_CONSEGNA_MANCANTE',    'consegna_mancante',
                CASE WHEN p_consegna_scelta IS NOT TRUE THEN 0 END)
           ) AS m(posizione, codice, motivo_key, righe)
     WHERE m.righe IS NOT NULL
     ORDER BY m.posizione
$function$

COMMENT ON FUNCTION shop.fn_check_carrello_confermabile(p_stati text[], p_consegna_scelta boolean)
IS 'I motivi per cui un carrello del negozio non si conferma, nell''ordine in cui la conferma li solleva: sede unica, letta da shop.fn_carrello (confermabile e motivi) e da shop.fn_carrello_conferma, che solleva il primo. Riceve gli stati delle righe (shop.fn_carrello_righe_calcolate) e se la consegna e'' scelta fra gli indirizzi ammessi. Nell''ordine: E_SHOP_CARRELLO_VUOTO, E_SHOP_RIGA_NON_VENDIBILE, E_SHOP_RIGA_RIFIUTATA, E_SHOP_RIGA_IN_ATTESA, E_SHOP_RIGA_SCADUTA, E_SHOP_RIGA_SENZA_PREZZO, E_SHOP_RIGA_NON_ORDINABILE, E_SHOP_CONSEGNA_MANCANTE. Per ognuno la chiave del testo (motivo_key) e quante righe lo provocano (0 per i due motivi del carrello). Nessuna riga: il carrello si conferma.';
```

</div>

---
{% include-markdown "signature-core.md" %}
