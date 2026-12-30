# ⚙️ Funzione `fn_veste_cliente_su_emittente`

```sql
CREATE FUNCTION fn_veste_cliente_su_emittente(p_emittente_fiscale_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_veste_cliente_su_emittente(p_emittente_fiscale_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: la sessione e' una veste CLIENTE accesa, e l'azienda chiesta
    --   e' quella di un conto del suo perimetro.
    SELECT script.fn_ruolo_applicativo_di_sessione('script.fn_veste_cliente_su_emittente')
               IS NOT DISTINCT FROM 'CLIENTE'::config.ruolo_applicativo
       AND EXISTS (
               SELECT 1
                 FROM anagrafiche.emittenti_fiscali ef
                 JOIN unnest(script.fn_get_identita_ba_perimetro(
                                 script.fn_identita_di_sessione('script.fn_veste_cliente_su_emittente'))) AS ba(id)
                   ON script.fn_get_ba_emittente_sr_id_installazione(ba.id) = ef.soggetto_ruolo_id
                WHERE ef.id = p_emittente_fiscale_id)
$function$

COMMENT ON FUNCTION script.fn_veste_cliente_su_emittente(p_emittente_fiscale_id bigint)
IS 'Vero se la sessione e'' una veste CLIENTE utilizzabile e l''emittente fiscale chiesto e'' l''azienda di un conto del suo perimetro (script.fn_get_identita_ba_perimetro, script.fn_get_ba_emittente_sr_id_installazione). Senza veste, con un''altra veste o su un''altra azienda: falso, mai NULL. La legge script.trgfn_guard_emittente_scope per il ramo della veste CLIENTE, che vale solo dentro una SECURITY DEFINER. INVOKER, non eseguibile dall''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
