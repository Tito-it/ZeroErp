{% include-markdown "it/dbzero/magazzino/manual/fn_riapri_blocchi_consumati.md" %}
# ⚙️ Funzione `fn_riapri_blocchi_consumati`

```sql
CREATE FUNCTION fn_riapri_blocchi_consumati(p_movimento_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.fn_riapri_blocchi_consumati(p_movimento_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: rimettere in piedi i blocchi che un'uscita aveva consumato, quando
--   quell'uscita viene stornata.
-- Ritorna: quanti blocchi ha aperto (bigint: e' un conteggio).
-- ⚠️ Non ricorda di essere gia' passata: la chiama lo storno, e un movimento
--   si storna una volta sola (uq_mag_movimenti_storno_di).
DECLARE
    v_aperti bigint;
BEGIN
    IF p_movimento_id IS NULL OR p_movimento_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('magazzino', 'magazzino.fn_riapri_blocchi_consumati',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'movimento obbligatorio e maggiore di zero',
                               'p_movimento_id', p_movimento_id),
            NULL::uuid, 'magazzino.fn_riapri_blocchi_consumati',
            'p_movimento_id (obbligatorio, maggiore di zero)');
    END IF;

    INSERT INTO magazzino.movimenti_attesi
           (articolo_id, magazzino_id, qta, causale_id, stato, data_prevista,
            soggetto_ruolo_id, nota, meta)
    SELECT a.articolo_id, a.magazzino_id, -a.consumo_qta, a.causale_id, 'APERTA', a.data_prevista,
           a.soggetto_ruolo_id, a.nota,
           a.meta || jsonb_build_object('riaperto_dal_blocco', a.id)
      FROM magazzino.movimenti_attesi a
     WHERE a.consumato_da_movimento_id = p_movimento_id
     ORDER BY a.id;
    GET DIAGNOSTICS v_aperti = ROW_COUNT;

    RETURN v_aperti;
END;
$function$

COMMENT ON FUNCTION magazzino.fn_riapri_blocchi_consumati(p_movimento_id bigint)
IS 'Riapre i blocchi che un''uscita aveva consumato (magazzino.fn_consuma_blocchi), quando quell''uscita viene stornata: per ognuno un blocco NUOVO e aperto della quantita'' consumata, con lo stesso beneficiario, la stessa nota e la stessa data, e in meta riaperto_dal_blocco. Il blocco chiuso resta com''e''. Ritorna quanti ne ha aperti. SECURITY DEFINER, RISERVATA: la chiama magazzino.fn_storna_movimenti_sorgente una volta per ogni movimento stornato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
