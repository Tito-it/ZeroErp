{% include-markdown "it/dbzero/script/manual/trgfn_componenti_guard_obbligatorio.md" %}
# ⚙️ Funzione `trgfn_componenti_guard_obbligatorio`

```sql
CREATE FUNCTION trgfn_componenti_guard_obbligatorio()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_componenti_guard_obbligatorio()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_obbligatorio catalogo.articoli_componenti.obbligatorio%TYPE;
    v_codice_comp  catalogo.articoli.codice%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   BEFORE DELETE OR UPDATE OF attivo sui componenti dei kit:
    --   un componente obbligatorio fa sempre parte del documento,
    --   quindi non si spegne e non si cancella da solo. Per
    --   escluderlo si cambia la distinta in catalogo.
    --
    --   TG_ARGV[0]: il documento (script.fn_get_testata_id_di_riga)
    --   TG_ARGV[1]: la colonna FK verso la riga del documento
    -- =========================================================
    IF TG_NARGS <> 2 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
            jsonb_build_object('tabella', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'tg_argv', TG_ARGV),
            NULL::uuid,
            TG_NAME::text);
    END IF;

    -- Interessa solo un componente acceso che esce dal documento.
    IF NOT OLD.attivo THEN
        RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF NEW.attivo THEN
            RETURN NEW;
        END IF;
    -- La riga non c'e' piu': e' la cascata dalla riga, e si passa.
    ELSIF script.fn_get_testata_id_di_riga(
              TG_ARGV[0], (to_jsonb(OLD) ->> TG_ARGV[1])::bigint) IS NULL THEN
        RETURN OLD;
    END IF;

    SELECT ac.obbligatorio, a.codice
      INTO v_obbligatorio, v_codice_comp
      FROM catalogo.articoli_componenti ac
      JOIN catalogo.articoli a ON a.id = ac.componente_id
     WHERE ac.id = OLD.articolo_componente_id;

    IF v_obbligatorio THEN
        PERFORM script.fn_log_and_raise_error(
            'script', TG_NAME, 'E_DOC_COMPONENTE_OBBLIGATORIO',
            jsonb_build_object(
                'articolo_componente_id', OLD.articolo_componente_id,
                'componente_id',          OLD.componente_id,
                'operazione',             TG_OP
            ),
            NULL::uuid,
            COALESCE(v_codice_comp, OLD.componente_id::text)
        );
    END IF;

    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$function$

COMMENT ON FUNCTION script.trgfn_componenti_guard_obbligatorio()
IS 'Guard BEFORE DELETE OR UPDATE OF attivo sui componenti dei kit (preventivi, ordini, DDT, contratti, eccezioni d''offerta): un componente acceso che la distinta dice obbligatorio non si spegne e non si cancella da solo. Passa la cascata dalla riga del documento: la riga non esiste più (script.fn_get_testata_id_di_riga dà NULL). TG_ARGV[0] = documento, TG_ARGV[1] = colonna FK verso la riga; un montaggio con un altro numero di argomenti solleva E_TRIGGER_ARGOMENTI_INVALIDI. Solleva E_DOC_COMPONENTE_OBBLIGATORIO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
