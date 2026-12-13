{% include-markdown "it/dbzero/anagrafiche/manual/fn_rifiuta_iscrizione.md" %}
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
    --   - chi puo' decidere la domanda lo dice
    --     anagrafiche.fn_check_decisione_iscrizione, chiamata
    --     dopo il lucchetto della riga: l'azienda
    --     (E_ISCRIZIONE_ALTRA_AZIENDA), lo stato
    --     (E_ISCRIZIONE_NON_IN_RICHIESTA);
    --   - motivo vuoto: E_ISCRIZIONE_MOTIVO_OBBLIGATORIO.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_livello(v_utente, 'anagrafiche', 'cliente', 'TUTTO');

    PERFORM 1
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

    -- Dopo il lucchetto: lo stato che la check legge e' quello vero.
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'anagrafiche', v_chi,
        anagrafiche.fn_check_decisione_iscrizione(p_iscrizione_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('iscrizione_id', p_iscrizione_id));

    IF v_motivo IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_ISCRIZIONE_MOTIVO_OBBLIGATORIO',
            jsonb_build_object('campo', 'motivo',
                               'iscrizione_id', p_iscrizione_id),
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
IS 'Verbo dell''operatore: rifiuta una domanda d''iscrizione in RICHIESTA col motivo che scrive. Niente nasce; la domanda chiude RIFIUTATA, firmata da chi agisce, con la scadenza della regola CLEANUP_AT. Il testo, ripulito dagli spazi ai bordi, va in motivo_rifiuto; in motivo resta il codice della richiesta. Vuole il livello TUTTO sul cliente; una domanda che non c''e'' e'' E_ISCRIZIONE_NON_TROVATA. Dopo il lucchetto della riga chiede chi puo'' decidere la domanda ad anagrafiche.fn_check_decisione_iscrizione, di cui solleva il primo motivo: la domanda dev''essere dell''azienda di chi agisce (E_ISCRIZIONE_ALTRA_AZIENDA) e in richiesta (E_ISCRIZIONE_NON_IN_RICHIESTA). Poi il motivo: vuoto e'' E_ISCRIZIONE_MOTIVO_OBBLIGATORIO. SECURITY DEFINER, search_path fissato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
