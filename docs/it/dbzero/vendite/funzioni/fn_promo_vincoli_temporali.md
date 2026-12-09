{% include-markdown "it/dbzero/vendite/manual/fn_promo_vincoli_temporali.md" %}
# ⚙️ Funzione `fn_promo_vincoli_temporali`

```sql
CREATE FUNCTION fn_promo_vincoli_temporali(p_valido_dal date, p_valido_al date, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_promo_vincoli_temporali(p_valido_dal date, p_valido_al date, p_oggi date)
 RETURNS TABLE(stato_temporale text, colonne_ferme text[], min_valido_dal date, min_valido_al date)
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    -- Lo stato lo dicono le date contro il giorno: senza date e' una
    -- promo che nasce, cioe' FUTURA. Le date minime valgono per una
    -- data che si puo' ancora scrivere: l'inizio dopo oggi, la fine
    -- non prima di oggi; su una colonna ferma non c'e' minimo.
    SELECT s.stato,
           CASE s.stato
               WHEN 'FUTURA'   THEN ARRAY[]::text[]
               WHEN 'INIZIATA' THEN ARRAY['codice', 'articolo_id', 'uom_id', 'tipo_variazione',
                                          'valore_variazione', 'valido_dal', 'attivo']::text[]
               ELSE                 ARRAY['codice', 'descrizione', 'articolo_id', 'uom_id',
                                          'tipo_variazione', 'valore_variazione', 'valido_dal',
                                          'valido_al', 'attivo', 'meta']::text[]
           END,
           CASE WHEN s.stato = 'FUTURA' THEN p_oggi + 1 END,
           CASE WHEN s.stato <> 'SCADUTA' THEN p_oggi END
      FROM (SELECT CASE
                       WHEN p_valido_dal IS NULL OR p_oggi < p_valido_dal THEN 'FUTURA'
                       WHEN p_valido_al < p_oggi                          THEN 'SCADUTA'
                       ELSE                                                    'INIZIATA'
                   END AS stato) s;
$function$

COMMENT ON FUNCTION vendite.fn_promo_vincoli_temporali(p_valido_dal date, p_valido_al date, p_oggi date)
IS 'La regola del tempo di una promo articolo, in una sede sola. Dalle date della promo contro il giorno (script.fn_data_operativa, passato da chi chiama) rende lo stato temporale: FUTURA prima dell''inizio, o senza date (la promo che nasce); SCADUTA dopo la fine; INIZIATA in mezzo. Con lo stato, le colonne che non cambiano piu'' (FUTURA nessuna; INIZIATA tutte tranne descrizione, fine e meta; SCADUTA ogni colonna di dominio) e le date minime di una data che si puo'' ancora scrivere: l''inizio dal giorno dopo, la fine dal giorno stesso; vuote sulla colonna ferma. La leggono il guard dei campi fermi (vendite.trgfn_promo_articoli_guard_campi_fermi), quello delle date nel passato (vendite.trgfn_promo_articoli_guard_data_driven) e la capability del form (script.fn_capability_promo_articolo): il form propone cio'' che il guard accetta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
