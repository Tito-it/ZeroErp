{% include-markdown "it/dbzero/config/manual/trgfn_email_allegato_guard_documento.md" %}
# ⚙️ Funzione `trgfn_email_allegato_guard_documento`

```sql
CREATE FUNCTION trgfn_email_allegato_guard_documento()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_email_allegato_guard_documento()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_emittente anagrafiche.emittenti_fiscali.id%TYPE;
    v_ruolo     anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   L'allegato che cita il file di una stampa: la stampa e'
    --   della stessa azienda della mail, e il documento stampato
    --   ha la controparte della mail, o non ne ha.
    --
    -- ⚠️ La mail si legge da chi scrive, sotto la sua row level
    --   security, e va bene cosi': la policy degli allegati chiede
    --   che la mail si veda e si possa scrivere, quindi una mail
    --   che qui risulta assente e' una riga che la policy rifiuta
    --   comunque, dopo questo trigger. Il DOCUMENTO invece lo
    --   legge la check, da proprietario: quello di un'altra
    --   azienda e' il caso da rifiutare, e chi scrive non lo vede.
    -- =========================================================
    IF NEW.documento_generato_file_id IS NULL THEN
        RETURN NEW;
    END IF;

    -- In modifica giudica solo quando cambia il file o la mail.
    IF TG_OP = 'UPDATE'
       AND NEW.documento_generato_file_id IS NOT DISTINCT FROM OLD.documento_generato_file_id
       AND NEW.email_outbox_id IS NOT DISTINCT FROM OLD.email_outbox_id
       AND NEW.email_log_id    IS NOT DISTINCT FROM OLD.email_log_id THEN
        RETURN NEW;
    END IF;

    IF NEW.email_outbox_id IS NOT NULL THEN
        SELECT o.emittente_fiscale_id, o.soggetto_ruolo_id
          INTO v_emittente, v_ruolo
          FROM config.email_outbox o
         WHERE o.id = NEW.email_outbox_id;
    ELSIF NEW.email_log_id IS NOT NULL THEN
        SELECT l.emittente_fiscale_id, l.soggetto_ruolo_id
          INTO v_emittente, v_ruolo
          FROM config.email_log l
         WHERE l.id = NEW.email_log_id;
    ELSE
        RETURN NEW;
    END IF;

    -- La mail non si vede: la riga la rifiuta la policy, o la FK.
    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'config', TG_NAME::text,
        config.fn_check_email_allegato_documento(
            NEW.documento_generato_file_id, v_emittente, v_ruolo),
        'documento_generato_file_id',
        NULL::uuid,
        jsonb_build_object('table',           TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                           'id',              NEW.id,
                           'email_outbox_id', NEW.email_outbox_id,
                           'email_log_id',    NEW.email_log_id));

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_email_allegato_guard_documento()
IS 'Guard: l''allegato di una mail che cita il file di una stampa (config.email_allegato.documento_generato_file_id). La stampa dev''essere della stessa azienda della mail, e il documento stampato deve avere la controparte della mail, o non averne; e la stampa dev''essere spedibile per cio'' che e'': non superata, e non di una fattura che lo SDI non ha ancora ricevuto. Una mail di sistema, che non ha azienda, non porta allegati di stampe. La mail e'' la bozza, se l''allegato ne ha una, altrimenti la riga del registro. La regola e'' config.fn_check_email_allegato_documento, e questo guard ne solleva il primo motivo: E_EMAIL_ALLEGATO_ALTRA_AZIENDA, E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE, E_EMAIL_DOCUMENTO_SUPERATO, E_EMAIL_FATTURA_NON_INVIATA_SDI. Gira anche quando la conferma di una bozza (config.fn_email_bozza_conferma) copia i suoi allegati sulla riga del registro: una bozza che cita una stampa non piu'' spedibile non si conferma. In modifica giudica solo quando cambia il file citato o la mail. L''altro verso, la bozza che cambia azienda o controparte, lo tiene config.trgfn_email_outbox_guard_allegati_documento.';
```

</div>

---
{% include-markdown "signature-core.md" %}
