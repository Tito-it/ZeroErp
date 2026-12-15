{% include-markdown "it/dbzero/anagrafiche/manual/fn_ricalcola_catena_istanze_chiave.md" %}
# ⚙️ Funzione `fn_ricalcola_catena_istanze_chiave`

```sql
CREATE FUNCTION fn_ricalcola_catena_istanze_chiave(p_soggetto_ruolo_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_ricalcola_catena_istanze_chiave(p_soggetto_ruolo_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    IF p_soggetto_ruolo_id IS NULL OR p_utility_id IS NULL
       OR p_emittente_soggetto_ruolo_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_ricalcola_catena_istanze_chiave',
            'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'soggetto_ruolo_id',           p_soggetto_ruolo_id,
                'utility_id',                  p_utility_id,
                'emittente_soggetto_ruolo_id', p_emittente_soggetto_ruolo_id),
            NULL::uuid,
            'anagrafiche.fn_ricalcola_catena_istanze_chiave',
            'la chiave del cliente e'' incompleta');
    END IF;

    -- Una catena per volta su questa chiave. La chiave del lucchetto ha
    -- una sede sola, come per il PDP.
    PERFORM pg_advisory_xact_lock(anagrafiche.fn_chiave_lucchetto_catena_chiave(
        p_soggetto_ruolo_id, p_utility_id, p_emittente_soggetto_ruolo_id));

    WITH anelli AS (
        SELECT k.istanza_utility_id AS istanza_id,
               min(lower(k.periodo)) AS inizio
          FROM anagrafiche.fn_clienti_stessa_chiave(
                   p_soggetto_ruolo_id, p_utility_id,
                   p_emittente_soggetto_ruolo_id) k
         GROUP BY k.istanza_utility_id),
    catena AS (
        SELECT a.istanza_id,
               lag(a.istanza_id) OVER (ORDER BY a.inizio, a.istanza_id) AS parent_id
          FROM anelli a),
    voluto AS (
        -- Le istanze fittizie dei clienti della chiave, in ogni
        -- stato: chi non e' anello resta senza padre.
        SELECT DISTINCT c.istanza_utility_id AS id, ca.parent_id
          FROM anagrafiche.clienti c
          JOIN anagrafiche.istanze_utilities iu
            ON iu.id = c.istanza_utility_id
           AND iu.fittizia
          LEFT JOIN catena ca
            ON ca.istanza_id = c.istanza_utility_id
         WHERE c.soggetto_ruolo_id = p_soggetto_ruolo_id
           AND c.utility_id = p_utility_id
           AND script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id)
               = p_emittente_soggetto_ruolo_id)
    UPDATE anagrafiche.istanze_utilities iu
       SET parent_istanza_id = v.parent_id
      FROM voluto v
     WHERE iu.id = v.id
       AND iu.parent_istanza_id IS DISTINCT FROM v.parent_id;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_ricalcola_catena_istanze_chiave(p_soggetto_ruolo_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint)
IS 'Ricalcola la catena delle istanze fittizie di una chiave del cliente manuale (soggetto + utility
+ azienda dell''installazione), intera. Anelli: le istanze dei clienti di
anagrafiche.fn_clienti_stessa_chiave, dalla prima attivazione; ordinate per quella data e per id,
ognuna ha per padre l''istanza che la precede. Le altre istanze fittizie dei clienti della chiave
restano senza padre. Scrive solo dove il padre cambia. SECURITY DEFINER: clienti e billing account
sono in RLS. Un lucchetto di transazione per chiave serializza i ricalcoli. Una chiave incompleta
risponde E_SCRIPT_CHIAMATA_NON_VALIDA. La chiamano anagrafiche.fn_ricalcola_catena_dell_istanza, il
trigger dell''istanza che esce dalle fittizie (anagrafiche.trgfn_istanze_utilities_ricalcola_catena),
quello del collegamento all''azienda del billing account
(anagrafiche.trgfn_efba_ricalcola_catena_istanze) e quello del cliente tolto da un''istanza senza PDP
(anagrafiche.trgfn_clienti_ricalcola_catena_istanze).';
```

</div>

---
{% include-markdown "signature-core.md" %}
