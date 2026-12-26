{% include-markdown "it/dbzero/vendite/manual/trgfn_componenti_guard_riga_con_prezzo.md" %}
# ⚙️ Funzione `trgfn_componenti_guard_riga_con_prezzo`

```sql
CREATE FUNCTION trgfn_componenti_guard_riga_con_prezzo()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_componenti_guard_riga_con_prezzo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: un componente di kit esiste solo sotto una riga che porta un prezzo
--   proprio.
--   TG_ARGV[0]: tabella della riga padre (schema della tabella del componente)
--   TG_ARGV[1]: colonna del componente che la punta
DECLARE
    -- L'id della riga padre: le due tabelle padre hanno lo stesso tipo di chiave.
    v_padre_id vendite.contratti_righe.id%TYPE := (to_jsonb(NEW) ->> TG_ARGV[1])::bigint;
    v_tipo     vendite.contratti_righe.tipo_eccezione%TYPE;
BEGIN
    EXECUTE format('SELECT r.tipo_eccezione FROM %I.%I r WHERE r.id = $1',
                   TG_TABLE_SCHEMA, TG_ARGV[0])
       INTO v_tipo
      USING v_padre_id;

    -- Riga padre che non c'e' o che chi scrive non vede: tipo NULL, e parlano la
    -- chiave esterna o la RLS.
    IF vendite.fn_tipo_eccezione_porta_prezzo(v_tipo) IS FALSE THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', TG_NAME::text, 'E_DOC_COMPONENTE_RIGA_SENZA_PREZZO',
            jsonb_build_object(
                'campo',          TG_ARGV[1],
                'tabella',        TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'riga_padre_id',  v_padre_id,
                'tipo_eccezione', v_tipo,
                'componente_id',  NEW.componente_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_componenti_guard_riga_con_prezzo()
IS 'Guard BEFORE INSERT OR UPDATE della colonna che punta la riga padre, fascia _a10_, sui componenti dei kit di contratto e offerta: un componente esiste solo sotto una riga che porta un prezzo proprio (vendite.fn_tipo_eccezione_porta_prezzo). Sotto un''ADESIONE o un''ESCLUSIONE: E_DOC_COMPONENTE_RIGA_SENZA_PREZZO (DATO_ERRATO). Il prezzo del kit e'' la somma dei componenti, e quelle righe un prezzo non lo possono avere (i CHECK chk_contrighe_prezzo_per_tipo_eccezione e chk_offerte_eccezioni_prezzo_per_tipo_eccezione). Il tipo della riga padre e'' immutabile, quindi non si rigiudica quando cambia altro. Parla prima di script.trgfn_componenti_guard_coerenza_bom. Se la riga padre non si vede o non c''e'' non giudica: parlano la RLS o la chiave esterna. TG_ARGV: [0] la tabella della riga padre, [1] la colonna che la punta. Contesto: campo, tabella, riga_padre_id, tipo_eccezione, componente_id. SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
