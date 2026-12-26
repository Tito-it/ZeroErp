{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_guard_obbligatori_ruoli.md" %}
# ⚙️ Funzione `trgfn_soggetti_guard_obbligatori_ruoli`

```sql
CREATE FUNCTION trgfn_soggetti_guard_obbligatori_ruoli()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_guard_obbligatori_ruoli()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ruolo_id anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    FOR v_ruolo_id IN
        SELECT sr.id
          FROM anagrafiche.soggetti_ruoli sr
         WHERE sr.soggetto_id = NEW.id
           AND script.fn_ruolo_visibile_a_chi_agisce(sr.id)
         ORDER BY sr.id
    LOOP
        PERFORM anagrafiche.fn_guard_indirizzi_obbligatori_ruolo(v_ruolo_id, NULL::uuid);
    END LOOP;

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_guard_obbligatori_ruoli()
IS 'Constraint trigger DEFERRABLE su anagrafiche.soggetti, AFTER UPDATE quando cambia la natura (tipo_soggetto_dettaglio_id): ogni ruolo del soggetto che chi agisce vede (script.fn_ruolo_visibile_a_chi_agisce; senza una veste in sessione, ogni ruolo) deve avere, a fine transazione, gli indirizzi obbligatori che il requisito chiede sulla natura nuova. Il requisito del ruolo dipende dalla natura (anagrafiche.fn_indirizzi_obbligatori_ruolo); il controllo e'' anagrafiche.fn_guard_indirizzi_obbligatori_ruolo, ruolo per ruolo in ordine di id (E_INDIRIZZO_OBBLIGATORIO_MANCANTE al primo mancante). Gli indirizzi che la natura nuova vieta li ferma prima anagrafiche.fn_check_cambio_natura_soggetto. Il cliente di un''azienda che chi agisce non vede non ferma il cambio: se un indirizzo gli manca, lo completa chi lo gestisce. Il form chiede gli stessi indirizzi (anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli). SECURITY DEFINER: anagrafiche.indirizzi ha la row security, e senza una veste in sessione i ruoli cliente sembrerebbero senza indirizzi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
