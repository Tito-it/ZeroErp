{% include-markdown "it/dbzero/anagrafiche/manual/fn_stati_cliente_fornitura.md" %}
# ⚙️ Funzione `fn_stati_cliente_fornitura`

```sql
CREATE FUNCTION fn_stati_cliente_fornitura()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_stati_cliente_fornitura()
 RETURNS character varying[]
 LANGUAGE sql
 STABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT COALESCE(array_agg(sc.codice_interno ORDER BY sc.codice_interno), '{}'::character varying[]) AS "coalesce"
    FROM config.stati_cliente sc
   WHERE sc.fornitura;
END

COMMENT ON FUNCTION anagrafiche.fn_stati_cliente_fornitura()
IS 'I codici interni degli stati del cliente in cui un cliente e'' o e'' stato una fornitura: quelli con config.stati_cliente.fornitura, in ordine di codice interno; nessuno, un array vuoto. La colonna dice attivo, in richiesta di sospensione, sospeso, chiuso in ogni sua forma; non l''annullato, il pre-contrattuale, l''aggregante. Lo leggono la chiave del cliente manuale (anagrafiche.fn_clienti_stessa_chiave), la catena delle istanze (anagrafiche.fn_ricalcola_catena_istanze_pdp, anagrafiche.fn_ricalcola_catena_istanze_chiave) e il guard degli stati del cliente (anagrafiche.trgfn_clienti_guard_stato_date: ogni stato di fornitura pretende la data di attivazione). STABLE: chi la usa in una query la prende come sottoquery non correlata, IN (SELECT unnest(anagrafiche.fn_stati_cliente_fornitura())), calcolata una volta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
