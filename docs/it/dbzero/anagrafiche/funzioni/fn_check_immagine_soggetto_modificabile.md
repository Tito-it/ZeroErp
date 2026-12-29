{% include-markdown "it/dbzero/anagrafiche/manual/fn_check_immagine_soggetto_modificabile.md" %}
# ⚙️ Funzione `fn_check_immagine_soggetto_modificabile`

```sql
CREATE FUNCTION fn_check_immagine_soggetto_modificabile(p_soggetto_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_check_immagine_soggetto_modificabile(p_soggetto_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_utente    anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_emittente anagrafiche.emittenti_fiscali.id%TYPE;
    v_codice    anagrafiche.emittenti_fiscali.codice%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: i motivi per cui l'utente di sessione non puo'
    --   mettere, cambiare o togliere l'immagine del soggetto.
    --   [] = puo'.
    -- =========================================================
    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_check_immagine_soggetto_modificabile',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            'anagrafiche.fn_check_immagine_soggetto_modificabile',
            'soggetto mancante');
    END IF;

    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_check_immagine_soggetto_modificabile');

    -- 1. Il SUPER_ADMIN, prima del perimetro: l'azienda di lavoro non lo ferma.
    IF coalesce(script.fn_is_super_admin(v_utente), false) THEN
        RETURN '[]'::jsonb;
    END IF;

    -- 2. L'operatore sul proprio soggetto. La veste e' quella della sessione,
    --    ed e' della credenziale e utilizzabile oggi.
    IF EXISTS (
        SELECT 1
          FROM script.fn_veste_della_sessione(
                   script.fn_identita_di_sessione('anagrafiche.fn_check_immagine_soggetto_modificabile'),
                   v_utente) v
          JOIN anagrafiche.soggetti_ruoli sr ON sr.id = v.soggetto_ruolo_id
         WHERE v.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo
           AND sr.soggetto_id = p_soggetto_id) THEN
        RETURN '[]'::jsonb;
    END IF;

    -- 3. Il livello con cui si modificano i dati del soggetto.
    IF v_utente IS NULL
       OR NOT script.fn_livello_arriva_al_minimo(
                  script.fn_resolve_livello_oggetto(
                      v_utente, 'anagrafiche', 'soggetto',
                      script.fn_area_di_oggetto('anagrafiche', 'soggetto')),
                  'TUTTO'::config.livello_accesso) THEN
        RETURN jsonb_build_array(jsonb_build_object(
            'codice',     'E_PERMESSO_NEGATO',
            'reason',     'LIVELLO_INSUFFICIENTE',
            'reason_key', 'common.azione_reason.riservata_amministratore',
            'dettaglio',  jsonb_build_object('soggetto_id', p_soggetto_id),
            'valori',     jsonb_build_array()));
    END IF;

    -- 4. L'azienda emittente: solo la propria. Il soggetto ha al piu' un ruolo EF
    --    (uq_soggetto_ruolo), e il ruolo al piu' un emittente. Anche spento: resta
    --    un'azienda, coi suoi documenti.
    SELECT ef.id, ef.codice
      INTO v_emittente, v_codice
      FROM anagrafiche.soggetti_ruoli sr
      JOIN anagrafiche.emittenti_fiscali ef ON ef.soggetto_ruolo_id = sr.id
     WHERE sr.soggetto_id = p_soggetto_id;

    IF v_emittente IS NOT NULL
       AND NOT script.fn_check_user_emittente_scope(v_utente, v_emittente) THEN
        RETURN jsonb_build_array(script.fn_motivo_fuori_perimetro(jsonb_build_object(
            'codice',     'E_SCOPE_EMITTENTE',
            'reason',     'ALTRA_AZIENDA',
            'reason_key', 'common.azione_reason.riservata_amministratore',
            'dettaglio',  jsonb_build_object('soggetto_id', p_soggetto_id),
            'valori',     jsonb_build_array(v_codice))));
    END IF;

    RETURN '[]'::jsonb;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_check_immagine_soggetto_modificabile(p_soggetto_id uuid)
IS 'Check PURA: i motivi per cui l''utente di sessione non puo'' mettere, cambiare o togliere l''immagine del soggetto (anagrafiche.soggetti_immagini); [] = puo''. Nell''ordine: il SUPER_ADMIN puo'' sempre, anche con un''altra azienda di lavoro; l''OPERATORE puo'' sul proprio soggetto, quello della veste di sessione, anche senza permessi sui soggetti; gli altri con il livello TUTTO sul soggetto, lo stesso con cui se ne modificano i dati (E_PERMESSO_NEGATO); se il soggetto e'' un''azienda emittente, anche spenta, solo per la propria azienda (script.fn_check_user_emittente_scope), e il rifiuto passa da script.fn_motivo_fuori_perimetro: E_MODIFICA_RISERVATA_AMMINISTRATORE, che non nomina l''altra azienda. Una sessione di un''altra veste, o senza utente, non puo''. La reason_key e'' sempre common.azione_reason.riservata_amministratore. La legge il backend per il pulsante e la sollevano i verbi fn_imposta_immagine_soggetto e fn_togli_immagine_soggetto. Un soggetto inesistente si giudica come ogni altro: che esista lo dice il verbo. Id NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
