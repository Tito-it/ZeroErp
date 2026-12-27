{% include-markdown "it/dbzero/script/manual/fn_check_ponte_django_presente.md" %}
# ⚙️ Funzione `fn_check_ponte_django_presente`

```sql
CREATE FUNCTION fn_check_ponte_django_presente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_ponte_django_presente()
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
BEGIN ATOMIC
 SELECT (EXISTS ( SELECT 1
            FROM (pg_constraint c
              JOIN pg_attribute a ON (((a.attrelid = c.conrelid) AND (a.attnum = c.conkey[1]))))
           WHERE ((c.contype = 'f'::"char") AND (c.conrelid = ('anagrafiche.identita_digitali'::regclass)::oid) AND (c.confrelid = (to_regclass('django.auth_user'::text))::oid) AND (cardinality(c.conkey) = 1) AND (a.attname = 'auth_user_id'::name)))) AS "exists";
END

COMMENT ON FUNCTION script.fn_check_ponte_django_presente()
IS 'Il ponte django e'' nato su questo database? true se esiste la FK di anagrafiche.identita_digitali sulla colonna auth_user_id verso django.auth_user, il legame fra una veste e la sua credenziale; le altre FK della tabella verso django.auth_user non contano. false anche quando django.auth_user non esiste. Le FK del ponte nascono in 90_end solo se la tabella di Django c''e'' gia'' (onFail MARK_RAN), quindi su un database ricostruito da zero mancano. E'' una spia, non il censimento della famiglia: «tutte o nessuna» lo asserisce il pgTAP config/test-fk-auth-user-ponte-django-v1. La legge script.fn_check_credenziale_eliminabile (motivo STORIA_NON_VERIFICABILE, fail-closed) e i pgTAP che provano i due mondi. Legge solo il catalogo. STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
