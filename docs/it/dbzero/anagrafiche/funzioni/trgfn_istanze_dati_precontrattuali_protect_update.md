{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_istanze_dati_precontrattuali_protect_update.md" %}
# ⚙️ Funzione `trgfn_istanze_dati_precontrattuali_protect_update`

```sql
CREATE FUNCTION trgfn_istanze_dati_precontrattuali_protect_update()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_da       text;   -- CONTRATTO o OFFERTA: un esito, non una colonna
    v_doc      text;   -- la parola per l'operatore
    v_campo    text;   -- un nome di colonna letto da to_jsonb, non una colonna
    v_istanza  anagrafiche.istanze_utilities.codice%TYPE;
BEGIN
    v_da := anagrafiche.fn_dati_precontrattuali_nominati_da(OLD.id);
    IF v_da IS NULL THEN
        RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
    END IF;

    -- Un UPDATE che non cambia niente di dominio passa: il blocco
    -- giudica i valori, non la menzione. Audit e tx_id li scrivono
    -- trigger che vengono dopo; le generate sono vuote in NEW. Fuori
    -- dal confronto le une e le altre (script.fn_colonne_fuori_confronto).
    IF TG_OP = 'UPDATE' THEN
        SELECT n.key
          INTO v_campo
          FROM jsonb_each(to_jsonb(NEW)) n
          JOIN jsonb_each(to_jsonb(OLD)) o ON o.key = n.key
         WHERE n.value IS DISTINCT FROM o.value
           AND NOT (n.key = ANY (script.fn_colonne_fuori_confronto(TG_RELID)))
         ORDER BY n.key
         LIMIT 1;

        IF v_campo IS NULL THEN
            RETURN NEW;
        END IF;

        -- La porta di manutenzione, solo per l'UPDATE: la DELETE la
        -- ferma comunque la FK RESTRICT del documento.
        IF script.fn_porta_manutenzione_aperta(
               'zeroerp.allow_dati_precontrattuali_override', TG_RELID, TG_OP,
               OLD.id::text) THEN
            RETURN NEW;
        END IF;
    END IF;

    SELECT iu.codice
      INTO v_istanza
      FROM anagrafiche.istanze_utilities iu
     WHERE iu.id = OLD.istanza_utility_id;

    v_doc := CASE v_da WHEN 'CONTRATTO' THEN 'un contratto' ELSE 'un''offerta' END;

    IF TG_OP = 'DELETE' THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update',
            'E_DATI_PRECONTRATTUALI_NOMINATI_DELETE',
            jsonb_build_object(
                'istanza_dati_precontrattuali_id', OLD.id,
                'nominati_da',                     v_da),
            NULL::uuid,
            COALESCE(v_istanza::text, '#' || OLD.istanza_utility_id::text), v_doc);
    END IF;

    PERFORM script.fn_log_and_raise_error(
        'anagrafiche',
        'anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update',
        'E_DATI_PRECONTRATTUALI_NOMINATI',
        jsonb_build_object(
            'campo',                           v_campo,
            'istanza_dati_precontrattuali_id', OLD.id,
            'nominati_da',                     v_da),
        NULL::uuid,
        COALESCE(v_istanza::text, '#' || OLD.istanza_utility_id::text), v_doc);

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update()
IS 'BEFORE UPDATE OR DELETE su anagrafiche.istanze_dati_precontrattuali: una riga nominata da un
contratto o da un''offerta (anagrafiche.fn_dati_precontrattuali_nominati_da) non cambia
(E_DATI_PRECONTRATTUALI_NOMINATI, campo = la prima colonna che cambia) e non si cancella
(E_DATI_PRECONTRATTUALI_NOMINATI_DELETE). Un UPDATE che riscrive gli stessi valori passa. Porta
di manutenzione, solo per l''UPDATE: zeroerp.allow_dati_precontrattuali_override, per la sola
sessione del migratore (script.fn_porta_manutenzione_aperta). La DELETE non ha porta: la ferma
comunque la FK RESTRICT del documento.';
```

</div>

---
{% include-markdown "signature-core.md" %}
