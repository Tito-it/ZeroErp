{% include-markdown "it/dbzero/anagrafiche/manual/fn_esito_conferma_iscrizione.md" %}
# ⚙️ Funzione `fn_esito_conferma_iscrizione`

```sql
CREATE FUNCTION fn_esito_conferma_iscrizione(p_iscrizione_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_esito_conferma_iscrizione(p_iscrizione_id bigint)
 RETURNS TABLE(esito text, motivo text, soggetto_id uuid, auth_user_id integer)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_isc       anagrafiche.iscrizioni%ROWTYPE;
    v_soggetto  anagrafiche.soggetti%ROWTYPE;
    v_tipo      config.tipi_soggetto_dettaglio.tipo_soggetto_id%TYPE;
    v_auth      anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_sr_cl     anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Dire che cosa produce la conferma della domanda
    --   p_iscrizione_id, senza scrivere: NUOVO, AGGANCIA,
    --   RICHIESTA o RIFIUTATA, col motivo; il soggetto trovato
    --   e la credenziale dell'email, se ci sono.
    --
    -- Regole, in quest'ordine:
    --   - soggetto assente, domanda di una persona fisica,
    --     credenziale con una veste su un'altra persona
    --     fisica: RICHIESTA ALTRA_PERSONA;
    --   - soggetto assente: NUOVO;
    --   - veste su (credenziale, soggetto, azienda) revocata:
    --     RIFIUTATA VESTE_REVOCATA;
    --   - credenziale con una veste su un'altra persona:
    --     RICHIESTA ALTRA_PERSONA;
    --   - soggetto da verificare: RICHIESTA DA_VERIFICARE;
    --   - email non fra i contatti del soggetto: RICHIESTA
    --     EMAIL_NON_TRA_I_CONTATTI;
    --   - non un privato (anagrafiche.fn_natura_e_privato: ditta
    --     individuale, societa', ente, natura assente) o con una
    --     partita IVA scritta: RICHIESTA PARTITA_IVA;
    --   - altrimenti: AGGANCIA.
    --   - domanda che non c'e': E_SCRIPT_CHIAMATA_NON_VALIDA.
    -- =========================================================
    SELECT i.*
      INTO v_isc
      FROM anagrafiche.iscrizioni i
     WHERE i.id = p_iscrizione_id;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_esito_conferma_iscrizione',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('iscrizione_id', p_iscrizione_id),
            NULL::uuid,
            'anagrafiche.fn_esito_conferma_iscrizione',
            'domanda d''iscrizione inesistente');
    END IF;

    v_auth := script.fn_get_auth_user_id_for_email(v_isc.email);
    auth_user_id := v_auth;

    -- Il soggetto, con la chiave dell'indice unico.
    SELECT s.*
      INTO v_soggetto
      FROM anagrafiche.soggetti s
     WHERE s.stato_id = v_isc.stato_id
       AND s.id_fiscale_univoco_cf_piva =
           script.fn_id_fiscale_univoco_cf_piva(v_isc.codice_fiscale, v_isc.partita_iva);

    IF NOT FOUND THEN
        soggetto_id := NULL;
        -- La persona della domanda e' il suo codice fiscale, se e'
        -- una persona fisica; un'altra natura non si confronta, come
        -- fa fn_credenziale_di_altra_persona sul soggetto che c'e'.
        SELECT tsd.tipo_soggetto_id
          INTO v_tipo
          FROM config.tipi_soggetto_dettaglio tsd
         WHERE tsd.id = v_isc.tipo_soggetto_dettaglio_id;

        IF v_auth IS NOT NULL AND v_tipo = 'PF'
           AND anagrafiche.fn_credenziale_di_altra_persona(v_auth, NULL, v_isc.codice_fiscale) THEN
            esito  := 'RICHIESTA';
            motivo := 'ALTRA_PERSONA';
        ELSE
            esito  := 'NUOVO';
            motivo := NULL;
        END IF;
        RETURN NEXT;
        RETURN;
    END IF;

    soggetto_id := v_soggetto.id;

    SELECT sr.id
      INTO v_sr_cl
      FROM anagrafiche.soggetti_ruoli sr
      JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
     WHERE sr.soggetto_id = v_soggetto.id
       AND tr.codice_interno = 'CL';

    -- La revoca tiene sempre.
    IF v_auth IS NOT NULL AND v_sr_cl IS NOT NULL AND EXISTS (
           SELECT 1
             FROM anagrafiche.identita_digitali idg
            WHERE idg.auth_user_id = v_auth
              AND idg.soggetto_ruolo_id = v_sr_cl
              AND idg.ruolo_applicativo = 'CLIENTE'
              AND idg.emittente_soggetto_ruolo_id = v_isc.emittente_soggetto_ruolo_id
              AND idg.revocata_at IS NOT NULL) THEN
        esito  := 'RIFIUTATA';
        motivo := 'VESTE_REVOCATA';
        RETURN NEXT;
        RETURN;
    END IF;

    IF v_auth IS NOT NULL
       AND anagrafiche.fn_credenziale_di_altra_persona(v_auth, v_soggetto.id, NULL) THEN
        esito  := 'RICHIESTA';
        motivo := 'ALTRA_PERSONA';
        RETURN NEXT;
        RETURN;
    END IF;

    IF v_soggetto.da_verificare THEN
        esito  := 'RICHIESTA';
        motivo := 'DA_VERIFICARE';
        RETURN NEXT;
        RETURN;
    END IF;

    IF NOT EXISTS (
           SELECT 1
             FROM anagrafiche.contatti c
            WHERE c.soggetto_id = v_soggetto.id
              AND lower(btrim(c.email)) = v_isc.email) THEN
        esito  := 'RICHIESTA';
        motivo := 'EMAIL_NON_TRA_I_CONTATTI';
        RETURN NEXT;
        RETURN;
    END IF;

    IF NOT anagrafiche.fn_natura_e_privato(v_soggetto.tipo_soggetto_dettaglio_id)
       OR v_soggetto.partita_iva IS NOT NULL THEN
        esito  := 'RICHIESTA';
        motivo := 'PARTITA_IVA';
        RETURN NEXT;
        RETURN;
    END IF;

    esito  := 'AGGANCIA';
    motivo := NULL;
    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_esito_conferma_iscrizione(p_iscrizione_id bigint)
IS 'Che cosa produce la conferma di una domanda d''iscrizione, senza scrivere. Il soggetto si cerca con la chiave dell''indice unico (stato, script.fn_id_fiscale_univoco_cf_piva), la credenziale con l''email. NUOVO: il soggetto non c''e'' e nasce. AGGANCIA: un privato verificato con l''email fra i suoi contatti riceve la veste sull''azienda della porta, e un cliente sotto di lei se non ce l''ha. RICHIESTA, col motivo, passa all''operatore: ALTRA_PERSONA (la credenziale ha una veste su un''altra persona fisica), DA_VERIFICARE, EMAIL_NON_TRA_I_CONTATTI, PARTITA_IVA (una partita IVA, o una natura che non e'' di un privato per anagrafiche.fn_natura_e_privato: ditta individuale, societa'', ente, natura assente: il contatto non prova il potere di rappresentarla). RIFIUTATA, VESTE_REVOCATA: la veste su credenziale, soggetto e azienda e'' revocata, e la revoca tiene. La leggono la madre della conferma, sotto il suo lucchetto, e la lettura del token, per dire se serve la password. Interna: l''app non la esegue.';
```

</div>

---
{% include-markdown "signature-core.md" %}
