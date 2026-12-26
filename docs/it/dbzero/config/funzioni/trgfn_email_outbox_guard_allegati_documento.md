{% include-markdown "it/dbzero/config/manual/trgfn_email_outbox_guard_allegati_documento.md" %}
# ⚙️ Funzione `trgfn_email_outbox_guard_allegati_documento`

```sql
CREATE FUNCTION trgfn_email_outbox_guard_allegati_documento()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_email_outbox_guard_allegati_documento()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_allegato record;
BEGIN
    -- =========================================================
    -- Scopo:
    --   La bozza che cambia azienda o controparte non lascia
    --   indietro allegati di stampe che non le appartengono piu'.
    --   E' l'altro verso di config.trgfn_email_allegato_guard_documento.
    --
    -- ⚠️ I valori NUOVI della bozza entrano nella check come
    --   parametri: in un BEFORE UPDATE la tabella porta ancora la
    --   riga di prima, e una check che la rileggesse giudicherebbe
    --   i valori vecchi.
    -- =========================================================
    FOR v_allegato IN
        SELECT a.id, a.documento_generato_file_id
          FROM config.email_allegato a
         WHERE a.email_outbox_id = NEW.id
           AND a.documento_generato_file_id IS NOT NULL
         ORDER BY a.id
    LOOP
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'config', TG_NAME::text,
            config.fn_check_email_allegato_documento(
                v_allegato.documento_generato_file_id,
                NEW.emittente_fiscale_id, NEW.soggetto_ruolo_id),
            NULL,
            NULL::uuid,
            jsonb_build_object('table',             TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'id',                NEW.id,
                               'email_allegato_id', v_allegato.id));
    END LOOP;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_email_outbox_guard_allegati_documento()
IS 'Guard: una bozza di mail (config.email_outbox) che cambia azienda (emittente_fiscale_id) o controparte (soggetto_ruolo_id) non lascia indietro allegati di stampe che non le appartengono piu''. Per ogni suo allegato che cita il file di una stampa chiama config.fn_check_email_allegato_documento coi valori nuovi della bozza, e ne solleva il primo motivo: E_EMAIL_ALLEGATO_ALTRA_AZIENDA, E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE; la check risponde anche per cio'' che la stampa e'' (E_EMAIL_DOCUMENTO_SUPERATO, E_EMAIL_FATTURA_NON_INVIATA_SDI), e allora l''allegato si toglie prima di cambiare la bozza. E'' l''altro verso di config.trgfn_email_allegato_guard_documento: insieme tengono la regola qualunque delle due righe venga scritta. Il montaggio lo fa scattare solo quando una delle due colonne cambia valore.';
```

</div>

---
{% include-markdown "signature-core.md" %}
