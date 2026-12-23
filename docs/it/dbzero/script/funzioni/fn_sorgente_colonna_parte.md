{% include-markdown "it/dbzero/script/manual/fn_sorgente_colonna_parte.md" %}
# ⚙️ Funzione `fn_sorgente_colonna_parte`

```sql
CREATE FUNCTION fn_sorgente_colonna_parte(p_relid oid, p_colonna name)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_sorgente_colonna_parte(p_relid oid, p_colonna name)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: che cosa porta una colonna di parte di una tabella di documento,
    --   letto dalla sua FK a una colonna sola. 'RUOLO' se punta a
    --   anagrafiche.soggetti_ruoli.id, o a una colonna che a sua volta e' FK di
    --   soggetti_ruoli.id (la specializzazione del ruolo); 'CONTO' se punta ad
    --   anagrafiche.billing_account.id; 'EMITTENTE' se punta ad
    --   anagrafiche.emittenti_fiscali.id; NULL in ogni altro caso.
    -- ⚠️ cardinality(conkey) = 1: la stessa colonna puo' stare anche in una FK
    --   composta verso il conto, che non dice che cosa porta.
    -- ⚠️ Chi chiama nomina i verdetti che accetta: un verdetto in piu' qui non
    --   deve diventare una porta in piu' la'.
    SELECT CASE
             WHEN bool_or(c.confrelid = 'anagrafiche.soggetti_ruoli'::regclass
                          AND fa.attname = 'id')
               THEN 'RUOLO'
             WHEN bool_or(c.confrelid = 'anagrafiche.billing_account'::regclass
                          AND fa.attname = 'id')
               THEN 'CONTO'
             WHEN bool_or(c.confrelid = 'anagrafiche.emittenti_fiscali'::regclass
                          AND fa.attname = 'id')
               THEN 'EMITTENTE'
             WHEN bool_or(EXISTS (
                      SELECT 1
                        FROM pg_constraint c2
                        JOIN pg_attribute fa2
                          ON fa2.attrelid = c2.confrelid
                         AND fa2.attnum   = c2.confkey[1]
                       WHERE c2.contype   = 'f'
                         AND c2.conrelid  = c.confrelid
                         AND cardinality(c2.conkey) = 1
                         AND c2.conkey[1] = c.confkey[1]
                         AND c2.confrelid = 'anagrafiche.soggetti_ruoli'::regclass
                         AND fa2.attname  = 'id'))
               THEN 'RUOLO'
           END
      FROM pg_attribute a
      JOIN pg_constraint c
        ON c.conrelid = a.attrelid
       AND c.contype  = 'f'
       AND cardinality(c.conkey) = 1
       AND c.conkey[1] = a.attnum
      JOIN pg_attribute fa
        ON fa.attrelid = c.confrelid
       AND fa.attnum   = c.confkey[1]
     WHERE a.attrelid = p_relid
       AND a.attname  = p_colonna
       AND a.attnum > 0
       AND NOT a.attisdropped
$function$

COMMENT ON FUNCTION script.fn_sorgente_colonna_parte(p_relid oid, p_colonna name)
IS 'Che cosa porta una colonna di parte di una tabella di documento, letto dalla sua FK a una colonna sola: RUOLO se la FK punta ad anagrafiche.soggetti_ruoli.id, o a una colonna che a sua volta e'' FK di soggetti_ruoli.id (la specializzazione del ruolo, come anagrafiche.vettori.soggetto_ruolo_id o anagrafiche.emittenti_fiscali.soggetto_ruolo_id: il valore resta un id di ruolo); CONTO se punta ad anagrafiche.billing_account.id; EMITTENTE se punta ad anagrafiche.emittenti_fiscali.id; NULL se la colonna non esiste o non ha una FK di quelle. Le FK composte non contano: la colonna di ruolo di un ordine sta anche nella FK (ruolo, conto, utility) verso il conto, che non dice che cosa porta. Non solleva. E'' la sede unica per le colonne che config.sorgenti dichiara in controparte_selector, altre_parti_selector ed emittente_selector: la leggono script.fn_get_sorgente_controparte_sr_id, script.fn_get_sorgente_altre_parti e script.fn_get_sorgente_emittente_sr_id, e ognuna nomina i verdetti che accetta. INVOKER, STABLE: legge solo il catalogo di sistema.';
```

</div>

---
{% include-markdown "signature-core.md" %}
