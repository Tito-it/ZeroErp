{% include-markdown "it/dbzero/config/manual/fn_email_bozza_prendi.md" %}
# ⚙️ Funzione `fn_email_bozza_prendi`

```sql
CREATE FUNCTION fn_email_bozza_prendi(p_email_outbox_id bigint, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_prendi(p_email_outbox_id bigint, p_chi text)
 RETURNS config.email_outbox
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: la bozza su cui un verbo sta per lavorare, bloccata; o il rifiuto.
DECLARE
    v_bozza config.email_outbox%ROWTYPE;
BEGIN
    SELECT o.* INTO v_bozza
      FROM config.email_outbox o
     WHERE o.id = p_email_outbox_id
       FOR UPDATE;

    -- Quella che non si vede non c'e': la risposta e' la stessa, per non
    -- rivelare le bozze degli altri.
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_EMAIL_BOZZA_NOT_FOUND',
            jsonb_build_object('email_outbox_id', p_email_outbox_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF v_bozza.stato <> 'DRAFT' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', p_chi, 'E_EMAIL_NON_BOZZA',
            jsonb_build_object('email_outbox_id', p_email_outbox_id,
                               'stato', v_bozza.stato),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN v_bozza;
END
$function$

COMMENT ON FUNCTION config.fn_email_bozza_prendi(p_email_outbox_id bigint, p_chi text)
IS 'BB dei verbi della bozza: rende la riga di config.email_outbox su cui un verbo sta per lavorare, bloccata (FOR UPDATE), oppure rifiuta. La bozza che non esiste o che chi chiama non vede e'' E_EMAIL_BOZZA_NOT_FOUND, la stessa risposta nei due casi; la mail che non e'' piu'' in bozza (in invio, partita, simulata, annullata) e'' E_EMAIL_NON_BOZZA, con lo stato nel contesto. p_chi e'' il nome del verbo, per il log. Non controlla il permesso: lo fa il verbo, in prima riga. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
