{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_psp_guard_enti_incasso_attivi.md" %}
# ⚙️ Funzione `trgfn_psp_guard_enti_incasso_attivi`

```sql
CREATE FUNCTION trgfn_psp_guard_enti_incasso_attivi()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_psp_guard_enti_incasso_attivi()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_quanti  bigint;  -- un conteggio (count(*)): nessuna colonna dietro
    v_visibili bigint;  -- come sopra, i canali nel perimetro di chi agisce
    v_motivo  jsonb;   -- un motivo: nessuna colonna
BEGIN
    -- =========================================================
    -- Scopo: un PSP con canali d'incasso in uso (accesi e non
    --   ritirati) non si spegne.
    --   Montata BEFORE UPDATE OF attivo, WHEN acceso -> spento.
    --
    -- Il legame e' il ruolo: pagamenti.enti_incasso.soggetto_ruolo_id
    --   e' il ruolo del PSP (anagrafiche.psp.soggetto_ruolo_id, che
    --   non si cambia). Ogni canale che nomina un ruolo PSP e' un
    --   canale di quel PSP: non si filtra il tipo.
    --
    -- ⚠️ SECURITY DEFINER: i canali hanno la row level security, e
    --   da invocante quelli di un'altra azienda non si vedrebbero.
    -- =========================================================
    SELECT count(*),
           count(*) FILTER (WHERE script.fn_scope_ef_via(
                       script.fn_utente_di_sessione('anagrafiche.trgfn_psp_guard_enti_incasso_attivi'),
                       'soggetto_ruolo', e.emittente_soggetto_ruolo_id))
      INTO v_quanti, v_visibili
      FROM pagamenti.enti_incasso e
     WHERE e.soggetto_ruolo_id = NEW.soggetto_ruolo_id
       AND e.attivo IS TRUE
       AND NOT script.fn_e_obsoleto(e.obsoleto_dal);

    IF v_quanti > 0 THEN
        v_motivo := jsonb_build_object(
            'codice',    'E_PSP_ENTI_INCASSO_ATTIVI',
            'dettaglio', jsonb_build_object(
                'campo', 'attivo',
                'psp_id', NEW.id,
                'soggetto_ruolo_id', NEW.soggetto_ruolo_id,
                'enti_attivi', v_quanti),
            'valori',    jsonb_build_array(NEW.codice));
        -- Nessun canale che chi agisce veda: la sede unica.
        IF v_visibili = 0 THEN
            v_motivo := script.fn_motivo_fuori_perimetro(v_motivo);
        END IF;
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'database',
            'anagrafiche.trgfn_psp_guard_enti_incasso_attivi',
            jsonb_build_array(v_motivo),
            'attivo',
            NULL::uuid,
            jsonb_build_object('bersaglio', jsonb_build_array(
                jsonb_build_object('tipo', 'PSP', 'id', NEW.id::text))));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_psp_guard_enti_incasso_attivi()
IS 'Guard BEFORE UPDATE OF attivo di anagrafiche.psp: un PSP con canali d''incasso in uso, accesi e non ritirati (pagamenti.enti_incasso che nominano il suo ruolo), non si spegne, E_PSP_ENTI_INCASSO_ATTIVI. Se nessuno di quei canali è nel perimetro di chi agisce, il motivo passa da script.fn_motivo_fuori_perimetro, e un operatore legge E_MODIFICA_RISERVATA_AMMINISTRATORE. Prima i canali si ritirano, o si spengono se non hanno distinte. SECURITY DEFINER: i canali sono sotto row level security, e il guard li conta tutti, di ogni azienda. Il verso opposto, il canale in uso che vuole il PSP acceso, lo tiene pagamenti.trgfn_enti_incasso_guard_psp. Il rifiuto porta come bersaglio il PSP: e'' l''oggetto che chi agisce sta modificando, mai quello di un''altra azienda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
