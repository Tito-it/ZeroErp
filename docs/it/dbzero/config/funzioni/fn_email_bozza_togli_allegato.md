{% include-markdown "it/dbzero/config/manual/fn_email_bozza_togli_allegato.md" %}
# ⚙️ Funzione `fn_email_bozza_togli_allegato`

```sql
CREATE FUNCTION fn_email_bozza_togli_allegato(p_email_allegato_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_bozza_togli_allegato(p_email_allegato_id bigint)
 RETURNS character varying
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «togli l'allegato». Ritorna il percorso del file da cancellare.
DECLARE
    v_chi      text := 'config.fn_email_bozza_togli_allegato';  -- un nome: nessuna colonna
    v_utente   config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_outbox   config.email_allegato.email_outbox_id%TYPE;
    v_percorso config.email_allegato.file_path%TYPE;
BEGIN
    -- 0) Il permesso.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_azione(v_utente, 'invia_email');

    -- 1) L'allegato, sotto la RLS di chi chiama.
    SELECT a.email_outbox_id, a.file_path
      INTO v_outbox, v_percorso
      FROM config.email_allegato a
     WHERE a.id = p_email_allegato_id
       FOR UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_EMAIL_ALLEGATO_NOT_FOUND',
            jsonb_build_object('email_allegato_id', p_email_allegato_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 2) La sua bozza, bloccata. L'allegato del solo registro non ha una
    --    bozza: e' storia, e lo dice il guard della tabella.
    IF v_outbox IS NOT NULL THEN
        PERFORM config.fn_email_bozza_prendi(v_outbox, v_chi);
    END IF;

    -- 3) La riga.
    DELETE FROM config.email_allegato a
     WHERE a.id = p_email_allegato_id;

    -- 4) Il file si cancella solo se nessuna riga lo cita piu'.
    IF v_percorso IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM config.email_allegato x WHERE x.file_path = v_percorso) THEN
        RETURN v_percorso;
    END IF;

    RETURN NULL;
END
$function$

COMMENT ON FUNCTION config.fn_email_bozza_togli_allegato(p_email_allegato_id bigint)
IS 'Verbo: toglie un allegato da una bozza di mail. Ritorna il percorso del file caricato se nessuna riga lo cita piu'', e allora chi chiama lo cancella dallo storage dopo il commit; NULL se il file e'' ancora citato dalla storia di un invio, o se l''allegato e'' il file di una stampa, che resta dov''e''. L''allegato che non esiste o non si vede: E_EMAIL_ALLEGATO_NOT_FOUND. Solo in bozza: E_EMAIL_NON_BOZZA; l''allegato legato a una riga del registro e'' storia e non si toglie (E_EMAIL_ALLEGATO_DI_UN_TENTATIVO, dal guard della tabella). Permesso: l''azione invia_email. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
