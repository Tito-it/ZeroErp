{% include-markdown "it/dbzero/anagrafiche/manual/fn_prendi_lucchetti_catena.md" %}
# ⚙️ Funzione `fn_prendi_lucchetti_catena`

```sql
CREATE FUNCTION fn_prendi_lucchetti_catena(p_chiavi bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_prendi_lucchetti_catena(p_chiavi bigint[])
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_chiave bigint;   -- chiave di pg_advisory_xact_lock, nessuna colonna la rispecchia
BEGIN
    -- In ordine crescente, una volta sola, senza i NULL: due istruzioni
    -- che prendono gli stessi lucchetti li prendono nello stesso ordine.
    FOR v_chiave IN
        SELECT DISTINCT k.chiave
          FROM unnest(p_chiavi) AS k(chiave)
         WHERE k.chiave IS NOT NULL
         ORDER BY k.chiave
    LOOP
        PERFORM pg_advisory_xact_lock(v_chiave);
    END LOOP;
END
$function$

COMMENT ON FUNCTION anagrafiche.fn_prendi_lucchetti_catena(p_chiavi bigint[])
IS 'Prende i lucchetti di transazione della catena delle istanze passati (le chiavi di
anagrafiche.fn_chiave_lucchetto_catena_pdp e anagrafiche.fn_chiave_lucchetto_catena_chiave), in ordine
crescente, una volta ciascuno, saltando i NULL. Chi in un''istruzione ricalcola piu'' di un perimetro li
prende tutti qui, prima di cominciare: due istruzioni con gli stessi perimetri in ordine opposto non si
aspettano a vicenda. Non toglie il deadlock fra un lucchetto preso da un''istruzione precedente della stessa
transazione e uno di un''altra: PostgreSQL lo risolve annullandone una (40P01). La chiamano i trigger
anagrafiche.trgfn_istanze_utilities_ricalcola_catena, anagrafiche.trgfn_efba_ricalcola_catena_istanze e
anagrafiche.trgfn_clienti_ricalcola_catena_istanze (sulla cancellazione), e
anagrafiche.fn_ricalcola_catena_dell_istanza su un''istanza fittizia. Resta eseguibile dall''app: non legge
tabelle, e la RLS non cambia che cosa fa; la chiama il trigger del cliente, che gira come chi scrive.';
```

</div>

---
{% include-markdown "signature-core.md" %}
