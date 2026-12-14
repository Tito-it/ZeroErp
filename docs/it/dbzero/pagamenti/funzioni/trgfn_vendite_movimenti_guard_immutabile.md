{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_movimenti_guard_immutabile.md" %}
# ⚙️ Funzione `trgfn_vendite_movimenti_guard_immutabile`

```sql
CREATE FUNCTION trgfn_vendite_movimenti_guard_immutabile()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_movimenti_guard_immutabile()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: il movimento di incasso, una volta scritto, non cambia e
--   non si cancella. Un salvataggio identico (tolte le colonne
--   fuori confronto) passa.
-- Uso: BEFORE UPDATE OR DELETE FOR EACH ROW, fase a05.
-- ⛔ Nessuna porta, nemmeno per il proprietario: il rimedio a un
--    movimento sbagliato e' il ripensamento della riga
--    (pagamenti.fn_ripensa_righe), che ne scrive uno nuovo.
DECLARE
    -- NUDO di proposito: un elenco di nomi di colonna, non una colonna.
    v_fuori text[];
BEGIN
    IF TG_OP = 'UPDATE' THEN
        v_fuori := script.fn_colonne_fuori_confronto(TG_RELID);
        IF (to_jsonb(NEW) - v_fuori) IS NOT DISTINCT FROM (to_jsonb(OLD) - v_fuori) THEN
            RETURN NEW;
        END IF;
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'database',
        'pagamenti.trgfn_vendite_movimenti_guard_immutabile',
        'E_MOVIMENTO_IMMUTABILE',
        jsonb_build_object(
            'movimento_id',      OLD.id,
            'contabile_id',      OLD.contabile_id,
            'contabile_riga_id', OLD.contabile_riga_id,
            'operazione',        TG_OP),
        NULL::uuid,
        OLD.id::text);

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_movimenti_guard_immutabile()
IS 'Guard del movimento di incasso (BEFORE UPDATE OR DELETE, fase a05): una volta scritto il movimento non cambia e non si cancella, per nessuno, proprietario compreso. Un UPDATE che, tolte le colonne di script.fn_colonne_fuori_confronto, lascia la riga identica passa; ogni altra modifica e ogni DELETE sollevano E_MOVIMENTO_IMMUTABILE. Il rimedio a un movimento sbagliato e'' il ripensamento della riga contabile (pagamenti.fn_ripensa_righe), che scrive movimenti nuovi di segno opposto e lascia il registro com''e''.';
```

</div>

---
{% include-markdown "signature-core.md" %}
