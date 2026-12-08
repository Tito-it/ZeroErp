{% include-markdown "it/dbzero/script/manual/fn_storia_datata_chiusura.md" %}
# ⚙️ Funzione `fn_storia_datata_chiusura`

```sql
CREATE FUNCTION fn_storia_datata_chiusura(p_valido_dal date, p_valido_al date, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_storia_datata_chiusura(p_valido_dal date, p_valido_al date, p_oggi date)
 RETURNS TABLE(chiudibile boolean, data_min_chiusura date, data_default_chiusura date)
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    -- Senza inizio la riga vale «da sempre». Una fine gia' passata
    -- ferma la riga; altrimenti la fine va da ieri in avanti, e non
    -- prima dell'inizio. Sulla riga ferma non c'e' data.
    SELECT s.chiudibile,
           CASE WHEN s.chiudibile THEN GREATEST(s.dal, p_oggi - 1) END,
           CASE WHEN s.chiudibile THEN GREATEST(s.dal, p_oggi) END
      FROM (SELECT COALESCE(p_valido_dal, '-infinity'::date)          AS dal,
                   (p_valido_al IS NULL OR p_valido_al >= p_oggi) AS chiudibile) s;
$function$

COMMENT ON FUNCTION script.fn_storia_datata_chiusura(p_valido_dal date, p_valido_al date, p_oggi date)
IS 'La chiusura di una riga che vale per i suoi giorni (un legame di distinta, una mappatura o una conversione di unita''), in una sede sola. Dalle date della riga contro il giorno (script.fn_data_operativa, passato da chi chiama): chiudibile se la fine e'' vuota o non ancora passata; una fine passata ferma la riga. Sulla riga chiudibile, la fine minima e'' ieri, o l''inizio se viene dopo (prima toglierebbe giorni gia'' passati); la fine proposta e'' oggi, o l''inizio se viene dopo. Senza inizio la riga vale da sempre. Sulla riga ferma le due date sono vuote. La leggono i guard delle due storie (catalogo.trgfn_articoli_componenti_guard_legame_chiuso e catalogo.trgfn_articoli_componenti_guard_chiusura; catalogo.trgfn_uom_guard_storia e catalogo.trgfn_uom_guard_chiusura), la capability delle conversioni (catalogo.fn_uom_conversione_capability) e la vista di dettaglio della distinta (catalogo.vw_articoli_componenti_dettaglio): il form propone cio'' che il guard accetta. La cancellazione non e'' qui: ha una regola per tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
