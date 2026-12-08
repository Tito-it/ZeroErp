{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_identita_digitali_guard_revoca_dal_verbo.md" %}
# ⚙️ Funzione `trgfn_identita_digitali_guard_revoca_dal_verbo`

```sql
CREATE FUNCTION trgfn_identita_digitali_guard_revoca_dal_verbo()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: la revoca dell'amministratore si scrive solo dai verbi.
--   (1) Il segno (revocata_at, revocata_da_user_id) si scrive e si toglie
--       solo dal proprietario della tabella: i verbi
--       anagrafiche.fn_revoca_veste, anagrafiche.fn_togli_revoca_veste e il
--       migrate. Vale anche per il DELETE di una veste revocata.
--   (2) Una veste revocata non cambia credenziale, ruolo anagrafico, tipo o
--       azienda se non dal proprietario.
--   E' una regola di strada: fase a05, prima della chiave inesistente (a09)
--   e dei guard di valore (a10). Che sulla quaterna di una veste revocata
--   non ci sia una veste accesa e' un valore, e lo dice
--   anagrafiche.trgfn_identita_digitali_guard_revoca in a10.
DECLARE
    v_proprietario boolean;  -- risposta di una check, nessuna colonna di cui sia il riflesso
BEGIN
    v_proprietario := script.fn_is_proprietario_tabella(TG_RELID);
    IF v_proprietario THEN
        RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
    END IF;

    IF TG_OP = 'DELETE' THEN
        IF num_nulls(OLD.revocata_at) = 0 THEN
            PERFORM script.fn_log_and_raise_error(
                'database', TG_NAME, 'E_VESTE_REVOCA_SOLO_DAL_VERBO',
                jsonb_build_object('table', TG_TABLE_NAME, 'operazione', TG_OP,
                                   'identita_id', OLD.id),
                NULL::uuid, TG_OP::text);
        END IF;
        RETURN OLD;
    END IF;

    -- (1) Il segno, alla nascita e in modifica.
    IF (TG_OP = 'INSERT'
        AND num_nulls(NEW.revocata_at, NEW.revocata_da_user_id) < 2)
       OR (TG_OP = 'UPDATE'
           AND (NEW.revocata_at, NEW.revocata_da_user_id)
               IS DISTINCT FROM (OLD.revocata_at, OLD.revocata_da_user_id))
    THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME, 'E_VESTE_REVOCA_SOLO_DAL_VERBO',
            jsonb_build_object('table', TG_TABLE_NAME, 'operazione', TG_OP,
                               'identita_id', NEW.id),
            NULL::uuid, TG_OP::text);
    END IF;

    -- (2) La quaterna di una veste revocata.
    IF TG_OP = 'UPDATE'
       AND num_nulls(OLD.revocata_at) = 0
       AND (NEW.auth_user_id, NEW.soggetto_ruolo_id, NEW.ruolo_applicativo, NEW.emittente_soggetto_ruolo_id)
           IS DISTINCT FROM (OLD.auth_user_id, OLD.soggetto_ruolo_id, OLD.ruolo_applicativo, OLD.emittente_soggetto_ruolo_id)
    THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME, 'E_VESTE_REVOCA_SOLO_DAL_VERBO',
            jsonb_build_object('table', TG_TABLE_NAME, 'operazione', TG_OP,
                               'identita_id', NEW.id,
                               'detail', 'cambio di coppia di una veste revocata'),
            NULL::uuid, TG_OP::text);
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo()
IS 'Guard BEFORE INSERT/UPDATE/DELETE di anagrafiche.identita_digitali, fase a05: la revoca dell''amministratore si scrive solo dai verbi. (1) Il segno (revocata_at, revocata_da_user_id) si scrive e si toglie solo dal proprietario della tabella, cioe'' dai verbi anagrafiche.fn_revoca_veste, anagrafiche.fn_togli_revoca_veste e dal migrate; vale anche per il DELETE di una veste revocata. (2) Una veste revocata non cambia credenziale, ruolo anagrafico, tipo o azienda se non dal proprietario. Codice: E_VESTE_REVOCA_SOLO_DAL_VERBO. Regola di strada: parla prima della chiave inesistente e dei guard di valore, fra cui anagrafiche.trgfn_identita_digitali_guard_revoca (nessuna veste accesa sulla quaterna di una revocata). Riconosce il proprietario con script.fn_is_proprietario_tabella, senza GUC. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
