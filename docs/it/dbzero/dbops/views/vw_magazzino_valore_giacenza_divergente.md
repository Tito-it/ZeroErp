{% include-markdown "it/dbzero/dbops/manual/vw_magazzino_valore_giacenza_divergente.md" %}
# 🔍 View `vw_magazzino_valore_giacenza_divergente`

> 📝 **Descrizione**
>
> DEVE RESTARE VUOTA. Le coppie (articolo, magazzino) in cui la copia del valore (valore_giacenza) e la somma di magazzino.movimenti.valore differiscono, e quelle senza merce (giacenza zero o meno) che valgono ancora qualcosa. Una giacenza con movimenti e senza riga di valore e una riga di valore senza movimenti sono divergenze. La primitiva scrive il valore del movimento e la copia insieme: una riga qui dice che qualcuno ha scritto fuori dalla porta del registro. Per la copia il rimedio e' magazzino.fn_ricalcola_valore_giacenza; un valore senza merce che torna anche dopo il ricalcolo sta nei movimenti. security_invoker: da un percorso senza contesto applicativo darebbe zero per cecita', e il presidio la legge con dbops.fn_conta_presidio.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW dbops.vw_magazzino_valore_giacenza_divergente
WITH (security_invoker=true) AS
WITH registro AS (
         SELECT m.articolo_id,
            m.magazzino_id,
            sum(m.valore) AS valore_registro,
            sum(m.qta) AS giacenza
           FROM magazzino.movimenti m
          GROUP BY m.articolo_id, m.magazzino_id
        )
 SELECT COALESCE(r.articolo_id, vg.articolo_id) AS articolo_id,
    COALESCE(r.magazzino_id, vg.magazzino_id) AS magazzino_id,
    vg.valore AS valore_copia,
    r.valore_registro,
    r.giacenza
   FROM (registro r
     FULL JOIN magazzino.valore_giacenza vg ON (((vg.articolo_id = r.articolo_id) AND (vg.magazzino_id = r.magazzino_id))))
  WHERE ((vg.valore IS DISTINCT FROM r.valore_registro) OR ((r.giacenza <= (0)::numeric) AND (vg.valore <> (0)::numeric)));
```

</div>


---
{% include-markdown "signature-core.md" %}
