{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_identita_digitali_guard_revoca.md" %}
# ⚙️ Funzione `trgfn_identita_digitali_guard_revoca`

```sql
CREATE FUNCTION trgfn_identita_digitali_guard_revoca()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: sulla quaterna (credenziale, ruolo anagrafico, tipo, azienda) di
--   una veste revocata non c'e' una veste accesa, nemmeno dal proprietario.
--   E' la coerenza del valore nuovo: fase a10. Che il segno della revoca e
--   la quaterna di una veste revocata si scrivano solo dai verbi lo dice
--   prima, in a05, anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo.
DECLARE
    v_revocata_id  anagrafiche.identita_digitali.id%TYPE;
BEGIN
    IF NEW.attivo
       AND (TG_OP = 'INSERT'
            OR NOT OLD.attivo
            OR (NEW.auth_user_id, NEW.soggetto_ruolo_id, NEW.ruolo_applicativo, NEW.emittente_soggetto_ruolo_id)
               IS DISTINCT FROM (OLD.auth_user_id, OLD.soggetto_ruolo_id, OLD.ruolo_applicativo, OLD.emittente_soggetto_ruolo_id))
    THEN
        IF num_nulls(NEW.revocata_at) = 0 THEN
            v_revocata_id := NEW.id;
        ELSE
            SELECT idg.id
              INTO v_revocata_id
              FROM anagrafiche.identita_digitali idg
             WHERE idg.auth_user_id      = NEW.auth_user_id
               AND idg.soggetto_ruolo_id = NEW.soggetto_ruolo_id
               AND idg.ruolo_applicativo = NEW.ruolo_applicativo
               AND idg.emittente_soggetto_ruolo_id IS NOT DISTINCT FROM NEW.emittente_soggetto_ruolo_id
               AND idg.id IS DISTINCT FROM NEW.id
               AND idg.revocata_at IS NOT NULL
             ORDER BY idg.id
             LIMIT 1;
        END IF;
        IF v_revocata_id IS NOT NULL THEN
            PERFORM script.fn_log_and_raise_error(
                'database', TG_NAME, 'E_VESTE_REVOCATA',
                jsonb_build_object('table', TG_TABLE_NAME, 'operazione', TG_OP,
                                   'identita_id', NEW.id,
                                   'identita_revocata_id', v_revocata_id,
                                   'ruolo_applicativo', NEW.ruolo_applicativo),
                NULL::uuid, NEW.ruolo_applicativo::text);
        END IF;
    END IF;
    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca()
IS 'Guard BEFORE INSERT/UPDATE di anagrafiche.identita_digitali, fase a10: sulla quaterna (credenziale, ruolo anagrafico, tipo, azienda) di una veste revocata non c''e'' una veste accesa. Rifiuta l''accensione della riga revocata, l''INSERT di una riga accesa e la riaccensione di un''altra riga della quaterna, anche al proprietario -> E_VESTE_REVOCATA. L''azienda conta come valore anche quando e'' vuota (IS NOT DISTINCT FROM): una revoca su un''azienda non ferma la veste dello stesso soggetto su un''altra. Rilegge la tabella solo per le altre righe della quaterna, che hanno la stessa azienda della riga scritta. Che il segno della revoca e la quaterna di una veste revocata si scrivano solo dai verbi lo dice prima, in a05, anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
