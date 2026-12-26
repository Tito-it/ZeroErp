{% include-markdown "it/dbzero/vendite/manual/fn_cleanup_fatture_by_ids.md" %}
# ⚙️ Funzione `fn_cleanup_fatture_by_ids`

```sql
CREATE FUNCTION fn_cleanup_fatture_by_ids(p_fatture_ids bigint[], p_lock_batch_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_cleanup_fatture_by_ids(p_fatture_ids bigint[], p_lock_batch_id uuid)
 RETURNS TABLE(deleted_fatture integer, deleted_righe integer, updated_attivita integer, riemesse_attivita integer)
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_deleted_fatture   integer := 0;
  v_deleted_righe     integer := 0;
  v_updated_attivita  integer := 0;
  v_riemesse_attivita integer := 0;
BEGIN
  -- =========================================================
  -- Scopo:
  --   Pulizia centralizzata delle fatture: le svuota col
  --   nucleo comune, poi cancella il legame col lotto e la
  --   testata.
  --
  -- Regole:
  --   - lo svuotamento e il ripristino di cio' che le fatture
  --     avevano consumato sono di
  --     vendite.fn_svuota_fatture_by_ids, con la regola
  --     PULIZIA: guard dei legami, ordine dei passi e porta
  --     del reset stanno li';
  --   - i chiamanti sono tre, e la correttezza di ognuno
  --     dipende dal fatto che facciano la stessa cosa: per
  --     questo il lavoro vive qui e nel nucleo, non in loro.
  -- =========================================================
  -- L'uscita anticipata vale solo se non c'e' niente da fare: ne'
  -- fatture, ne' un giro da liberare.
  p_fatture_ids := COALESCE(p_fatture_ids, ARRAY[]::bigint[]);
  IF array_length(p_fatture_ids, 1) IS NULL AND p_lock_batch_id IS NULL THEN
    RETURN QUERY SELECT 0, 0, 0, 0;
    RETURN;
  END IF;

  -- Il reset PER-FATTURA passa p_lock_batch_id NULL: nessun giro
  -- da liberare per intero (C-22).
  SELECT s.deleted_righe, s.updated_attivita, s.riemesse_attivita
    INTO v_deleted_righe, v_updated_attivita, v_riemesse_attivita
    FROM vendite.fn_svuota_fatture_by_ids(
             p_fatture_ids,
             CASE WHEN p_lock_batch_id IS NULL THEN ARRAY[]::uuid[]
                  ELSE ARRAY[p_lock_batch_id] END,
             'PULIZIA') AS s;

  -- La porta del reset per le due cancellazioni della pulizia: il
  -- nucleo l'ha spenta uscendo.
  PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', 'on', true);

  DELETE FROM vendite.fatturazione_lotti_fatture
   WHERE fattura_id = ANY(p_fatture_ids);

  DELETE FROM vendite.fatture
   WHERE id = ANY(p_fatture_ids);
  GET DIAGNOSTICS v_deleted_fatture = ROW_COUNT;

  -- La porta si richiude: dopo la pulizia nessuna scrittura la attraversa.
  PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

  RETURN QUERY
  SELECT v_deleted_fatture, v_deleted_righe, v_updated_attivita, v_riemesse_attivita;
END;
$function$

COMMENT ON FUNCTION vendite.fn_cleanup_fatture_by_ids(p_fatture_ids bigint[], p_lock_batch_id uuid)
IS 'Pulizia centralizzata delle fatture: le svuota e ripristina per intero cio'' che avevano consumato, poi le cancella. Lo svuotamento e'' del nucleo comune vendite.fn_svuota_fatture_by_ids, chiamato con la regola PULIZIA: storno dell''arrotondamento, reset dei fondi, liberazione delle attivita'' fatturabili e ritorno in coda delle attivita'' di commessa, cancellazione di note, riepiloghi IVA, righe e diario, nell''ordine che il nucleo tiene (il ripristino prima di ogni cancellazione). Qui restano le due cancellazioni della sola pulizia: il legame col lotto e la testata, coi satelliti che la seguono in cascata. I chiamanti sono tre (fn_annulla_lotto_da_draft, fn_elimina_fattura_da_lotto, fn_riporta_lotto_a_draft) e la correttezza di ognuno dipende dal fatto che facciano la stessa cosa: per questo il lavoro vive qui. p_lock_batch_id e'' il marchio del giro da liberare per intero: il reset di un lotto lo passa, il reset di una fattura sola passa NULL. Guard fail-loud, nel nucleo: una riga gia'' rettificata (E_FATTURE_RIGHE_RETTIFICATE), una fattura che ha consumato plafond (E_FATTURE_PLAFOND_CONSUMATO) o che ha un altro legame che la pulizia non toglie (E_FATTURE_LEGAMI_FERMANO: incasso, distinta, riporto, atto di fondo dato a un''altra fattura, consumo, e sulla fattura numerata numero, PDF e tentativo SDI) non si cancella; la fattura numerata la ferma comunque vendite.trgfn_fatture_guard_numero_fiscale. La porta del reset (zeroerp.maintenance_reset_lotto_draft) e'' accesa solo mentre nucleo e pulizia lavorano. Riservata al proprietario (EXECUTE revocato all''app): la chiamano i verbi SECURITY DEFINER, che rimettono il perimetro su lotto e fatture e il permesso.';
```

</div>

---
{% include-markdown "signature-core.md" %}
