{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_clienti_ricalcola_catena_istanze.md" %}
# ⚙️ Funzione `trgfn_clienti_ricalcola_catena_istanze`

```sql
CREATE FUNCTION trgfn_clienti_ricalcola_catena_istanze()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_clienti_ricalcola_catena_istanze()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_emittente_id anagrafiche.emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id%TYPE;
BEGIN
    IF TG_OP = 'DELETE' THEN
        -- L'istanza resta senza questo cliente.
        PERFORM anagrafiche.fn_ricalcola_catena_dell_istanza(OLD.istanza_utility_id);

        -- Sulle fittizie i vicini stanno sulla chiave del
        -- cliente tolto: l'istanza da sola non la dice piu'.
        IF OLD.pdp_id IS NULL THEN
            v_emittente_id := script.fn_get_ba_emittente_sr_id_installazione(OLD.billing_account_id);
            IF v_emittente_id IS NOT NULL THEN
                PERFORM anagrafiche.fn_ricalcola_catena_istanze_chiave(
                    OLD.soggetto_ruolo_id, OLD.utility_id, v_emittente_id);
            END IF;
        END IF;
        RETURN NULL;
    END IF;

    PERFORM anagrafiche.fn_ricalcola_catena_dell_istanza(NEW.istanza_utility_id);

    -- Il PDP che il cliente lascia ha un buco da chiudere.
    IF TG_OP = 'UPDATE'
       AND OLD.pdp_id IS NOT NULL
       AND OLD.pdp_id IS DISTINCT FROM NEW.pdp_id THEN
        PERFORM anagrafiche.fn_ricalcola_catena_istanze_pdp(OLD.pdp_id);
    END IF;

    RETURN NULL;   -- trigger AFTER: il valore di ritorno e' ignorato
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_clienti_ricalcola_catena_istanze()
IS 'Trigger AFTER INSERT, UPDATE e DELETE su anagrafiche.clienti: ricalcola la catena delle istanze
a cui il cliente appartiene (anagrafiche.fn_ricalcola_catena_dell_istanza) e, se il cliente ha
lasciato un punto di prelievo, la catena di quel PDP. Sulla cancellazione l''istanza resta senza
padre e, su un''istanza fittizia, si ricalcola la chiave del cliente tolto
(anagrafiche.fn_ricalcola_catena_istanze_chiave).';
```

</div>

---
{% include-markdown "signature-core.md" %}
