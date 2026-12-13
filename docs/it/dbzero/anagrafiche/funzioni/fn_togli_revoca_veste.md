{% include-markdown "it/dbzero/anagrafiche/manual/fn_togli_revoca_veste.md" %}
# ⚙️ Funzione `fn_togli_revoca_veste`

```sql
CREATE FUNCTION fn_togli_revoca_veste(p_identita_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_togli_revoca_veste(p_identita_id bigint)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente    anagrafiche.identita_digitali.revocata_da_user_id%TYPE;
    v_riga      anagrafiche.identita_digitali%ROWTYPE;
    v_tolti     integer;  -- conteggio delle righe toccate
BEGIN
    -- =========================================================
    -- Scopo: il nuovo invito dell'amministratore toglie il
    --   segno della revoca dalla quaterna (credenziale, ruolo
    --   anagrafico, tipo, azienda) della veste p_identita_id,
    --   la stessa del segno (trgfn_identita_digitali_guard_revoca).
    --   La veste resta spenta: la accende il link dell'invito.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione('anagrafiche.fn_togli_revoca_veste');

    IF p_identita_id IS NULL OR p_identita_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_togli_revoca_veste', 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('identita_id', p_identita_id),
            NULL::uuid,
            'anagrafiche.fn_togli_revoca_veste',
            'veste mancante');
    END IF;

    SELECT * INTO v_riga
      FROM anagrafiche.identita_digitali idg
     WHERE idg.id = p_identita_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_togli_revoca_veste', 'E_VESTE_NON_TROVATA',
            jsonb_build_object('identita_id', p_identita_id),
            NULL::uuid,
            p_identita_id::text);
    END IF;

    -- Il permesso guarda la veste: il tipo e la sua azienda.
    PERFORM anagrafiche.fn_guard_gestione_veste(v_utente, v_riga.ruolo_applicativo,
                                                v_riga.emittente_soggetto_ruolo_id);

    -- Il nuovo invito manda un link dalla porta principale dell'azienda:
    --   senza, non parte (E_AZIENDA_SENZA_PORTA).
    IF v_riga.emittente_soggetto_ruolo_id IS NOT NULL THEN
        PERFORM script.fn_url_porta_principale(v_riga.emittente_soggetto_ruolo_id);
    END IF;

    UPDATE anagrafiche.identita_digitali idg
       SET revocata_at         = NULL,
           revocata_da_user_id = NULL
     WHERE idg.auth_user_id      = v_riga.auth_user_id
       AND idg.soggetto_ruolo_id = v_riga.soggetto_ruolo_id
       AND idg.ruolo_applicativo = v_riga.ruolo_applicativo
       -- L'azienda nella quaterna: la revoca su X non si toglie dalla veste su Y.
       AND idg.emittente_soggetto_ruolo_id IS NOT DISTINCT FROM v_riga.emittente_soggetto_ruolo_id
       AND idg.revocata_at IS NOT NULL;
    GET DIAGNOSTICS v_tolti = ROW_COUNT;

    RETURN v_tolti > 0;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_togli_revoca_veste(p_identita_id bigint)
IS 'Verbo: il nuovo invito dell''amministratore toglie il segno della revoca (revocata_at, revocata_da_user_id) da tutte le vesti della quaterna (credenziale, ruolo anagrafico, tipo, azienda) di p_identita_id, la stessa con cui anagrafiche.trgfn_identita_digitali_guard_revoca legge il segno: la revoca su un''azienda non si toglie da un''altra. La veste resta spenta: la accende il link dell''invito (anagrafiche.fn_accetta_invito_veste). Senza EXECUTE per l''app: la chiamano il verbo che emette il link, anagrafiche.fn_emetti_invito_veste, e la riattivazione di un utente tecnico, script.fn_riattiva_utente_tecnico. Ritorna se ha tolto un segno; idempotente. Permesso: anagrafiche.fn_guard_gestione_veste sul tipo e sull''azienda della veste, dall''utente della sessione e anche quando non c''e'' niente da togliere (E_PERMESSO_NEGATO, E_SCOPE_EMITTENTE). La veste con l''azienda vuole la porta principale dell''azienda, da cui parte il link (script.fn_url_porta_principale): senza, E_AZIENDA_SENZA_PORTA. Veste assente: E_VESTE_NON_TROVATA; id NULL o non positivo: E_SCRIPT_CHIAMATA_NON_VALIDA. SECURITY DEFINER, search_path fissato: il segno lo tocca solo il proprietario della tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
