{% include-markdown "it/dbzero/script/manual/fn_credenziale_bloccata.md" %}
# ⚙️ Funzione `fn_credenziale_bloccata`

```sql
CREATE FUNCTION fn_credenziale_bloccata(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_credenziale_bloccata(p_auth_user_id integer)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: un amministratore ha bloccato questa credenziale? Solo quello:
--   freno e attesa del login non contano. Riga assente: no.
BEGIN
    IF p_auth_user_id IS NULL OR p_auth_user_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_credenziale_bloccata', 'E_AUTH_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_auth_user_id', 'valore', p_auth_user_id),
            NULL::uuid,
            VARIADIC ARRAY['script.fn_credenziale_bloccata',
                           'credenziale assente o non valida']);
    END IF;

    RETURN EXISTS (
        SELECT 1
          FROM config.credenziali c
         WHERE c.auth_user_id = p_auth_user_id
           AND c.bloccata_at IS NOT NULL);
END;
$function$

COMMENT ON FUNCTION script.fn_credenziale_bloccata(p_auth_user_id integer)
IS 'Vero se la credenziale (django.auth_user.id) è bloccata da un amministratore (config.credenziali.bloccata_at, scritto da script.fn_blocca_credenziale). Solo quello: il freno sulla provenienza e l''attesa crescente, che nascono dalle password sbagliate, non contano; prima della password li giudica script.fn_check_blocco_login. Riga assente: falso. Serve a chi apre o rinnova una sessione, dopo aver preso il lucchetto delle sessioni. NULL o <= 0 -> E_AUTH_CHIAMATA_NON_VALIDA. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
