{% include-markdown "it/dbzero/script/manual/fn_ambiente_dichiarato.md" %}
# ⚙️ Funzione `fn_ambiente_dichiarato`

```sql
CREATE FUNCTION fn_ambiente_dichiarato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_ambiente_dichiarato()
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: l'ambiente di questa installazione, NULL se non e'
    --   ancora dichiarato. Per chi DESCRIVE (panorami,
    --   presidi); chi DECIDE usa script.fn_ambiente_installazione().
    SELECT i.ambiente
      FROM dbops.installazione i
     WHERE i.id = 1;
$function$

COMMENT ON FUNCTION script.fn_ambiente_dichiarato()
IS 'L''ambiente di questa installazione (SVILUPPO o PRODUZIONE) letto da dbops.installazione, oppure NULL se la fase post del provisioning non l''ha ancora dichiarato. Per chi descrive senza decidere (il panorama dei processi, il presidio dbops.vw_ambiente_non_dichiarato): un''installazione non dichiarata e'' proprio la cosa da mostrare. NULL non e'' un valore di ripiego: chi decide in base all''ambiente usa script.fn_ambiente_installazione(), che solleva E_CONFIG_MANCANTE. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
