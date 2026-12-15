{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_efba_ricalcola_catena_istanze.md" %}
# ⚙️ Funzione `trgfn_efba_ricalcola_catena_istanze`

```sql
CREATE FUNCTION trgfn_efba_ricalcola_catena_istanze()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_efba_ricalcola_catena_istanze()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_prima_id   anagrafiche.emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id%TYPE;
    v_sr_id      anagrafiche.clienti.soggetto_ruolo_id%TYPE;
    v_utility_id anagrafiche.clienti.utility_id%TYPE;
    v_istanza_id anagrafiche.clienti.istanza_utility_id%TYPE;
BEGIN
    -- La riga della predefinita non e' il collegamento di un BA.
    IF NEW.billing_account_id IS NULL THEN
        RETURN NULL;
    END IF;

    -- L'azienda di prima: senza collegamento era la predefinita.
    IF TG_OP = 'INSERT' THEN
        SELECT d.emittente_soggetto_ruolo_id
          INTO v_prima_id
          FROM anagrafiche.emittenti_fiscali_billing_account d
         WHERE d.is_default;
    ELSE
        v_prima_id := OLD.emittente_soggetto_ruolo_id;
    END IF;

    IF v_prima_id IS NOT DISTINCT FROM NEW.emittente_soggetto_ruolo_id THEN
        RETURN NULL;
    END IF;

    -- Tutti i lucchetti dell'istruzione, prima e in ordine
    -- (anagrafiche.fn_prendi_lucchetti_catena): la chiave che i clienti
    -- fittizi del BA lasciano e quella in cui entrano, e le chiavi di
    -- tutti i clienti delle loro istanze, che il ricalcolo dell'istanza
    -- riprende (anagrafiche.fn_lucchetti_catena_clienti_istanza). Due
    -- BA che si scambiano l'azienda non si aspettano a vicenda.
    PERFORM anagrafiche.fn_prendi_lucchetti_catena(
        ARRAY(
            SELECT anagrafiche.fn_chiave_lucchetto_catena_chiave(
                       c.soggetto_ruolo_id, c.utility_id, e.emittente_id)
              FROM anagrafiche.clienti c
              JOIN anagrafiche.istanze_utilities iu
                ON iu.id = c.istanza_utility_id
               AND iu.fittizia
             CROSS JOIN (VALUES (v_prima_id), (NEW.emittente_soggetto_ruolo_id)) e(emittente_id)
             WHERE c.billing_account_id = NEW.billing_account_id)
        || ARRAY(
            SELECT pg_catalog.unnest(
                       anagrafiche.fn_lucchetti_catena_clienti_istanza(c.istanza_utility_id))
              FROM anagrafiche.clienti c
              JOIN anagrafiche.istanze_utilities iu
                ON iu.id = c.istanza_utility_id
               AND iu.fittizia
             WHERE c.billing_account_id = NEW.billing_account_id));

    FOR v_sr_id, v_utility_id, v_istanza_id IN
        SELECT c.soggetto_ruolo_id, c.utility_id, c.istanza_utility_id
          FROM anagrafiche.clienti c
          JOIN anagrafiche.istanze_utilities iu
            ON iu.id = c.istanza_utility_id
           AND iu.fittizia
         WHERE c.billing_account_id = NEW.billing_account_id
    LOOP
        -- La chiave che il cliente lascia.
        IF v_prima_id IS NOT NULL THEN
            PERFORM anagrafiche.fn_ricalcola_catena_istanze_chiave(
                v_sr_id, v_utility_id, v_prima_id);
        END IF;
        -- Quella in cui entra.
        PERFORM anagrafiche.fn_ricalcola_catena_dell_istanza(v_istanza_id);
    END LOOP;

    RETURN NULL;   -- trigger AFTER: il valore di ritorno e' ignorato
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_efba_ricalcola_catena_istanze()
IS 'Trigger AFTER INSERT OR UPDATE su anagrafiche.emittenti_fiscali_billing_account: quando il
collegamento di un billing account nasce o cambia azienda, i clienti del BA su istanze fittizie
cambiano chiave. Si ricalcolano la chiave con l''azienda di prima (la predefinita, per un
collegamento che nasce) e la catena dell''istanza
(anagrafiche.fn_ricalcola_catena_istanze_chiave, anagrafiche.fn_ricalcola_catena_dell_istanza). La
riga della predefinita non scatta. SECURITY DEFINER: legge anagrafiche.clienti, che ha la RLS.';
```

</div>

---
{% include-markdown "signature-core.md" %}
