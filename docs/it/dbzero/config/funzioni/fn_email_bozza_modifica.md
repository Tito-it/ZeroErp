# ⚙️ Funzione `fn_email_bozza_modifica`

```sql
CREATE FUNCTION fn_email_bozza_modifica(p_email_outbox_id bigint, p_dati jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_modifica(p_email_outbox_id bigint, p_dati jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «correggi la bozza»: il delta p_dati su destinatari, oggetto e
--   corpo. Ritorna l'id.
DECLARE
    v_chi     text := 'config.fn_email_bozza_modifica';  -- un nome: nessuna colonna
    v_utente  config.user_emittenti_fiscali.auth_user_id%TYPE;
    -- NUDO di proposito: nomi di colonna, nessuna colonna di cui sia il riflesso.
    v_ammesse text[] := ARRAY['destinatario', 'destinatari_cc', 'oggetto', 'corpo_html',
                              'corpo_testo'];
    v_bozza   config.email_outbox%ROWTYPE;
    -- NUDO di proposito: il delta da scrivere.
    v_dati    jsonb := p_dati;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_azione(v_utente, 'invia_email');

    -- 1) I campi.
    PERFORM script.fn_guard_campi_ammessi(
        p_dati, v_ammesse, 'database', v_chi,
        jsonb_build_object('email_outbox_id', p_email_outbox_id));

    -- 2) La bozza, bloccata.
    v_bozza := config.fn_email_bozza_prendi(p_email_outbox_id, v_chi);

    -- 3) Un destinatario vuoto e' un destinatario che non c'e' ancora.
    IF jsonb_exists(v_dati, 'destinatario')
       AND NULLIF(btrim(v_dati ->> 'destinatario'), '') IS NULL THEN
        v_dati := v_dati || jsonb_build_object('destinatario', NULL);
    END IF;

    -- 4) Il delta.
    PERFORM script.fn_scrivi_riga_da_jsonb(
                'config.email_outbox'::regclass, v_dati,
                jsonb_build_object('id', v_bozza.id));

    RETURN v_bozza.id;
END
$function$

COMMENT ON FUNCTION config.fn_email_bozza_modifica(p_email_outbox_id bigint, p_dati jsonb)
IS 'Verbo: corregge una bozza di mail col delta p_dati, e ne ritorna l''id. Campi ammessi: destinatario, destinatari_cc, oggetto, corpo_html, corpo_testo; un campo fuori elenco e'' E_CAMPO_NON_AMMESSO; quelli assenti restano come sono. Un destinatario vuoto diventa NULL: la bozza puo'' non averlo ancora. Solo in bozza: E_EMAIL_BOZZA_NOT_FOUND se non c''e'' o non si vede, E_EMAIL_NON_BOZZA se la mail e'' in invio, partita o annullata. Permesso: l''azione invia_email. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
