{% include-markdown "it/dbzero/script/manual/trgfn_righe_guard_esclusione_senza_dati.md" %}
# ⚙️ Funzione `trgfn_righe_guard_esclusione_senza_dati`

```sql
CREATE FUNCTION trgfn_righe_guard_esclusione_senza_dati()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_righe_guard_esclusione_senza_dati()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: rifiutare una riga ESCLUSIONE (contratto o offerta) che
--   porta un dato di vendita. L'esclusione dice solo «questo
--   articolo non si vende»: i dieci campi restano vuoti.
-- Uso:   BEFORE INSERT FOR EACH ROW
--        WHEN (NEW.tipo_eccezione = 'ESCLUSIONE'), fascia _a10_,
--        su vendite.contratti_righe e
--        vendite.offerte_commerciali_eccezioni.
-- TG_ARGV[0]: colonna del documento padre ('contratto_id',
--   'offerta_id'), solo per il contesto dell'errore.
-- ⭐ L'elenco e' quello dei CHECK chk_*_esclusione_senza_dati,
--   nello stesso ordine: il primo valorizzato e' il `campo`.
DECLARE
    c_dati CONSTANT text[] := ARRAY[
        'prezzo_unitario', 'quantita', 'qta_operativa',
        'uom_operativa_id', 'factor_to_base', 'tipo_erogazione',
        'fonte_quantita_attesa', 'periodicita',
        'generazione_canone'];
    -- rev 2026-10-29 (20261029-27, G-8): la competenza del canone esce dalla riga.
    v_col_padre text := TG_ARGV[0];
    v_riga      jsonb := to_jsonb(NEW);
    v_valorizzati text[];
BEGIN
    SELECT array_agg(d.col ORDER BY d.pos)
      INTO v_valorizzati
      FROM unnest(c_dati) WITH ORDINALITY AS d(col, pos)
     WHERE jsonb_typeof(v_riga -> d.col) IS DISTINCT FROM 'null'
       AND v_riga ? d.col;

    IF v_valorizzati IS NULL THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'vendite',
        TG_NAME::text,
        'E_RIGA_ESCLUSIONE_CON_DATI',
        jsonb_build_object(
            'campo',       v_valorizzati[1],
            'colonne',     to_jsonb(v_valorizzati),
            'riga_id',     NEW.id,
            v_col_padre,   v_riga -> v_col_padre,
            'articolo_id', NEW.articolo_id),
        NULL::uuid,
        VARIADIC ARRAY[]::text[]);

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_righe_guard_esclusione_senza_dati()
IS 'Guard di vendite.contratti_righe e vendite.offerte_commerciali_eccezioni: una riga ESCLUSIONE dice solo che l''articolo non si vende, e non porta dati di vendita. prezzo_unitario, quantita, qta_operativa, uom_operativa_id, factor_to_base, tipo_erogazione, fonte_quantita_attesa, periodicita e generazione_canone restano vuoti. Rifiuto E_RIGA_ESCLUSIONE_CON_DATI: campo = il primo valorizzato nell''ordine dell''elenco, colonne = tutti i valorizzati. Stesso elenco dei CHECK chk_contrighe_esclusione_senza_dati e chk_offerte_eccezioni_esclusione_senza_dati, che restano la rete. TG_ARGV[0] = colonna del padre, solo per il contesto. Trigger BEFORE INSERT sulle sole ESCLUSIONE, fascia a10: la modifica di un''esclusione e il cambio di tipo li rifiutano altri guard, ciascuno col suo rimedio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
