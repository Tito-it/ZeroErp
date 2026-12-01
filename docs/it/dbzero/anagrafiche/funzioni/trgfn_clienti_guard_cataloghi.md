# ⚙️ Funzione `trgfn_clienti_guard_cataloghi`

```sql
CREATE FUNCTION trgfn_clienti_guard_cataloghi()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_clienti_guard_cataloghi()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il tipo di garanzia, il termine e la modalita' di
    --   pagamento e lo stato del cliente nominano righe che
    --   esistono. Lo dice un codice di catalogo, prima della
    --   FK (23503).
    --
    -- Regole:
    --   - su UPDATE si giudica solo la colonna che cambia;
    --   - NULL passa (nessun tipo, nessun termine, nessuna
    --     modalita', nessuno stato);
    --   - spento o ritirato: lo dicono i require della FK;
    --     il percorso fra gli stati lo dice
    --     trgfn_clienti_guard_stato_date.
    -- =========================================================

    -- 1) Il tipo di garanzia: codice_interno di config.tipi_garanzia.
    IF NEW.garanzia_tipo IS NOT NULL
       AND (TG_OP = 'INSERT' OR NEW.garanzia_tipo IS DISTINCT FROM OLD.garanzia_tipo)
       AND NOT EXISTS (SELECT 1
                         FROM config.tipi_garanzia t
                        WHERE t.codice_interno = NEW.garanzia_tipo) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.trgfn_clienti_guard_cataloghi',
            'E_CLIENTE_GARANZIA_TIPO_INESISTENTE',
            jsonb_build_object(
                'campo',      'garanzia_tipo',
                'cliente_id', NEW.id,
                'valore',     NEW.garanzia_tipo),
            NULL::uuid,
            NEW.garanzia_tipo);
    END IF;

    -- 2) Il termine di pagamento.
    IF NEW.termine_pagamento_id IS NOT NULL
       AND (TG_OP = 'INSERT' OR NEW.termine_pagamento_id IS DISTINCT FROM OLD.termine_pagamento_id)
       AND NOT EXISTS (SELECT 1
                         FROM config.termini_pagamento t
                        WHERE t.id = NEW.termine_pagamento_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.trgfn_clienti_guard_cataloghi',
            'E_PADRE_INESISTENTE',
            jsonb_build_object(
                'parent_table', 'config.termini_pagamento',
                'child_table',  'anagrafiche.clienti',
                'ref_col',      'id',
                'ref_val',      NEW.termine_pagamento_id,
                'campo',        'termine_pagamento_id'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 3) La modalita' di pagamento.
    IF NEW.modalita_pagamento_id IS NOT NULL
       AND (TG_OP = 'INSERT' OR NEW.modalita_pagamento_id IS DISTINCT FROM OLD.modalita_pagamento_id)
       AND NOT EXISTS (SELECT 1
                         FROM config.modalita_pagamento m
                        WHERE m.id = NEW.modalita_pagamento_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.trgfn_clienti_guard_cataloghi',
            'E_PADRE_INESISTENTE',
            jsonb_build_object(
                'parent_table', 'config.modalita_pagamento',
                'child_table',  'anagrafiche.clienti',
                'ref_col',      'id',
                'ref_val',      NEW.modalita_pagamento_id,
                'campo',        'modalita_pagamento_id'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    -- 4) Lo stato del cliente.
    IF NEW.stato_cliente_id IS NOT NULL
       AND (TG_OP = 'INSERT' OR NEW.stato_cliente_id IS DISTINCT FROM OLD.stato_cliente_id)
       AND NOT EXISTS (SELECT 1
                         FROM config.stati_cliente s
                        WHERE s.id = NEW.stato_cliente_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'anagrafiche.trgfn_clienti_guard_cataloghi',
            'E_PADRE_INESISTENTE',
            jsonb_build_object(
                'parent_table', 'config.stati_cliente',
                'child_table',  'anagrafiche.clienti',
                'ref_col',      'id',
                'ref_val',      NEW.stato_cliente_id,
                'campo',        'stato_cliente_id'),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_clienti_guard_cataloghi()
IS 'Guard BEFORE INSERT OR UPDATE OF garanzia_tipo, termine_pagamento_id, modalita_pagamento_id, stato_cliente_id di anagrafiche.clienti (trg_clienti_a10_guard_cataloghi_ins_upd): un valore che non riferisce nessuna riga del suo catalogo si rifiuta con un codice di catalogo prima della FK, che risponderebbe 23503. Il tipo di garanzia con E_CLIENTE_GARANZIA_TIPO_INESISTENTE (il codice nel messaggio); il termine e la modalita'' di pagamento e lo stato con E_PADRE_INESISTENTE; sempre col campo. Su UPDATE giudica la sola colonna che cambia; NULL passa. Spento o ritirato lo dicono i require della FK, il percorso fra gli stati trgfn_clienti_guard_stato_date. I cataloghi sono di config, senza row level security: lettura da invocante.';
```

</div>

---
{% include-markdown "signature-core.md" %}
