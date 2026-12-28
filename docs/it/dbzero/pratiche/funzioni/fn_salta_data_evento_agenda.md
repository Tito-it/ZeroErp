{% include-markdown "it/dbzero/pratiche/manual/fn_salta_data_evento_agenda.md" %}
# ⚙️ Funzione `fn_salta_data_evento_agenda`

```sql
CREATE FUNCTION fn_salta_data_evento_agenda(p_evento_uid uuid, p_giorno date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_salta_data_evento_agenda(p_evento_uid uuid, p_giorno date)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'pratiche.fn_salta_data_evento_agenda';
    v_utente pratiche.eventi_agenda.proprietario_auth_user_id%TYPE;
    v_ev     pratiche.eventi_agenda%ROWTYPE;
    v_primo  pratiche.eventi_agenda.giorno_dal%TYPE;
BEGIN
    v_utente := script.fn_utente_di_sessione(v_chi);
    SELECT e.* INTO v_ev
      FROM pratiche.eventi_agenda e
     WHERE e.uid = p_evento_uid
       AND e.proprietario_auth_user_id = v_utente
       FOR UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_EVENTO_AGENDA_NOT_FOUND',
            jsonb_build_object('evento_uid', p_evento_uid, 'auth_user_id', v_utente),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    v_primo := coalesce(v_ev.giorno_dal, (v_ev.inizio AT TIME ZONE v_ev.fuso)::date);
    IF v_ev.ripeti_unita IS NULL
       OR p_giorno IS NULL
       OR NOT EXISTS (SELECT 1 FROM pratiche.fn_evento_occorrenze(
                                 v_primo, v_ev.ripeti_unita, v_ev.ripeti_ogni, v_ev.ripeti_giorni,
                                 v_ev.ripeti_fino_al, p_giorno, p_giorno)) THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('campo', 'giorno', 'evento_uid', p_evento_uid, 'giorno', p_giorno),
            NULL::uuid,
            'l''evento non si ripete in quella data');
    END IF;

    IF p_giorno <> ALL (v_ev.date_saltate) THEN
        v_ev.date_saltate := ARRAY(SELECT s FROM unnest(array_append(v_ev.date_saltate, p_giorno)) s ORDER BY s);
        -- Una serie senza piu' date non la vedrebbe nessuno, nemmeno per eliminarla.
        IF v_ev.ripeti_fino_al IS NOT NULL
           AND (SELECT count(*) FROM pratiche.fn_evento_occorrenze(
                    v_primo, v_ev.ripeti_unita, v_ev.ripeti_ogni, v_ev.ripeti_giorni,
                    v_ev.ripeti_fino_al, v_primo, v_ev.ripeti_fino_al)) <= cardinality(v_ev.date_saltate) THEN
            DELETE FROM pratiche.eventi_agenda e WHERE e.id = v_ev.id;
            RETURN false;
        END IF;
        UPDATE pratiche.eventi_agenda e
           SET date_saltate = v_ev.date_saltate
         WHERE e.id = v_ev.id;
    END IF;
    RETURN true;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_salta_data_evento_agenda(p_evento_uid uuid, p_giorno date)
IS 'VERBO: toglie un''occorrenza da un evento che si ripete, dal giorno in cui comincia (giorno di pratiche.fn_agenda_eventi). Le altre restano. Rende vero se la serie ha ancora date; falso se quella era l''ultima, e allora l''evento e'' eliminato. Ripeterlo sulla stessa data non cambia niente. Rifiuti: E_EVENTO_AGENDA_NOT_FOUND se l''evento non c''e'' o e'' di un altro; E_PARAMETRO_INVALIDO se non si ripete, o non in quella data. SECURITY DEFINER: l''applicazione legge soltanto la tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
