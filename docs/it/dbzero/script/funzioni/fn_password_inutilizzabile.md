{% include-markdown "it/dbzero/script/manual/fn_password_inutilizzabile.md" %}
# ⚙️ Funzione `fn_password_inutilizzabile`

```sql
CREATE FUNCTION fn_password_inutilizzabile()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_password_inutilizzabile()
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   La password con cui non si entra: '!' in testa (il
    --   prefisso che Django riconosce come «inutilizzabile») e
    --   un valore a caso, perche' due credenziali non abbiano
    --   lo stesso valore.
    -- =========================================================
    RETURN '!' || md5(random()::text || clock_timestamp()::text);
END;
$function$

COMMENT ON FUNCTION script.fn_password_inutilizzabile()
IS 'La password con cui non si entra: la convenzione di Django, un ''!'' in testa e un valore a caso. Django non confronta mai un hash che comincia con ''!'': la credenziale esiste, ma non si autentica con una password finche'' qualcuno non la sceglie. La usano la madre della credenziale (anagrafiche.fn_applica_credenziale_dell_email) quando la password non arriva, l''utente tecnico e il provisioning dei dati di sviluppo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
