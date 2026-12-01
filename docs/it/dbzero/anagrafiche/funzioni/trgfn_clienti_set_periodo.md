{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_clienti_set_periodo.md" %}
# ⚙️ Funzione `trgfn_clienti_set_periodo`

```sql
CREATE FUNCTION trgfn_clienti_set_periodo()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_clienti_set_periodo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_codice_stato config.stati_cliente.codice_interno%TYPE;
BEGIN
    -- Scopo: deriva il periodo dalle due date. La chiusura e'
    --   l'ultimo giorno di fornitura, ed e' compresa; senza
    --   chiusura il periodo e' aperto.
    SELECT sc.codice_interno
      INTO v_codice_stato
      FROM config.stati_cliente sc
     WHERE sc.id = NEW.stato_cliente_id;

    -- Annullato: nessuna data, nessun periodo.
    IF v_codice_stato = 'AN' THEN
        NEW.data_attivazione := NULL;
        NEW.data_chiusura    := NULL;
        NEW.periodo          := NULL;
        RETURN NEW;
    END IF;

    IF NEW.data_attivazione IS NULL THEN
        NEW.periodo := NULL;
    ELSIF NEW.data_chiusura IS NULL THEN
        NEW.periodo := daterange(NEW.data_attivazione, 'infinity'::date, '[)');
    ELSE
        NEW.periodo := daterange(NEW.data_attivazione, NEW.data_chiusura, '[]');
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_clienti_set_periodo()
IS 'Trigger BEFORE INSERT OR UPDATE su anagrafiche.clienti: deriva periodo =
[data_attivazione, data_chiusura], la chiusura compresa (e'' l''ultimo giorno di fornitura;
in forma canonica [data_attivazione, data_chiusura + 1)). Senza chiusura il periodo e'' aperto,
senza attivazione NULL; lo stato AN azzera date e periodo. Il periodo e'' la misura di «cliente
attivo» del modello: ex_clienti_no_overlap_stesso_pdp, anagrafiche.fn_clienti_stessa_chiave,
anagrafiche.fn_check_pdp_occupato. I controlli sulle date stanno in
anagrafiche.trgfn_clienti_guard_stato_date.';
```

</div>

---
{% include-markdown "signature-core.md" %}
