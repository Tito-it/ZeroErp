# ⚙️ Funzione `fn_richiesta_prezzo_blocca`

```sql
CREATE FUNCTION fn_richiesta_prezzo_blocca(p_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_richiesta_prezzo_blocca(p_riga_id bigint)
 RETURNS void
 LANGUAGE sql
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: blocca il carrello della riga, se c'e'. Chi decide una richiesta
    --   di prezzo va in fila col cliente che cambia il carrello o lo conferma.
    SELECT 1
      FROM shop.carrelli k
     WHERE k.id = (SELECT r.carrello_id FROM shop.carrelli_righe r WHERE r.id = p_riga_id)
       FOR UPDATE;
$function$

COMMENT ON FUNCTION shop.fn_richiesta_prezzo_blocca(p_riga_id bigint)
IS 'Primo passo dei due verbi con cui l''operatore chiude una richiesta di prezzo: blocca il carrello della riga, cosi'' la decisione va in fila col cliente che cambia il carrello o lo conferma. Non giudica: la riga e il suo stato li giudica shop.fn_check_richiesta_prezzo_decidibile, chiamata dopo il lucchetto. Interna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
