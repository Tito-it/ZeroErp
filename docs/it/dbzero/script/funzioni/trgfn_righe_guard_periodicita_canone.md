{% include-markdown "it/dbzero/script/manual/trgfn_righe_guard_periodicita_canone.md" %}
# ⚙️ Funzione `trgfn_righe_guard_periodicita_canone`

```sql
CREATE FUNCTION trgfn_righe_guard_periodicita_canone()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_righe_guard_periodicita_canone()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: rifiutare una riga di contratto o di offerta a canone senza
--   periodicita'. Regola completa nell'intestazione del changeSet
--   20261101-05.
-- Uso:   BEFORE INSERT OR UPDATE OF tipo_erogazione, periodicita
--        FOR EACH ROW, fascia _a10_, dopo il default dal listino, su
--        vendite.contratti_righe e vendite.offerte_commerciali_eccezioni.
-- TG_ARGV[0]: colonna del documento padre ('contratto_id',
--   'offerta_id'), solo per il contesto dell'errore.
DECLARE
    v_col_padre text := TG_ARGV[0];
BEGIN
    IF NEW.tipo_erogazione IS DISTINCT FROM 'CANONE'
       OR NEW.periodicita IS NOT NULL THEN
        RETURN NEW;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'vendite',
        TG_NAME::text,
        'E_RIGA_CANONE_SENZA_PERIODICITA',
        jsonb_build_object(
            'campo',          'periodicita',
            'riga_id',        NEW.id,
            v_col_padre,      to_jsonb(NEW) -> v_col_padre,
            'articolo_id',    NEW.articolo_id,
            'tipo_eccezione', NEW.tipo_eccezione),
        NULL::uuid,
        VARIADIC ARRAY[]::text[]);

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_righe_guard_periodicita_canone()
IS 'Guard di vendite.contratti_righe e vendite.offerte_commerciali_eccezioni: una riga a canone dice ogni quanto si addebita. Rifiuto E_RIGA_CANONE_SENZA_PERIODICITA, campo periodicita. ADESIONE e OVERRIDE la ereditano dal listino prima di qui (script.trgfn_righe_default_periodicita_da_listino), l''AGGIUNTA la scrive l''operatore; l''ESCLUSIONE non ha erogazione e non si giudica. Una funzione per le due tabelle gemelle: il passaggio da offerta a contratto copia la periodicita''. TG_ARGV[0] = colonna del documento padre, solo per il contesto. Trigger BEFORE INSERT OR UPDATE OF tipo_erogazione, periodicita, fascia a10, dopo il default: parla prima dei CHECK chk_contrighe_canone_periodicita e chk_offerte_eccezioni_canone_periodicita, che restano la rete.';
```

</div>

---
{% include-markdown "signature-core.md" %}
