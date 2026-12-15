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
        -- Sulle fittizie i vicini stanno sulla chiave del
        -- cliente tolto: l'istanza da sola non la dice piu'.
        -- Due perimetri, quindi tutti i lucchetti prima, in ordine:
        -- le chiavi dei clienti rimasti e quella del cliente tolto.
        IF OLD.pdp_id IS NULL THEN
            v_emittente_id := script.fn_get_ba_emittente_sr_id_installazione(OLD.billing_account_id);
            PERFORM anagrafiche.fn_prendi_lucchetti_catena(
                anagrafiche.fn_lucchetti_catena_clienti_istanza(OLD.istanza_utility_id)
                || anagrafiche.fn_chiave_lucchetto_catena_chiave(
                       OLD.soggetto_ruolo_id, OLD.utility_id, v_emittente_id));
        END IF;

        -- L'istanza resta senza questo cliente.
        PERFORM anagrafiche.fn_ricalcola_catena_dell_istanza(OLD.istanza_utility_id);

        IF OLD.pdp_id IS NULL AND v_emittente_id IS NOT NULL THEN
            PERFORM anagrafiche.fn_ricalcola_catena_istanze_chiave(
                OLD.soggetto_ruolo_id, OLD.utility_id, v_emittente_id);
        END IF;
        RETURN NULL;
    END IF;

    -- Un perimetro solo: i suoi lucchetti li prende il ricalcolo.
    -- Il PDP che cambia non arriva qui: e' la copia di quello
    -- dell'istanza, e il suo trigger ricalcola il PDP lasciato e la
    -- catena nuova (il WHEN del montaggio non guarda pdp_id).
    PERFORM anagrafiche.fn_ricalcola_catena_dell_istanza(NEW.istanza_utility_id);

    RETURN NULL;   -- trigger AFTER: il valore di ritorno e' ignorato
END
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_clienti_ricalcola_catena_istanze()
IS 'Trigger AFTER su anagrafiche.clienti: all''INSERT, all''UPDATE di data_attivazione o
stato_cliente_id e al DELETE ricalcola la catena delle istanze a cui il cliente appartiene
(anagrafiche.fn_ricalcola_catena_dell_istanza). Sul cambio del punto di prelievo non scatta: pdp_id e''
la copia di quello dell''istanza, e il trigger dell''istanza
(anagrafiche.trgfn_istanze_utilities_ricalcola_catena) ricalcola il PDP lasciato e la catena nuova.
Sulla cancellazione l''istanza resta senza padre e, su un''istanza senza PDP, si ricalcola anche la
chiave del cliente tolto (anagrafiche.fn_ricalcola_catena_istanze_chiave): due perimetri, quindi prima
prende tutti i lucchetti, in ordine (anagrafiche.fn_prendi_lucchetti_catena, con le chiavi dei clienti
rimasti da anagrafiche.fn_lucchetti_catena_clienti_istanza). INVOKER: le letture oltre la RLS le fanno
le funzioni DEFINER che chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
