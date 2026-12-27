{% include-markdown "it/dbzero/script/manual/trgfn_doc_guard_listino_con_righe.md" %}
# ⚙️ Funzione `trgfn_doc_guard_listino_con_righe`

```sql
CREATE FUNCTION trgfn_doc_guard_listino_con_righe()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_doc_guard_listino_con_righe()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$

-- Scopo: il listino di un contratto o di un'offerta non cambia
--   sotto righe gia' caricate, e non si toglie sotto eccezioni
--   OVERRIDE/ESCLUSIONE (R-DB-4 e D-11 di
--   brief-db-testata-dopo-emissione): solleva il primo motivo di
--   script.fn_check_listino_cambiabile, col campo listino_id. Il
--   predicato sta nella check: qui si solleva soltanto
--   (linee-guida-sql §12.5.2).
-- Uso:   BEFORE UPDATE WHEN il listino cambia, fascia _a10_, su
--        vendite.contratti e vendite.offerte_commerciali. Il nome
--        (guard_listino_con_righe) lo fa parlare prima di
--        guard_listino_documento: se il listino non si puo'
--        cambiare, non serve dire se quello nuovo era buono. Fuori
--        bozza parla prima il lock di testata (_a05_).
-- TG_ARGV[0]: documento (CONTRATTO | OFFERTA_COMMERCIALE), che decide le righe.
DECLARE
    -- Tipo nudo DICHIARATO: un selettore del trigger, nessuna colonna.
    v_documento text := TG_ARGV[0];
    v_motivi    jsonb;
BEGIN
    v_motivi := script.fn_check_listino_cambiabile(
        v_documento, NEW.id, OLD.listino_id, NEW.listino_id);

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', TG_NAME::text,
        v_motivi,
        v_motivi -> 0 -> 'dettaglio' ->> 'campo',
        NULL::uuid,
        jsonb_build_object('documento', v_documento,
                           'documento_id', NEW.id,
                           'listino_da', OLD.listino_id,
                           'listino_a', NEW.listino_id));

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_doc_guard_listino_con_righe()
IS 'Guard generico di vendite.contratti e vendite.offerte_commerciali: il listino di un documento con righe non si cambia ne'' si toglie liberamente. Solleva il primo motivo di script.fn_check_listino_cambiabile: E_DOC_LISTINO_CAMBIO_CON_RIGHE (un listino nuovo sotto righe gia'' caricate) o E_DOC_LISTINO_RIMOZIONE_CON_ECCEZIONI (il listino tolto sotto righe OVERRIDE, ESCLUSIONE o ADESIONE), col campo listino_id. TG_ARGV[0] = documento (CONTRATTO | OFFERTA_COMMERCIALE). Montato BEFORE UPDATE quando listino_id cambia, prima del guard sulla validita'' del listino nuovo (script.trgfn_doc_guard_listino_documento); fuori bozza parla prima il lock della testata, che il listino lo ferma comunque.';
```

</div>

---
{% include-markdown "signature-core.md" %}
