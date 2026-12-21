{% include-markdown "it/dbzero/script/manual/fn_get_or_create_soggetto_ruolo.md" %}
# ⚙️ Funzione `fn_get_or_create_soggetto_ruolo`

```sql
CREATE FUNCTION fn_get_or_create_soggetto_ruolo(p_soggetto_id uuid, p_cd_int_ruolo character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_or_create_soggetto_ruolo(p_soggetto_id uuid, p_cd_int_ruolo character varying)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_tipo_ruolo_id     config.tipi_ruoli.id%TYPE;
    v_soggetti_ruoli_id anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    -- Scopo: l'id del legame (soggetto, ruolo) in anagrafiche.soggetti_ruoli;
    --   se non c'e' lo crea.

    -- 1) Validazione soggetto
    IF p_soggetto_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_get_or_create_soggetto_ruolo',
            'E_SOGGETTO_NULL',
            jsonb_build_object(
                'soggetto_id', p_soggetto_id,
                'codice_interno_ruolo', p_cd_int_ruolo
            ),
            NULL::uuid,
            'NULL',
            coalesce(p_cd_int_ruolo::text, 'NULL')
        );
    END IF;

    -- 2) Risolvo l'ID del ruolo da config.tipi_ruoli
    SELECT r.id
    INTO v_tipo_ruolo_id
    FROM config.tipi_ruoli r
    WHERE r.codice_interno = p_cd_int_ruolo;

    IF v_tipo_ruolo_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_get_or_create_soggetto_ruolo',
            'E_COD_INT_RUOLO',
            jsonb_build_object('codice_interno', p_cd_int_ruolo),
            NULL::uuid,
            coalesce(p_cd_int_ruolo::text, 'NULL')
        );
    END IF;

    -- 3) Cerco se esiste già un legame soggetto↔ruolo
    SELECT sr.id
    INTO v_soggetti_ruoli_id
    FROM anagrafiche.soggetti_ruoli sr
    WHERE sr.soggetto_id = p_soggetto_id
    AND sr.tipo_ruolo_id    = v_tipo_ruolo_id;

    IF v_soggetti_ruoli_id IS NOT NULL THEN
        RETURN v_soggetti_ruoli_id;
    END IF;

    -- 4) Non esiste: provo a crearlo
    BEGIN
        INSERT INTO anagrafiche.soggetti_ruoli (
            soggetto_id,
            tipo_ruolo_id,
            meta
        )
        VALUES (
            p_soggetto_id,
            v_tipo_ruolo_id,
            '{}'::jsonb
        )
        RETURNING id INTO v_soggetti_ruoli_id;

        RETURN v_soggetti_ruoli_id;

    EXCEPTION
        WHEN unique_violation THEN
            -- Qualcun altro ha creato contemporaneamente lo stesso legame:
            -- rileggo e ritorno l'ID esistente.
            SELECT sr.id
            INTO v_soggetti_ruoli_id
            FROM anagrafiche.soggetti_ruoli sr
            WHERE sr.soggetto_id = p_soggetto_id
            AND sr.tipo_ruolo_id    = v_tipo_ruolo_id;

            IF v_soggetti_ruoli_id IS NULL THEN
                -- Caso anomalo: unique_violation ma non trovo il record
                PERFORM script.fn_log_and_raise_error(
                    'database',
                    'script.fn_get_or_create_soggetto_ruolo',
                    'E_SOGGETTI_RUOLI_RACE',
                    jsonb_build_object(
                        'soggetto_id',    p_soggetto_id,
                        'ruolo_id',       v_tipo_ruolo_id,
                        'codice_interno', p_cd_int_ruolo
                    ),
                    NULL::uuid,
                    p_soggetto_id::text,
                    v_tipo_ruolo_id::text,
                    p_cd_int_ruolo::text
                );
            END IF;

            RETURN v_soggetti_ruoli_id;
    END;
END;
$function$

COMMENT ON FUNCTION script.fn_get_or_create_soggetto_ruolo(p_soggetto_id uuid, p_cd_int_ruolo character varying)
IS 'Restituisce l''id in anagrafiche.soggetti_ruoli del legame fra un soggetto e un ruolo (p_cd_int_ruolo, il codice_interno di config.tipi_ruoli): se c''e'' lo riusa, altrimenti lo crea con meta vuoto. Due creazioni insieme si incontrano sulla chiave (soggetto, ruolo): la seconda rilegge il legame della prima. Un soggetto assente solleva E_SOGGETTO_NULL, un codice di ruolo che il catalogo non ha E_COD_INT_RUOLO. La chiamano le funzioni di dominio che creano un ruolo, non i trigger delle tabelle di ruolo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
