# ⚙️ Funzione `fn_fatture_rate`

```sql
CREATE FUNCTION fn_fatture_rate(p_fattura_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fatture_rate(p_fattura_ids bigint[])
 RETURNS TABLE(fattura_id bigint, scadenza_id bigint, numero_rata smallint, rate_totali integer, data_scadenza date, importo numeric, pagato numeric, residuo numeric, scaduto numeric, stato text)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: le rate di N fatture come le legge il cliente. Il residuo viene
    --   dalla base unica dei saldi; «scaduta» e' la rata con un residuo da
    --   pagare e la scadenza prima della data operativa. Non guarda chi chiede.
    -- ⛔ «In lavorazione» non si legge: qui la funzione gira da proprietario,
    --   e quel numero non e' quello che il cliente puo' vedere.
    SELECT s.fattura_id, s.id, s.numero_rata,
           (count(*) OVER (PARTITION BY s.fattura_id))::integer,
           s.data_scadenza,
           round(s.importo, 2),
           round(s.importo, 2) - x.residuo,
           x.residuo,
           y.scaduto,
           shop.fn_stato_pagamento(x.residuo, y.scaduto)
      FROM vendite.fatture_scadenze s
      JOIN pagamenti.fn_get_saldi_rate(
               ARRAY(SELECT r.id
                       FROM vendite.fatture_scadenze r
                      WHERE r.fattura_id = ANY (p_fattura_ids))) q
        ON q.scadenza_id = s.id
     CROSS JOIN (SELECT script.fn_data_operativa() AS oggi) g
     CROSS JOIN LATERAL (SELECT round(q.saldo, 2) AS residuo) x
     CROSS JOIN LATERAL (SELECT round(CASE WHEN s.data_scadenza < g.oggi AND x.residuo > 0
                                           THEN x.residuo ELSE 0 END, 2) AS scaduto) y
     WHERE s.fattura_id = ANY (p_fattura_ids)
$function$

COMMENT ON FUNCTION shop.fn_fatture_rate(p_fattura_ids bigint[])
IS 'Le rate delle fatture p_fattura_ids come le legge il cliente dell''area clienti, una riga per rata: fattura_id, scadenza_id, numero_rata, rate_totali (quante ne ha la fattura), data_scadenza, importo, pagato (cio'' che e'' gia'' stato regolato, in denaro o in altro modo: importo meno residuo), residuo (dalla base unica dei saldi, pagamenti.fn_get_saldi_rate; negativo per la rata di una nota di credito ancora a credito), scaduto (il residuo, se e'' da pagare e la scadenza e'' prima della data operativa, script.fn_data_operativa; altrimenti zero) e stato (shop.fn_stato_pagamento). Importi a due decimali. La rata che scade oggi non e'' scaduta. Non rende l''importo «in lavorazione». Non guarda chi chiede: il perimetro lo decide chi la chiama (shop.fn_fatture_del_cliente, shop.fn_fattura_componi). E'' la sola sede della regola «rata scaduta» per il cliente. INVOKER: gira dentro le funzioni SECURITY DEFINER dell''area clienti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
