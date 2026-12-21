{% include-markdown "it/dbzero/script/manual/fn_guard_soggetto_ruolo.md" %}
# ⚙️ Funzione `fn_guard_soggetto_ruolo`

```sql
CREATE FUNCTION fn_guard_soggetto_ruolo(p_soggetto_id uuid, p_soggetto_ruolo_id bigint, p_cd_int_ruolo character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_guard_soggetto_ruolo(p_soggetto_id uuid, p_soggetto_ruolo_id bigint, p_cd_int_ruolo character varying)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_tipo_ruolo_id config.tipi_ruoli.id%TYPE;
BEGIN
    -- Scopo: la riga di anagrafiche.soggetti_ruoli p_soggetto_ruolo_id e'
    --   del ruolo atteso e, se il chiamante lo passa, del soggetto atteso.
    -- Se torna, restituisce l'id ricevuto; altrimenti solleva.

    -- 1) Il ruolo atteso esiste.
    SELECT r.id
      INTO v_tipo_ruolo_id
      FROM config.tipi_ruoli r
     WHERE r.codice_interno = p_cd_int_ruolo;

    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_guard_soggetto_ruolo',
            'E_COD_INT_RUOLO',
            jsonb_build_object('codice_interno', p_cd_int_ruolo),
            NULL::uuid,
            coalesce(p_cd_int_ruolo::text, 'NULL')
        );
    END IF;

    -- 2) La riga c'e', del ruolo e del soggetto attesi. Un id assente o non
    --    positivo non trova niente, ed e' lo stesso rifiuto.
    IF NOT EXISTS (
        SELECT 1
          FROM anagrafiche.soggetti_ruoli sr
         WHERE sr.id            = p_soggetto_ruolo_id
           AND sr.tipo_ruolo_id = v_tipo_ruolo_id
           AND (p_soggetto_id IS NULL OR sr.soggetto_id = p_soggetto_id)
    ) THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'script.fn_guard_soggetto_ruolo',
            'E_SOGGETTI_RUOLI',
            jsonb_build_object(
                'soggetto_ruolo_id', p_soggetto_ruolo_id,
                'soggetto_id',       p_soggetto_id,
                'ruolo_id',          v_tipo_ruolo_id,
                'codice_interno',    p_cd_int_ruolo
            ),
            NULL::uuid,
            coalesce(p_soggetto_ruolo_id::text, 'NULL'),
            coalesce(p_soggetto_id::text, 'NULL'),
            v_tipo_ruolo_id::text
        );
    END IF;

    RETURN p_soggetto_ruolo_id;
END;
$function$

COMMENT ON FUNCTION script.fn_guard_soggetto_ruolo(p_soggetto_id uuid, p_soggetto_ruolo_id bigint, p_cd_int_ruolo character varying)
IS 'Verifica che p_soggetto_ruolo_id sia una riga di anagrafiche.soggetti_ruoli del ruolo atteso (p_cd_int_ruolo, il codice_interno di config.tipi_ruoli) e, se p_soggetto_id e'' valorizzato, di quel soggetto. Se torna restituisce p_soggetto_ruolo_id, e non scrive niente. Un codice di ruolo che il catalogo non ha solleva E_COD_INT_RUOLO; un id assente, inesistente, di un altro ruolo o di un altro soggetto solleva E_SOGGETTI_RUOLI. La chiamano i trigger delle tabelle di ruolo di anagrafiche.';
```

</div>

---
{% include-markdown "signature-core.md" %}
