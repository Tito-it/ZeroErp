{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_istanze_utilities_ricalcola_catena.md" %}
# ⚙️ Funzione `trgfn_istanze_utilities_ricalcola_catena`

```sql
CREATE FUNCTION trgfn_istanze_utilities_ricalcola_catena()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_istanze_utilities_ricalcola_catena()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_sr_id        anagrafiche.clienti.soggetto_ruolo_id%TYPE;
    v_utility_id   anagrafiche.clienti.utility_id%TYPE;
    v_emittente_id anagrafiche.emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id%TYPE;
BEGIN
    -- 0) Tutti i lucchetti che l'istruzione prendera', prima e in ordine
    --    (anagrafiche.fn_prendi_lucchetti_catena): il PDP lasciato, il PDP
    --    nuovo e, se l'istanza era o e' fittizia, la chiave dei suoi
    --    clienti. Due istanze che si scambiano il PDP non si aspettano a
    --    vicenda. I passi sotto riprendono gli stessi lucchetti: sono di
    --    transazione, e chi li tiene gia' passa.
    PERFORM anagrafiche.fn_prendi_lucchetti_catena(
        ARRAY[anagrafiche.fn_chiave_lucchetto_catena_pdp(OLD.pdp_id),
              anagrafiche.fn_chiave_lucchetto_catena_pdp(NEW.pdp_id)]
        || ARRAY(SELECT anagrafiche.fn_chiave_lucchetto_catena_chiave(
                            c.soggetto_ruolo_id, c.utility_id,
                            script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id))
                   FROM anagrafiche.clienti c
                  WHERE c.istanza_utility_id = NEW.id
                    AND (OLD.fittizia OR NEW.fittizia)));

    -- 1) La copia del PDP sul cliente (D-8). Con un cliente il
    --    guard a05 lascia passare solo il primo PDP.
    IF OLD.pdp_id IS DISTINCT FROM NEW.pdp_id THEN
        UPDATE anagrafiche.clienti c
           SET pdp_id = NEW.pdp_id
         WHERE c.istanza_utility_id = NEW.id
           AND c.pdp_id IS DISTINCT FROM NEW.pdp_id;
    END IF;

    -- 2) La chiave che l'istanza lascia uscendo dalle fittizie.
    IF OLD.fittizia AND NOT NEW.fittizia THEN
        FOR v_sr_id, v_utility_id, v_emittente_id IN
            SELECT DISTINCT c.soggetto_ruolo_id,
                   c.utility_id,
                   script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id)
              FROM anagrafiche.clienti c
             WHERE c.istanza_utility_id = NEW.id
        LOOP
            IF v_emittente_id IS NOT NULL THEN
                PERFORM anagrafiche.fn_ricalcola_catena_istanze_chiave(
                    v_sr_id, v_utility_id, v_emittente_id);
            END IF;
        END LOOP;
    END IF;

    -- 3) Il PDP che l'istanza lascia.
    IF OLD.pdp_id IS NOT NULL AND OLD.pdp_id IS DISTINCT FROM NEW.pdp_id THEN
        PERFORM anagrafiche.fn_ricalcola_catena_istanze_pdp(OLD.pdp_id);
    END IF;

    -- 4) La catena in cui l'istanza sta adesso.
    PERFORM anagrafiche.fn_ricalcola_catena_dell_istanza(NEW.id);

    RETURN NULL;   -- trigger AFTER: il valore di ritorno e' ignorato
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_istanze_utilities_ricalcola_catena()
IS 'Trigger AFTER UPDATE su anagrafiche.istanze_utilities, quando cambiano fittizia o pdp_id: riallinea
la copia del punto di prelievo sui clienti dell''istanza (clienti.pdp_id), ricalcola la chiave del
cliente manuale che l''istanza lascia uscendo dalle fittizie, la catena del PDP che lascia e quella in
cui sta adesso (anagrafiche.fn_ricalcola_catena_dell_istanza). SECURITY DEFINER: legge e scrive
anagrafiche.clienti, che ha la RLS.';
```

</div>

---
{% include-markdown "signature-core.md" %}
