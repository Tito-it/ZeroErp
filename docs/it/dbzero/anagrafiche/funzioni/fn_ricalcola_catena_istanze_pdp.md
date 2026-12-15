{% include-markdown "it/dbzero/anagrafiche/manual/fn_ricalcola_catena_istanze_pdp.md" %}
# ⚙️ Funzione `fn_ricalcola_catena_istanze_pdp`

```sql
CREATE FUNCTION fn_ricalcola_catena_istanze_pdp(p_pdp_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_ricalcola_catena_istanze_pdp(p_pdp_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    IF p_pdp_id IS NULL OR p_pdp_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_ricalcola_catena_istanze_pdp',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('pdp_id', p_pdp_id),
            NULL::uuid,
            'anagrafiche.fn_ricalcola_catena_istanze_pdp',
            'il punto di prelievo manca');
    END IF;

    -- Una catena per volta su questo PDP. La chiave ha una sede sola:
    -- chi prende piu' lucchetti in un'istruzione la legge da li'.
    PERFORM pg_advisory_xact_lock(anagrafiche.fn_chiave_lucchetto_catena_pdp(p_pdp_id));

    WITH anelli AS (
        -- Un anello per istanza, dalla prima attivazione dei
        -- suoi clienti di fornitura. Gli stati di fornitura
        -- dalla sede unica, calcolati una volta.
        SELECT c.istanza_utility_id AS istanza_id,
               min(lower(c.periodo)) AS inizio
          FROM anagrafiche.clienti c
          JOIN anagrafiche.istanze_utilities iu
            ON iu.id = c.istanza_utility_id
          JOIN config.stati_cliente sc
            ON sc.id = c.stato_cliente_id
         WHERE iu.pdp_id = p_pdp_id
           AND c.periodo IS NOT NULL
           AND sc.codice_interno IN (SELECT unnest(anagrafiche.fn_stati_cliente_fornitura()))
         GROUP BY c.istanza_utility_id),
    catena AS (
        SELECT a.istanza_id,
               lag(a.istanza_id) OVER (ORDER BY a.inizio, a.istanza_id) AS parent_id
          FROM anelli a),
    voluto AS (
        -- Tutte le istanze del PDP: chi non e' anello resta
        -- senza padre.
        SELECT iu.id, ca.parent_id
          FROM anagrafiche.istanze_utilities iu
          LEFT JOIN catena ca
            ON ca.istanza_id = iu.id
         WHERE iu.pdp_id = p_pdp_id)
    UPDATE anagrafiche.istanze_utilities iu
       SET parent_istanza_id = v.parent_id
      FROM voluto v
     WHERE iu.id = v.id
       AND iu.parent_istanza_id IS DISTINCT FROM v.parent_id;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_ricalcola_catena_istanze_pdp(p_pdp_id bigint)
IS 'Ricalcola la catena delle istanze di un punto di prelievo (parent_istanza_id), intera. Anello:
un''istanza del PDP con almeno un cliente con periodo in uno stato di fornitura
(anagrafiche.fn_stati_cliente_fornitura), dalla prima attivazione; ordinati per quella data e
per id, ognuno ha per padre l''istanza che lo precede. Le altre istanze del PDP restano senza
padre. Scrive solo dove il padre cambia. SECURITY DEFINER: il PDP e'' fisico, e il cliente di
un''altra azienda e'' un anello anche se chi scrive non lo vede. Un lucchetto di transazione per
PDP serializza i ricalcoli. Il PDP mancante risponde E_SCRIPT_CHIAMATA_NON_VALIDA. La chiamano
anagrafiche.fn_ricalcola_catena_dell_istanza e il trigger dell''istanza
(anagrafiche.trgfn_istanze_utilities_ricalcola_catena), per il PDP che l''istanza lascia.';
```

</div>

---
{% include-markdown "signature-core.md" %}
