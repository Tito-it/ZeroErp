{% include-markdown "it/dbzero/config/manual/fn_email_bozza_crea.md" %}
# ⚙️ Funzione `fn_email_bozza_crea`

```sql
CREATE FUNCTION fn_email_bozza_crea(p_dati jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_crea(p_dati jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: la nascita di una bozza di mail, dai campi p_dati. Ritorna l'id.
DECLARE
    v_chi     text := 'config.fn_email_bozza_crea';  -- un nome: nessuna colonna
    v_utente  config.user_emittenti_fiscali.auth_user_id%TYPE;
    -- NUDO di proposito: nomi di colonna, nessuna colonna di cui sia il riflesso.
    v_ammesse text[] := ARRAY['ambito', 'emittente_fiscale_id', 'unita_organizzativa_id',
                              'pratica_id', 'soggetto_ruolo_id', 'auth_user_id',
                              'destinatario', 'destinatari_cc', 'oggetto', 'corpo_html',
                              'corpo_testo', 'email_account_id', 'email_template_id',
                              'contesto_json'];
    -- NUDO di proposito: la riga scritta, come la rende il BB di scrittura.
    v_riga    jsonb;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM config.fn_email_guard_autore(v_utente);

    -- 1) I campi: lo stato e l'autore non si passano.
    PERFORM script.fn_guard_campi_ammessi(
        p_dati, v_ammesse, 'database', v_chi, '{}'::jsonb);

    -- 2) L'ambito si dichiara: il default della colonna e' SISTEMA, e una
    --    bozza che tace nascerebbe di sistema.
    IF NULLIF(btrim(p_dati ->> 'ambito'), '') IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_VALIDAZIONE',
            jsonb_build_object('campo', 'ambito'),
            NULL::uuid,
            'la bozza dichiara il suo ambito');
    END IF;

    -- 3) La riga. Perimetro, forma e padri li giudicano la RLS, i CHECK e i
    --    trigger della tabella.
    v_riga := script.fn_scrivi_riga_da_jsonb(
                  'config.email_outbox'::regclass,
                  p_dati || jsonb_build_object('stato', 'DRAFT',
                                               'creato_da_user_id', v_utente));

    RETURN (v_riga ->> 'id')::bigint;
END$function$

COMMENT ON FUNCTION config.fn_email_bozza_crea(p_dati jsonb)
IS 'Verbo: fa nascere la bozza di una mail (config.email_outbox, stato DRAFT) dai campi di p_dati, e ne ritorna l''id. E'' la sola nascita di una bozza: la compongono anche i verbi che la preparano da un documento. Campi ammessi: ambito (obbligatorio: REPARTO, OPERATORE o SISTEMA), emittente_fiscale_id, unita_organizzativa_id, pratica_id, soggetto_ruolo_id (la controparte), auth_user_id (l''utente a cui la mail e'' diretta), destinatario, destinatari_cc, oggetto, corpo_html, corpo_testo, email_account_id, email_template_id, contesto_json; un campo fuori elenco e'' E_CAMPO_NON_AMMESSO. Lo stato e l''autore non si passano: la bozza nasce DRAFT, di chi la crea. Senza ambito: E_VALIDAZIONE. Il destinatario puo'' mancare: si scrive dopo, e serve alla conferma. Permesso: config.fn_email_guard_autore (l''azione invia_email, oppure l''identita'' viva del processo invia_conferme_negozio) (E_PERMESSO_NEGATO). INVOKER: il perimetro lo giudica la RLS, la forma i CHECK e i trigger della tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
