# ⚙️ Funzione `fn_pgtap_crea_veste_cliente_con_utente`

```sql
CREATE FUNCTION fn_pgtap_crea_veste_cliente_con_utente(p_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_crea_veste_cliente_con_utente(p_soggetto_ruolo_id bigint)
 RETURNS TABLE(auth_user_id integer, identita_id bigint)
 LANGUAGE plpgsql
AS $function$
-- Scopo: dare a una fixture pgTAP una persona che entra nell'area clienti per
--   il ruolo cliente p_soggetto_ruolo_id: un utente nuovo, e la sua veste
--   CLIENTE accesa (dbops.fn_pgtap_crea_veste, che prende l'azienda dai conti
--   del ruolo). Rende i due id che la sessione del cliente porta.
-- Uso: SELECT * FROM dbops.fn_pgtap_crea_veste_cliente_con_utente(v_ruolo);
DECLARE
    v_utente anagrafiche.identita_digitali.auth_user_id%TYPE;
BEGIN
    INSERT INTO django.auth_user
           (username, password, is_active, is_staff, is_superuser, first_name, last_name, email, date_joined)
    VALUES ('_pgtap_cli_' || substring(md5(clock_timestamp()::text || random()::text) FROM 1 FOR 12),
            '!', true, false, false, '', '', '', now())
    RETURNING id INTO v_utente;

    RETURN QUERY
    SELECT v_utente,
           dbops.fn_pgtap_crea_veste(v_utente, p_soggetto_ruolo_id,
                                     'CLIENTE'::config.ruolo_applicativo, NULL, true);
END;
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_crea_veste_cliente_con_utente(p_soggetto_ruolo_id bigint)
IS 'Fixture pgTAP: una persona che entra nell''area clienti per un ruolo cliente. Crea un utente nuovo e la sua veste CLIENTE accesa con dbops.fn_pgtap_crea_veste, che prende l''azienda dai conti del ruolo. Rende auth_user_id e identita_id, cioe'' i due valori che la sessione del cliente porta in app.current_user_id e app.current_identita_id.';
```

</div>

---
{% include-markdown "signature-core.md" %}
