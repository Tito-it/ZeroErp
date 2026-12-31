{% include-markdown "it/dbzero/script/manual/fn_scope_email_ambito.md" %}
# ⚙️ Funzione `fn_scope_email_ambito`

```sql
CREATE FUNCTION fn_scope_email_ambito(p_auth_user_id integer, p_ambito character varying, p_emittente_fiscale_id bigint, p_unita_organizzativa_id integer, p_creato_da_user_id integer, p_processo_codice text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_email_ambito(p_auth_user_id integer, p_ambito character varying, p_emittente_fiscale_id bigint, p_unita_organizzativa_id integer, p_creato_da_user_id integer, p_processo_codice text DEFAULT NULL::text)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- =====================================================
    -- Scopo:
    --   «Chi guarda (p_auth_user_id) puo' VEDERE una mail con
    --   questo ambito, questa azienda, questo reparto e questo
    --   autore?» La domanda su UNA mail.
    --
    -- ⭐ Le regole stanno altrove, scritte una volta, e questa le
    --   compone calcolando qui le risposte su chi guarda:
    --     - la regola d'ambito, che vale anche per scrivere:
    --       script.fn_scope_email_ambito_perimetro;
    --     - la lettura allargata di chi ha l'azione
    --       consulta_email_tutte:
    --       script.fn_scope_email_consulta_perimetro.
    --   Le policy non passano di qui: calcolano le risposte una
    --   volta per istruzione. Resta la sede per chi chiede di una
    --   mail sola.
    -- ⚠️ Dice chi VEDE. Chi scrive lo dice la sola regola d'ambito.
    -- ⚠️ p_processo_codice NULL = nessun processo ammesso
    --   (l'outbox). Il log passa 'send_pending_emails':
    --   portare e' leggere.
    -- ⛔ Con p_auth_user_id NULL ogni ramo e' false.
    -- =====================================================
    SELECT script.fn_scope_email_ambito_perimetro(
               script.fn_is_super_admin(p_auth_user_id),
               script.fn_get_uo_id_for_user(p_auth_user_id),
               p_processo_codice IS NOT NULL
                   AND script.fn_scope_identita_processo(p_auth_user_id, p_processo_codice),
               script.fn_get_emittenti_scope_pk_ids(p_auth_user_id),
               p_auth_user_id,
               p_ambito,
               p_emittente_fiscale_id,
               p_unita_organizzativa_id,
               p_creato_da_user_id)
        OR script.fn_scope_email_consulta_perimetro(
               script.fn_scope_email_consulta_tutte(p_auth_user_id),
               script.fn_get_emittenti_scope_pk_ids(p_auth_user_id),
               p_ambito,
               p_emittente_fiscale_id)
$function$

COMMENT ON FUNCTION script.fn_scope_email_ambito(p_auth_user_id integer, p_ambito character varying, p_emittente_fiscale_id bigint, p_unita_organizzativa_id integer, p_creato_da_user_id integer, p_processo_codice text)
IS 'Chi VEDE una mail, chiesto per una mail sola. Compone le due regole, calcolando qui le risposte su chi guarda: la regola d''ambito (script.fn_scope_email_ambito_perimetro: SISTEMA al super admin; REPARTO a chi e'' nello stesso reparto e OPERATORE a chi l''ha creata, piu'' il super admin, dentro l''azienda scelta; AZIENDA a chiunque lavori dentro l''azienda scelta; il processo se nominato) e la lettura allargata di chi ha l''azione consulta_email_tutte (script.fn_scope_email_consulta_perimetro: le mail di reparto e personali dell''azienda in cui lavora). p_processo_codice: il registro passa send_pending_emails (portare e'' leggere), la bozza passa NULL, perche'' nessun processo la apre. Utente NULL: sempre false. Dice chi vede, non chi scrive: le scritture seguono la sola regola d''ambito. Le policy non passano di qui: calcolano le risposte una volta per istruzione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
