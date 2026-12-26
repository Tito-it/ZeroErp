{% include-markdown "it/dbzero/config/manual/trgfn_email_log_guard_registro.md" %}
# ⚙️ Funzione `trgfn_email_log_guard_registro`

```sql
CREATE FUNCTION trgfn_email_log_guard_registro()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_email_log_guard_registro()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- Le colonne dell'esito: l'unica parte della riga che un invio riscrive.
    c_esito    CONSTANT text[] := ARRAY['stato', 'errore', 'tentativi',
                                        'prossimo_tentativo', 'inviato_at',
                                        'email_account_id'];
    -- I due id dell'utente: cambiano solo per la cascata della loro FK.
    c_utente   CONSTANT text[] := ARRAY['auth_user_id', 'creato_da_user_id'];
    v_fuori    text[];   -- tecniche e generate, fuori dal confronto
    v_prima    jsonb;    -- la riga di prima, senza le colonne fuori confronto
    v_dopo     jsonb;    -- la riga nuova, idem
    v_cambiate text[];   -- i nomi delle colonne cambiate: contesto, non frase
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il registro delle mail non si riscrive. Di una riga
    --   cambia l'esito, finche' non e' finale; il legame con la
    --   bozza si scrive una volta; il resto e' cio' che e' stato
    --   spedito, e resta com'e'. La riga non si cancella.
    -- =========================================================
    IF TG_OP = 'DELETE' THEN
        PERFORM script.fn_log_and_raise_error(
            'config', TG_NAME::text, 'E_EMAIL_LOG_DELETE_VIETATA',
            jsonb_build_object('table', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'id',    OLD.id),
            NULL::uuid,
            OLD.oggetto);
    END IF;

    v_fuori := script.fn_colonne_fuori_confronto(TG_RELID);
    v_prima := to_jsonb(OLD) - v_fuori;
    v_dopo  := to_jsonb(NEW) - v_fuori;

    -- Il salvataggio che riscrive la riga uguale non cambia niente.
    IF v_prima = v_dopo THEN
        RETURN NEW;
    END IF;

    -- ── Il contenuto ──────────────────────────────────────
    -- Tutto cio' che non e' esito, legame con la bozza o id utente.
    IF (v_prima - c_esito - c_utente - 'email_outbox_id')
       <> (v_dopo - c_esito - c_utente - 'email_outbox_id') THEN
        SELECT array_agg(p.key ORDER BY p.key) INTO v_cambiate
          FROM jsonb_each(v_prima - c_esito - c_utente - 'email_outbox_id') p
         WHERE p.value IS DISTINCT FROM (v_dopo -> p.key);

        PERFORM script.fn_log_and_raise_error(
            'config', TG_NAME::text, 'E_EMAIL_LOG_IMMUTABILE',
            jsonb_build_object('table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'id',      OLD.id,
                               'colonne', to_jsonb(v_cambiate)),
            NULL::uuid,
            OLD.oggetto);
    END IF;

    -- ── Il legame con la bozza: da vuoto a un valore ──────
    IF NEW.email_outbox_id IS DISTINCT FROM OLD.email_outbox_id
       AND OLD.email_outbox_id IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'config', TG_NAME::text, 'E_EMAIL_LOG_IMMUTABILE',
            jsonb_build_object('table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'id',      OLD.id,
                               'colonne', jsonb_build_array('email_outbox_id')),
            NULL::uuid,
            OLD.oggetto);
    END IF;

    -- ── Gli id dell'utente: solo dalla cascata della FK ───
    -- La cascata scrive la riga da dentro il trigger della chiave
    -- esterna: questo guard si trova annidato. Un'istruzione
    -- diretta lo trova al primo livello, ed e' rifiutata.
    IF (NEW.auth_user_id IS DISTINCT FROM OLD.auth_user_id
        OR NEW.creato_da_user_id IS DISTINCT FROM OLD.creato_da_user_id)
       AND pg_trigger_depth() < 2 THEN
        PERFORM script.fn_log_and_raise_error(
            'config', TG_NAME::text, 'E_EMAIL_LOG_IMMUTABILE',
            jsonb_build_object('table',   TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'id',      OLD.id,
                               'colonne', to_jsonb(c_utente)),
            NULL::uuid,
            OLD.oggetto);
    END IF;

    -- ── L'esito: finche' non e' finale ────────────────────
    -- Si giudica la riga com'ERA: e' lei a dire se era chiusa.
    -- IS NOT FALSE: uno stato che il predicato non conosce e'
    -- chiuso, non aperto.
    IF (SELECT jsonb_object_agg(k, v_prima -> k) FROM unnest(c_esito) AS k)
       <> (SELECT jsonb_object_agg(k, v_dopo -> k) FROM unnest(c_esito) AS k)
       AND script.fn_email_esito_finale(OLD.stato, OLD.tentativi, OLD.max_tentativi)
           IS NOT FALSE THEN
        PERFORM script.fn_log_and_raise_error(
            'config', TG_NAME::text, 'E_EMAIL_LOG_ESITO_CHIUSO',
            jsonb_build_object('table',         TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'id',            OLD.id,
                               'stato',         OLD.stato,
                               'tentativi',     OLD.tentativi,
                               'max_tentativi', OLD.max_tentativi,
                               'stato_chiesto', NEW.stato),
            NULL::uuid,
            OLD.oggetto,
            OLD.stato);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_email_log_guard_registro()
IS 'Guard: il registro delle mail (config.email_log) non si riscrive. Di una riga cambiano solo: l''esito (stato, errore, tentativi, prossimo_tentativo, inviato_at, email_account_id), e solo finche'' la riga non ha un esito finale secondo script.fn_email_esito_finale, cosi'' una mail consegnata non torna fallita e una fallita a tentativi esauriti non diventa consegnata; il legame con la bozza (email_outbox_id), da vuoto a un valore, una volta; i due id dell''utente (auth_user_id, creato_da_user_id), quando li scrive la cascata della loro chiave esterna, che il guard riconosce dal trovarsi annidato in un altro trigger. Ogni altra colonna e'' cio'' che e'' stato spedito e non si modifica, e la riga non si cancella. Il salvataggio che riscrive la riga uguale passa; il confronto lascia fuori script.fn_colonne_fuori_confronto. Vale per ogni strada, anche per i verbi SECURITY DEFINER. Codici: E_EMAIL_LOG_IMMUTABILE (i nomi delle colonne nel contesto), E_EMAIL_LOG_ESITO_CHIUSO, E_EMAIL_LOG_DELETE_VIETATA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
