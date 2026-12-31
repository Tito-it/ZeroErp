# ⚙️ Funzione `fn_email_guard_autore`

```sql
CREATE FUNCTION fn_email_guard_autore(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_guard_autore(p_auth_user_id integer)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- Scopo: chi puo' preparare e confermare una mail d'azienda. Una persona
    --   con l'azione invia_email, oppure il processo che manda al cliente le
    --   conferme del negozio: un processo non ha azioni, ha un'identita'.
    IF script.fn_scope_identita_processo(p_auth_user_id, 'invia_conferme_negozio') IS NOT TRUE THEN
        PERFORM script.fn_guard_azione(p_auth_user_id, 'invia_email');
    END IF;
END
$function$

COMMENT ON FUNCTION config.fn_email_guard_autore(p_auth_user_id integer)
IS 'La porta dei verbi che preparano e confermano una mail d''azienda (config.fn_email_bozza_crea, config.fn_email_bozza_da_documento, config.fn_email_bozza_allega_documento, config.fn_email_bozza_conferma): passa chi ha l''azione invia_email, e passa l''identita'' viva del processo invia_conferme_negozio (script.fn_scope_identita_processo), che manda al cliente la conferma di un ordine del negozio e l''avviso di una risposta al prezzo. Ogni altro: E_PERMESSO_NEGATO, da script.fn_guard_azione. Il processo resta senza azioni e senza profilo: il suo potere e'' l''azienda che serve, e la bozza che scrive la giudicano la row level security e i guard di config.email_outbox come per chiunque. Gli altri verbi della bozza (modifica, annulla, allegato da file, togli allegato) chiedono la sola azione: il processo non li usa. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
