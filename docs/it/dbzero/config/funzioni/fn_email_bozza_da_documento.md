{% include-markdown "it/dbzero/config/manual/fn_email_bozza_da_documento.md" %}
# ⚙️ Funzione `fn_email_bozza_da_documento`

```sql
CREATE FUNCTION fn_email_bozza_da_documento(p_documento_generato_id bigint, p_ambito character varying, p_oggetto text, p_corpo_html text, p_corpo_testo text, p_email_template_id integer, p_contesto_json jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_da_documento(p_documento_generato_id bigint, p_ambito character varying, p_oggetto text, p_corpo_html text, p_corpo_testo text DEFAULT NULL::text, p_email_template_id integer DEFAULT NULL::integer, p_contesto_json jsonb DEFAULT '{}'::jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «invia per email» su una stampa: nasce la bozza, con azienda,
--   controparte, destinatario proposto e i file della stampa. Ritorna l'id.
DECLARE
    v_chi       text := 'config.fn_email_bozza_da_documento';  -- un nome: nessuna colonna
    v_utente    config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_emittente documenti.documenti_generati.emittente_fiscale_id%TYPE;
    v_tipo      documenti.documenti_generati.sorgente_tipo_id%TYPE;
    v_sorg_id   documenti.documenti_generati.sorgente_id%TYPE;
    v_sorg_uid  documenti.documenti_generati.sorgente_uid%TYPE;
    v_ambito    config.email_outbox.ambito%TYPE;
    v_uo        config.unita_organizzative.id%TYPE;
    v_account   config.email_outbox.email_account_id%TYPE;
    v_ruolo     anagrafiche.soggetti_ruoli.id%TYPE;
    v_conto     anagrafiche.billing_account.id%TYPE;
    v_dest      config.email_outbox.destinatario%TYPE;
    v_bozza_id  config.email_outbox.id%TYPE;
    v_file_id   documenti.documenti_generati_file.id%TYPE;
    -- NUDO di proposito: i motivi della check.
    v_motivi    jsonb;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM config.fn_email_guard_autore(v_utente);

    -- 1) Il documento, sotto la RLS di chi chiama.
    SELECT d.emittente_fiscale_id, d.sorgente_tipo_id, d.sorgente_id, d.sorgente_uid
      INTO v_emittente, v_tipo, v_sorg_id, v_sorg_uid
      FROM documenti.documenti_generati d
     WHERE d.id = p_documento_generato_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_EMAIL_DOCUMENTO_NON_TROVATO',
            jsonb_build_object('documento_generato_id', p_documento_generato_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 2) Il gesto e' ammesso: la stessa check che spegne il pulsante.
    v_motivi := script.fn_check_invia_email_documento(p_documento_generato_id);
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'database', v_chi,
        v_motivi,
        NULL,
        NULL::uuid,
        jsonb_build_object(
            'documento_generato_id', p_documento_generato_id,
            'reason',                v_motivi -> 0 ->> 'reason'));

    -- 3) L'ambito, il reparto e l'account: la regola di ogni bozza.
    SELECT a.ambito, a.unita_organizzativa_id, a.email_account_id
      INTO v_ambito, v_uo, v_account
      FROM config.fn_email_ambito_bozza(
               v_utente, p_ambito, v_chi,
               jsonb_build_object('documento_generato_id', p_documento_generato_id)) a;

    -- 4) Di chi e' il documento, e a chi si scrive.
    SELECT c.soggetto_ruolo_id, c.billing_account_id INTO v_ruolo, v_conto
      FROM script.fn_get_sorgente_controparte_sr_id(v_tipo, v_sorg_id, v_sorg_uid) c;

    IF script.fn_scope_identita_processo(v_utente, 'invia_conferme_negozio') THEN
        -- La bozza del processo parte da sola, qualunque sia l'ambito:
        -- nessuno vedrebbe un campo vuoto. Fra i predefiniti di istanza,
        -- ruolo e soggetto della controparte, il primo con una mail.
        -- ⚠️ E' la regola con cui il lavoro del processo dice il
        -- destinatario (shop.fn_invio_lavoro): stessa funzione, cosi' la
        -- bozza scrive a chi il lavoro ha promesso.
        SELECT pe.email INTO v_dest
          FROM anagrafiche.soggetti_ruoli sr
          LEFT JOIN anagrafiche.billing_account ba ON ba.id = v_conto
         CROSS JOIN LATERAL script.fn_contatto_predefinito_con_email(
                        sr.soggetto_id, sr.id, ba.istanza_utility_id) pe
         WHERE sr.id = v_ruolo;
    ELSE
        -- La bozza di una persona: si propone il contatto predefinito della
        -- controparte, se ha un indirizzo. Se non lo ha il campo resta
        -- vuoto, e lo scrive chi ha la bozza davanti.
        SELECT p.email INTO v_dest
          FROM config.fn_email_destinatari_proposti(p_documento_generato_id) p
         WHERE p.parte = 'CONTROPARTE'
           AND p.predefinito
         ORDER BY p.contatto_id
         LIMIT 1;
    END IF;

    -- 5) La bozza. Oggetto e corpo sono quelli resi da chi chiama.
    v_bozza_id := config.fn_email_bozza_crea(
        jsonb_strip_nulls(jsonb_build_object(
            'ambito',                 v_ambito,
            'emittente_fiscale_id',   v_emittente,
            'unita_organizzativa_id', v_uo,
            'soggetto_ruolo_id',      v_ruolo,
            'destinatario',           v_dest,
            'oggetto',                p_oggetto,
            'corpo_html',             p_corpo_html,
            'corpo_testo',            p_corpo_testo,
            'email_account_id',       v_account,
            'email_template_id',      p_email_template_id,
            'contesto_json',          COALESCE(p_contesto_json, '{}'::jsonb))));

    -- 6) I file della stampa: prima il principale, poi i suoi allegati.
    FOR v_file_id IN
        SELECT f.id
          FROM documenti.documenti_generati_file f
         WHERE f.documento_generato_id = p_documento_generato_id
         ORDER BY f.is_principale DESC, f.ordinamento, f.id
    LOOP
        PERFORM config.fn_email_bozza_allega_documento(v_bozza_id, v_file_id);
    END LOOP;

    RETURN v_bozza_id;
END$function$

COMMENT ON FUNCTION config.fn_email_bozza_da_documento(p_documento_generato_id bigint, p_ambito character varying, p_oggetto text, p_corpo_html text, p_corpo_testo text, p_email_template_id integer, p_contesto_json jsonb)
IS 'Verbo: prepara la bozza della mail che spedisce un documento stampato, e ne ritorna l''id. Oggetto e corpo arrivano gia'' resi da chi chiama, che ha chiesto il template a config.fn_resolve_email_template e lo ha reso col suo motore; p_email_template_id e p_contesto_json ne lasciano la traccia sulla bozza. La bozza prende dal documento l''azienda e la controparte (script.fn_get_sorgente_controparte_sr_id); l''ambito e'' REPARTO, OPERATORE o AZIENDA, e con lui il reparto e l''account, li decide config.fn_email_ambito_bozza (REPARTO per chi non ha un reparto diventa OPERATORE; AZIENDA e'' del solo processo delle mail dell''area clienti). Il destinatario dipende da chi scrive la bozza. Una persona: il contatto predefinito della controparte fra quelli di config.fn_email_destinatari_proposti, se ha un indirizzo; altrimenti la bozza nasce senza destinatario, e lo scrive l''operatore. Il processo invia_conferme_negozio (script.fn_scope_identita_processo), la cui mail parte da sola qualunque sia l''ambito: fra i contatti predefiniti di istanza, ruolo e soggetto della controparte il primo che ha un indirizzo (script.fn_contatto_predefinito_con_email, con l''istanza del conto del documento), cioe'' lo stesso che shop.fn_invio_lavoro da'' al processo come destinatario; se nessuno ce l''ha la bozza nasce senza destinatario e non si conferma. Allegati: il file principale e gli allegati della stampa, con config.fn_email_bozza_allega_documento (limiti di numero e peso, formato, azienda e controparte compresi). Rifiuti: il documento che non esiste o non si vede (E_EMAIL_DOCUMENTO_NON_TROVATO); il primo motivo di script.fn_check_invia_email_documento (azienda non scelta, stampa superata, fattura non ancora inviata allo SDI, stampa senza file); l''ambito che manca (E_VALIDAZIONE) e un ambito che non e'' di un documento, come SISTEMA (E_EMAIL_BOZZA_AMBITO_NON_AMMESSO). Permesso: config.fn_email_guard_autore (l''azione invia_email, oppure l''identita'' viva del processo invia_conferme_negozio). E'' il verbo dell''azione INVIA_EMAIL_DOCUMENTO in config.azioni_riga. INVOKER: compone config.fn_email_bozza_crea.';
```

</div>

---
{% include-markdown "signature-core.md" %}
