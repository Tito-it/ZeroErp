{% include-markdown "it/dbzero/script/manual/fn_provenienza_nota.md" %}
# ⚙️ Funzione `fn_provenienza_nota`

```sql
CREATE FUNCTION fn_provenienza_nota(p_credenziale_id bigint, p_provenienza inet)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_provenienza_nota(p_credenziale_id bigint, p_provenienza inet)
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: la credenziale e' gia' entrata con successo da questa
    --   provenienza, e la memoria non e' scaduta. Scadenza NULL: no.
    SELECT EXISTS (
        SELECT 1
          FROM config.credenziali_provenienze_note n
         WHERE n.credenziale_id = p_credenziale_id
           AND n.provenienza    = p_provenienza
           AND n.cleanup_at     > now());
$function$

COMMENT ON FUNCTION script.fn_provenienza_nota(p_credenziale_id bigint, p_provenienza inet)
IS 'Vero se la credenziale (config.credenziali.id) è già entrata con successo da quella provenienza e la memoria (config.credenziali_provenienze_note) non è scaduta: da lì il login non applica l''attesa crescente. Conta solo una scadenza futura: scaduta, NULL o riga assente danno falso. La usano script.fn_check_blocco_login e script.fn_registra_tentativo_login. Non solleva. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
