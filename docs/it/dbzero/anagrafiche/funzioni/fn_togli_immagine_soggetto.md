{% include-markdown "it/dbzero/anagrafiche/manual/fn_togli_immagine_soggetto.md" %}
# ⚙️ Funzione `fn_togli_immagine_soggetto`

```sql
CREATE FUNCTION fn_togli_immagine_soggetto(p_soggetto_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_togli_immagine_soggetto(p_soggetto_id uuid)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_tolta anagrafiche.soggetti_immagini.storage_key%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: togliere l'immagine di un soggetto. Rende la chiave
    --   dello storage tolta, NULL se non c'era: il file lo cancella
    --   chi chiama, dopo il commit.
    -- Il soggetto NULL lo rifiuta la check.
    -- =========================================================
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche', 'anagrafiche.fn_togli_immagine_soggetto',
        anagrafiche.fn_check_immagine_soggetto_modificabile(p_soggetto_id),
        NULL,
        NULL::uuid,
        -- Il soggetto come bersaglio: e' l'oggetto che «Chiedi all'amministratore» nomina.
        jsonb_build_object(
            'soggetto_id', p_soggetto_id,
            'bersaglio',   script.fn_bersaglio_di_riga(
                               'anagrafiche', 'soggetti', 'id', p_soggetto_id::text)));

    -- In fila con un caricamento sullo stesso soggetto.
    PERFORM 1 FROM anagrafiche.soggetti s WHERE s.id = p_soggetto_id FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_togli_immagine_soggetto', 'E_SOGGETTO_NOT_FOUND',
            jsonb_build_object('soggetto_id', p_soggetto_id),
            NULL::uuid,
            p_soggetto_id::text);
    END IF;

    DELETE FROM anagrafiche.soggetti_immagini si
     WHERE si.soggetto_id = p_soggetto_id
    RETURNING si.storage_key INTO v_tolta;

    RETURN v_tolta;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_togli_immagine_soggetto(p_soggetto_id uuid)
IS 'Verbo: toglie l''immagine di un soggetto. Ritorna la chiave dello storage tolta, NULL se il soggetto non ne aveva (toglierla due volte non e'' un errore): il file lo cancella chi chiama, dopo il commit. Chi puo'' lo dice anagrafiche.fn_check_immagine_soggetto_modificabile, di cui solleva il primo motivo (E_PERMESSO_NEGATO, E_MODIFICA_RISERVATA_AMMINISTRATORE, col soggetto come bersaglio). Soggetto assente: E_SOGGETTO_NOT_FOUND; NULL: E_SCRIPT_CHIAMATA_NON_VALIDA. In fila con anagrafiche.fn_imposta_immagine_soggetto sulla riga del soggetto. SECURITY DEFINER, search_path fissato: la tabella la scrive solo il proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
