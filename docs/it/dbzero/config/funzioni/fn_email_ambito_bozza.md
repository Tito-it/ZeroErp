{% include-markdown "it/dbzero/config/manual/fn_email_ambito_bozza.md" %}
# ⚙️ Funzione `fn_email_ambito_bozza`

```sql
CREATE FUNCTION fn_email_ambito_bozza(p_auth_user_id integer, p_ambito character varying, p_chi text, p_dettagli jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_ambito_bozza(p_auth_user_id integer, p_ambito character varying, p_chi text, p_dettagli jsonb DEFAULT '{}'::jsonb)
 RETURNS TABLE(ambito character varying, unita_organizzativa_id integer, email_account_id integer)
 LANGUAGE plpgsql
 ROWS 1
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: dall'ambito CHIESTO per una bozza a quello che la bozza avra', col suo
--   reparto e col suo account. Una riga.
-- Parametri: p_auth_user_id, l'autore della bozza; p_ambito, REPARTO o OPERATORE,
--   oppure AZIENDA per il processo delle mail del negozio;
--   p_chi e p_dettagli, il verbo che chiama e il contesto, per l'errore.
-- Solleva: E_VALIDAZIONE se l'ambito manca, E_EMAIL_BOZZA_AMBITO_NON_AMMESSO se
--   non e' di una bozza preparata da una persona (SISTEMA).
#variable_conflict use_column
DECLARE
    v_uo config.unita_organizzative.id%TYPE;
BEGIN
    IF p_ambito IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_VALIDAZIONE',
            p_dettagli || jsonb_build_object('parametro', 'ambito'),
            NULL::uuid,
            'l''ambito della mail e'' obbligatorio');
    END IF;

    IF p_ambito NOT IN ('REPARTO', 'OPERATORE', 'AZIENDA') THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_EMAIL_BOZZA_AMBITO_NON_AMMESSO',
            p_dettagli || jsonb_build_object('ambito', p_ambito),
            NULL::uuid,
            p_ambito);
    END IF;

    -- La mail d'azienda: solo il processo, senza reparto, dall'account di
    -- sistema. L'indirizzo a cui si risponde lo scrive config.fn_email_bozza_crea.
    IF p_ambito = 'AZIENDA' THEN
        PERFORM config.fn_email_guard_ambito_azienda(p_auth_user_id, p_chi, p_dettagli);

        RETURN QUERY
        SELECT 'AZIENDA'::varchar,
               NULL::integer,
               (config.fn_resolve_email_account(NULL) ->> 'id')::integer;
        RETURN;
    END IF;

    -- Chi non ha un reparto scrive a nome suo.
    IF p_ambito = 'REPARTO' THEN
        v_uo := script.fn_get_uo_id_for_user(p_auth_user_id);
    END IF;

    -- L'account segue l'ambito: quello del reparto, altrimenti quello di sistema.
    RETURN QUERY
    SELECT CASE WHEN v_uo IS NULL THEN 'OPERATORE' ELSE 'REPARTO' END::varchar,
           v_uo,
           (config.fn_resolve_email_account(v_uo) ->> 'id')::integer;
END
$function$

COMMENT ON FUNCTION config.fn_email_ambito_bozza(p_auth_user_id integer, p_ambito character varying, p_chi text, p_dettagli jsonb)
IS 'Dall''ambito chiesto per la bozza di una mail a quello che la bozza avra'', col reparto e con l''account da cui parte: la regola sola di chi prepara la bozza da un documento (config.fn_email_bozza_da_documento) e di chi ne cambia l''ambito (config.fn_email_bozza_modifica). REPARTO porta il reparto dell''autore (script.fn_get_uo_id_for_user); chi non ha un reparto riceve OPERATORE, cioe'' una bozza personale. L''account e'' quello del reparto, altrimenti quello di sistema (config.fn_resolve_email_account); NULL se nessuno e'' acceso. AZIENDA e'' del solo processo che manda le mail del negozio (config.fn_email_guard_ambito_azienda): resta AZIENDA, senza reparto, con l''account di sistema. Una riga. Solleva E_VALIDAZIONE se l''ambito manca ed E_EMAIL_BOZZA_AMBITO_NON_AMMESSO se non e'' REPARTO, OPERATORE ne'' AZIENDA, e se AZIENDA lo chiede una persona: la mail di sistema non e'' una bozza di una persona, e una persona non scrive a nome dell''azienda. p_chi e p_dettagli sono il verbo che chiama e il contesto dell''errore. INVOKER, non scrive.';
```

</div>

---
{% include-markdown "signature-core.md" %}
