{% include-markdown "it/dbzero/script/manual/fn_scope_pratica_riservata_via.md" %}
# ⚙️ Funzione `fn_scope_pratica_riservata_via`

```sql
CREATE FUNCTION fn_scope_pratica_riservata_via(p_modo text, p_valore bigint, p_auth_user_id integer, p_super_admin boolean)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_pratica_riservata_via(p_modo text, p_valore bigint, p_auth_user_id integer, p_super_admin boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER COST 5000
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
    v_riservata   pratiche.pratiche.riservata%TYPE;
    v_richiedente pratiche.pratiche.richiedente_auth_user_id%TYPE;
BEGIN
    -- Scopo: script.fn_scope_pratica_riservata per una riga che appartiene a
    --   una pratica (p_modo 'pratica') o a un suo flusso (p_modo 'flusso').
    -- SECURITY DEFINER: la pratica si trova anche se chi guarda non la vede.
    IF p_super_admin IS TRUE THEN
        RETURN true;
    END IF;

    IF p_modo = 'pratica' THEN
        SELECT p.riservata, p.richiedente_auth_user_id
          INTO v_riservata, v_richiedente
          FROM pratiche.pratiche p
         WHERE p.id = p_valore;
    ELSIF p_modo = 'flusso' THEN
        SELECT p.riservata, p.richiedente_auth_user_id
          INTO v_riservata, v_richiedente
          FROM pratiche.flussi f
          JOIN pratiche.pratiche p ON p.id = f.pratica_id
         WHERE f.id = p_valore;
    ELSE
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_scope_pratica_riservata_via', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('modo', p_modo, 'valore', p_valore),
            NULL::uuid,
            'il modo della pratica riservata: pratica o flusso');
    END IF;

    RETURN script.fn_scope_pratica_riservata(v_riservata, v_richiedente, p_auth_user_id, false);
END
$function$

COMMENT ON FUNCTION script.fn_scope_pratica_riservata_via(p_modo text, p_valore bigint, p_auth_user_id integer, p_super_admin boolean)
IS 'Funzione di scope delle righe che appartengono a una pratica: la regola di script.fn_scope_pratica_riservata sulla pratica trovata dalla chiave. p_modo dice di che cosa e'' la chiave: pratica o flusso; un altro valore solleva E_PARAMETRO_INVALIDO. Una pratica che non esiste non e'' riservata, quindi passa. Con p_auth_user_id NULL resta il solo SUPER_ADMIN. La usano le policy riservata dei satelliti di pratiche.pratiche e delle loro shadow in storico. SECURITY DEFINER: una lettura per chiave, senza le policy della pratica; rende solo si'' o no.';
```

</div>

---
{% include-markdown "signature-core.md" %}
