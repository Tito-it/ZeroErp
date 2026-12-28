{% include-markdown "it/dbzero/script/manual/fn_scope_ruolo_perimetro.md" %}
# ⚙️ Funzione `fn_scope_ruolo_perimetro`

```sql
CREATE FUNCTION fn_scope_ruolo_perimetro(p_perimetro bigint[], p_emittenti_sr bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_ruolo_perimetro(p_perimetro bigint[], p_emittenti_sr bigint[])
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- Una delle aziende del ruolo e' nel perimetro? Perimetro NULL = nessuna
    --   restrizione; nessuna azienda = false per chi ne ha una.
    SELECT p_perimetro IS NULL OR coalesce(p_emittenti_sr && p_perimetro, false)
$function$

COMMENT ON FUNCTION script.fn_scope_ruolo_perimetro(p_perimetro bigint[], p_emittenti_sr bigint[])
IS 'Funzione di scope delle policy dei figli del ruolo cliente: almeno una delle aziende del ruolo sta nel perimetro dell''operatore? Il perimetro lo passa la policy, calcolato una volta per istruzione da script.fn_get_emittenti_scope_sr_ids in una sottoquery non correlata; le aziende le da'' script.fn_get_ruolo_emittenti_sr_ids. Perimetro NULL: nessuna restrizione, true anche per un ruolo senza conti. Perimetro vuoto o nessuna azienda in comune: false. Pura: non legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
