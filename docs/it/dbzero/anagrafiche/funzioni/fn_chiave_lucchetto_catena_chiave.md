{% include-markdown "it/dbzero/anagrafiche/manual/fn_chiave_lucchetto_catena_chiave.md" %}
# ⚙️ Funzione `fn_chiave_lucchetto_catena_chiave`

```sql
CREATE FUNCTION fn_chiave_lucchetto_catena_chiave(p_soggetto_ruolo_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_chiave_lucchetto_catena_chiave(p_soggetto_ruolo_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint)
 RETURNS bigint
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$
    SELECT hashtextextended('anagrafiche.catena_istanze_chiave:' || p_soggetto_ruolo_id::text
                            || ':' || p_utility_id::text
                            || ':' || p_emittente_soggetto_ruolo_id::text, 0);
$function$

COMMENT ON FUNCTION anagrafiche.fn_chiave_lucchetto_catena_chiave(p_soggetto_ruolo_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint)
IS 'La chiave del lucchetto di transazione della catena delle istanze fittizie di una chiave del cliente
manuale (soggetto + utility + azienda dell''installazione). Sede unica: la legge
anagrafiche.fn_ricalcola_catena_istanze_chiave, e chi prende piu'' lucchetti di catena in un''istruzione la
passa ad anagrafiche.fn_prendi_lucchetti_catena. Una parte NULL da'' NULL (nessun lucchetto). Resta
eseguibile dall''app: e'' un calcolo che non legge tabelle, e la RLS non ne cambia la risposta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
