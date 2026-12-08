# ⚙️ Funzione `fn_rifiuta_iscrizione`

```sql
CREATE FUNCTION fn_rifiuta_iscrizione(p_iscrizione_id bigint, p_motivo text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_rifiuta_iscrizione(p_iscrizione_id bigint, p_motivo text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi      text := 'anagrafiche.fn_rifiuta_iscrizione';  -- un nome: nessuna colonna
    v_utente   anagrafiche.iscrizioni.esito_da_user_id%TYPE;
    v_isc      anagrafiche.iscrizioni%ROWTYPE;
    v_motivo   anagrafiche.iscrizioni.motivo_rifiuto%TYPE := NULLIF(btrim(p_motivo), '');
    v_esito_at anagrafiche.iscrizioni.esito_at%TYPE := now();
    v_ttl      integer;  -- ttl della regola CLEANUP_AT: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo:
    --   L'operatore rifiuta la domanda p_iscrizione_id col motivo
    --   p_motivo. Il testo va in motivo_rifiuto; in motivo resta
    --   il codice della richiesta.
    --
    -- Regole:
    --   - livello TUTTO sul cliente (E_PERMESSO_NEGATO);
    --   - domanda che non c'e': E_ISCRIZIONE_NON_TROVATA;
    --   - domanda di un'azienda diversa da quella di chi agisce:
    --     E_ISCRIZIONE_ALTRA_AZIENDA;
    --   - motivo vuoto: E_ISCRIZIONE_MOTIVO_OBBLIGATORIO;
    --   - domanda non in richiesta: E_ISCRIZIONE_NON_IN_RICHIESTA.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_livello(v_utente, 'anagrafiche', 'cliente', 'TUTTO');

    SELECT i.*
      INTO v_isc
      FROM anagrafiche.iscrizioni i
     WHERE i.id = p_iscrizione_id
       FOR UPDATE;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_NON_TROVATA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id),
            NULL::uuid,
            COALESCE(p_iscrizione_id::text, ''));
    END IF;

    IF script.fn_get_ba_nuovo_emittente_sr_id(v_chi) IS DISTINCT FROM v_isc.emittente_soggetto_ruolo_id THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_ALTRA_AZIENDA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id,
                               'emittente_soggetto_ruolo_id', v_isc.emittente_soggetto_ruolo_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF v_motivo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_MOTIVO_OBBLIGATORIO',
            jsonb_build_object('campo', 'motivo',
                               'iscrizione_id', p_iscrizione_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    IF v_isc.stato <> 'RICHIESTA' THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_NON_IN_RICHIESTA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id,
                               'stato', v_isc.stato),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT r.ttl_days INTO v_ttl
      FROM dbops.fn_cleanup_at_regola('anagrafiche', 'iscrizioni') r
     WHERE r.motivo_salto IS NULL;

    UPDATE anagrafiche.iscrizioni i
       SET stato            = 'RIFIUTATA',
           motivo_rifiuto   = v_motivo,
           esito_at         = v_esito_at,
           esito_da_user_id = v_utente,
           cleanup_at       = CASE WHEN v_ttl IS NOT NULL
                                   THEN v_esito_at + make_interval(days => v_ttl) END
     WHERE i.id = p_iscrizione_id;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_rifiuta_iscrizione(p_iscrizione_id bigint, p_motivo text)
IS 'Verbo dell''operatore: rifiuta una domanda d''iscrizione in RICHIESTA col motivo che scrive. Niente nasce; la domanda chiude RIFIUTATA, firmata da chi agisce, con la scadenza della regola CLEANUP_AT. Il testo, ripulito dagli spazi ai bordi, va in motivo_rifiuto; in motivo resta il codice della richiesta. Vuole il livello TUTTO sul cliente e che la domanda sia dell''azienda di chi agisce (E_ISCRIZIONE_ALTRA_AZIENDA); una domanda che non c''e'' e'' E_ISCRIZIONE_NON_TROVATA, un motivo vuoto E_ISCRIZIONE_MOTIVO_OBBLIGATORIO, una domanda non in richiesta E_ISCRIZIONE_NON_IN_RICHIESTA. SECURITY DEFINER, search_path fissato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
