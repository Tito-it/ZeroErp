{% include-markdown "it/dbzero/anagrafiche/manual/fn_lucchetti_catena_clienti_istanza.md" %}
# ⚙️ Funzione `fn_lucchetti_catena_clienti_istanza`

```sql
CREATE FUNCTION fn_lucchetti_catena_clienti_istanza(p_istanza_utility_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_lucchetti_catena_clienti_istanza(p_istanza_utility_id bigint)
 RETURNS bigint[]
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
BEGIN ATOMIC
 SELECT ARRAY( SELECT DISTINCT anagrafiche.fn_chiave_lucchetto_catena_chiave(c.soggetto_ruolo_id, c.utility_id, script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id)) AS fn_chiave_lucchetto_catena_chiave
            FROM anagrafiche.clienti c
           WHERE (c.istanza_utility_id = fn_lucchetti_catena_clienti_istanza.p_istanza_utility_id)) AS "array";
END

COMMENT ON FUNCTION anagrafiche.fn_lucchetti_catena_clienti_istanza(p_istanza_utility_id bigint)
IS 'Le chiavi dei lucchetti di transazione delle catene delle chiavi dei clienti di un''istanza
(anagrafiche.fn_chiave_lucchetto_catena_chiave: soggetto, utility, azienda dell''installazione), una
volta ciascuna; una chiave incompleta da'' NULL. Chi ricalcola piu'' di un perimetro in un''istruzione le
passa ad anagrafiche.fn_prendi_lucchetti_catena prima di cominciare: il trigger dell''istanza
(anagrafiche.trgfn_istanze_utilities_ricalcola_catena), quello del cliente
(anagrafiche.trgfn_clienti_ricalcola_catena_istanze), quello del collegamento all''azienda del billing
account (anagrafiche.trgfn_efba_ricalcola_catena_istanze, per le istanze fittizie del BA) e
anagrafiche.fn_ricalcola_catena_dell_istanza.
SECURITY DEFINER: i clienti sono in RLS, e il cliente di un''altra azienda sulla stessa istanza e'' un
perimetro anche se chi scrive non lo vede. Risponde solo le chiavi; resta eseguibile dall''app, che la
chiama dal trigger del cliente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
