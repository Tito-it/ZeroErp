{% include-markdown "it/dbzero/anagrafiche/manual/fn_chiave_lucchetto_porta_indirizzo.md" %}
# ⚙️ Funzione `fn_chiave_lucchetto_porta_indirizzo`

```sql
CREATE FUNCTION fn_chiave_lucchetto_porta_indirizzo(p_indirizzo character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_chiave_lucchetto_porta_indirizzo(p_indirizzo character varying)
 RETURNS bigint
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    SELECT pg_catalog.hashtextextended('anagrafiche.porta_indirizzo:' || p_indirizzo::text, 0);
$function$

COMMENT ON FUNCTION anagrafiche.fn_chiave_lucchetto_porta_indirizzo(p_indirizzo character varying)
IS 'La chiave del lucchetto di transazione (pg_advisory_xact_lock) di un indirizzo di porta, nella forma
canonica (script.fn_porta_indirizzo_canonico). Lo prendono anagrafiche.fn_crea_porta_emittente e
anagrafiche.fn_modifica_porta_emittente prima del controllo dell''occupato: due porte di aziende diverse
portate sullo stesso indirizzo si mettono in fila, e la seconda riceve E_PORTA_INDIRIZZO_OCCUPATO. Resta
eseguibile dall''app: e'' un calcolo che non legge tabelle, e la RLS non ne cambia la risposta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
