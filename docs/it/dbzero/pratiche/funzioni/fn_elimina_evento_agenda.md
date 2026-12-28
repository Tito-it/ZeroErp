{% include-markdown "it/dbzero/pratiche/manual/fn_elimina_evento_agenda.md" %}
# ⚙️ Funzione `fn_elimina_evento_agenda`

```sql
CREATE FUNCTION fn_elimina_evento_agenda(p_evento_uid uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_elimina_evento_agenda(p_evento_uid uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'pratiche.fn_elimina_evento_agenda';
    v_utente pratiche.eventi_agenda.proprietario_auth_user_id%TYPE;
BEGIN
    v_utente := script.fn_utente_di_sessione(v_chi);
    DELETE FROM pratiche.eventi_agenda e
     WHERE e.uid = p_evento_uid
       AND e.proprietario_auth_user_id = v_utente;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_EVENTO_AGENDA_NOT_FOUND',
            jsonb_build_object('evento_uid', p_evento_uid, 'auth_user_id', v_utente),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_elimina_evento_agenda(p_evento_uid uuid)
IS 'VERBO: elimina un evento dell''agenda di chi agisce; se si ripete, tutta la serie. Una data sola la toglie pratiche.fn_salta_data_evento_agenda. Rifiuti: E_EVENTO_AGENDA_NOT_FOUND se l''evento non c''e'' o e'' di un altro. SECURITY DEFINER: l''applicazione legge soltanto la tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
