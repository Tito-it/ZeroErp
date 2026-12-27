{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_guard_id_fiscale_immutabile.md" %}
# ⚙️ Funzione `trgfn_soggetti_guard_id_fiscale_immutabile`

```sql
CREATE FUNCTION trgfn_soggetti_guard_id_fiscale_immutabile()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- Per ogni colonna: svuotare e' fuori dalla finestra (soggetto
    --   NULL alla regola). Quando blocca, il motivo della finestra
    --   chiusa lo sente solo chi ha il livello (per lui e' la
    --   finestra a bloccare); per gli altri «non si cambia».
    IF NEW.codice_fiscale IS DISTINCT FROM OLD.codice_fiscale
       AND anagrafiche.fn_id_fiscale_bloccato(
               CASE WHEN NEW.codice_fiscale IS NOT NULL THEN NEW.id END,
               OLD.codice_fiscale) THEN
        IF NEW.codice_fiscale IS NOT NULL
           AND anagrafiche.fn_ha_livello_correzione_id_fiscale(
                   script.fn_utente_di_sessione('anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile')) THEN
            PERFORM script.fn_raise_primo_motivo_se_presente(
                'anagrafiche', 'anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile',
                anagrafiche.fn_check_correzione_id_fiscale(NEW.id),
                'codice_fiscale',
                NULL::uuid,
                jsonb_build_object('soggetto_id', NEW.id,
                                   'bersaglio',   jsonb_build_array(
                                       jsonb_build_object('tipo', 'SOGGETTO', 'id', NEW.id::text))));
        END IF;
        PERFORM script.fn_log_and_raise_error(
            'database', 'trgfn_soggetti_guard_id_fiscale_immutabile',
            'E_SOGGETTO_ID_FISCALE_IMMUTABILE',
            jsonb_build_object('campo', 'codice_fiscale', 'soggetto_id', NEW.id),
            NULL::uuid,
            'codice fiscale');
    END IF;

    IF NEW.partita_iva IS DISTINCT FROM OLD.partita_iva
       AND anagrafiche.fn_id_fiscale_bloccato(
               CASE WHEN NEW.partita_iva IS NOT NULL THEN NEW.id END,
               OLD.partita_iva) THEN
        IF NEW.partita_iva IS NOT NULL
           AND anagrafiche.fn_ha_livello_correzione_id_fiscale(
                   script.fn_utente_di_sessione('anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile')) THEN
            PERFORM script.fn_raise_primo_motivo_se_presente(
                'anagrafiche', 'anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile',
                anagrafiche.fn_check_correzione_id_fiscale(NEW.id),
                'partita_iva',
                NULL::uuid,
                jsonb_build_object('soggetto_id', NEW.id,
                                   'bersaglio',   jsonb_build_array(
                                       jsonb_build_object('tipo', 'SOGGETTO', 'id', NEW.id::text))));
        END IF;
        PERFORM script.fn_log_and_raise_error(
            'database', 'trgfn_soggetti_guard_id_fiscale_immutabile',
            'E_SOGGETTO_ID_FISCALE_IMMUTABILE',
            jsonb_build_object('campo', 'partita_iva', 'soggetto_id', NEW.id),
            NULL::uuid,
            'partita IVA');
    END IF;

    -- Lo stato e' meta' della chiave d'unicita': non e' mai NULL.
    --   Anche lo stato portato a NULL si ferma qui, prima del NOT
    --   NULL della colonna, come uno svuotamento.
    IF NEW.stato_id IS DISTINCT FROM OLD.stato_id
       AND anagrafiche.fn_id_fiscale_bloccato(
               CASE WHEN NEW.stato_id IS NOT NULL THEN NEW.id END,
               OLD.stato_id::text) THEN
        IF NEW.stato_id IS NOT NULL
           AND anagrafiche.fn_ha_livello_correzione_id_fiscale(
                   script.fn_utente_di_sessione('anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile')) THEN
            PERFORM script.fn_raise_primo_motivo_se_presente(
                'anagrafiche', 'anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile',
                anagrafiche.fn_check_correzione_id_fiscale(NEW.id),
                'stato_id',
                NULL::uuid,
                jsonb_build_object('soggetto_id', NEW.id,
                                   'bersaglio',   jsonb_build_array(
                                       jsonb_build_object('tipo', 'SOGGETTO', 'id', NEW.id::text))));
        END IF;
        PERFORM script.fn_log_and_raise_error(
            'database', 'trgfn_soggetti_guard_id_fiscale_immutabile',
            'E_SOGGETTO_ID_FISCALE_IMMUTABILE',
            jsonb_build_object('campo', 'stato_id', 'soggetto_id', NEW.id),
            NULL::uuid,
            'stato');
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile()
IS 'Guard di anagrafiche.soggetti (trg_soggetti_a05_guard_id_fiscale_immutabile_upd, BEFORE UPDATE OF codice_fiscale, partita_iva, stato_id; fase a05, perche'' l''immutabilita'' parli prima della presenza e del formato): le parti dell''identificativo fiscale gia'' scritte non si cambiano, salvo il SUPER_ADMIN e, dentro la finestra di correzione, l''operatore col livello TUTTO sul soggetto; non si svuotano, salvo il SUPER_ADMIN; un CF o una P.IVA vuoti si riempiono. La regola e'' anagrafiche.fn_id_fiscale_bloccato, sul soggetto e sul valore OLD (senza soggetto per lo svuotamento); la stessa regola spegne i campi nel form (dbops.lock_columns_conditional, anagrafiche.fn_soggetto_id_fiscale_bloccato). Rifiuti, col campo = la colonna: a chi ha il livello (anagrafiche.fn_ha_livello_correzione_id_fiscale), per cui a bloccare e'' la finestra chiusa, il primo motivo di anagrafiche.fn_check_correzione_id_fiscale (E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE, _ALTRA_AZIENDA, _GERARCHIA_CONTI); altrimenti E_SOGGETTO_ID_FISCALE_IMMUTABILE (senza il livello, senza utente di sessione, lo svuotamento). Confronta i valori gia'' normalizzati da trgfn_soggetti_normalize (a01). I motivi della finestra chiusa portano come bersaglio il soggetto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
