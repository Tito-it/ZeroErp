{% include-markdown "it/dbzero/script/manual/fn_categorie_accesso.md" %}
# ⚙️ Funzione `fn_categorie_accesso`

```sql
CREATE FUNCTION fn_categorie_accesso()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_categorie_accesso()
 RETURNS TABLE(auth_user_id integer, categoria text)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT idg.auth_user_id,
         CASE
             WHEN bool_or(script.fn_veste_di_sistema(idg.ruolo_applicativo, idg.tecnica)) THEN 'SISTEMA'::text
             WHEN bool_or((idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo)) THEN 'OPERATORE'::text
             ELSE 'ALTRO'::text
         END AS "case"
    FROM anagrafiche.identita_digitali idg
   WHERE (idg.auth_user_id IS NOT NULL)
   GROUP BY idg.auth_user_id;
END

COMMENT ON FUNCTION script.fn_categorie_accesso()
IS 'La categoria di ogni CREDENZIALE che ha almeno una veste visibile a chi chiede: una riga per credenziale. SISTEMA (almeno una veste di sistema, script.fn_veste_di_sistema), OPERATORE (altrimenti, almeno una veste OPERATORE), ALTRO (le altre). Contano tutte le vesti, anche spente. E'' la sede unica della regola: una lista la legge per insieme, script.fn_categoria_accesso la legge per una credenziale. Una credenziale che manca qui non ha vesti visibili, ed e'' ALTRO: la lista «Altri accessi» la trova quindi escludendo le categorie SISTEMA e OPERATORE, non cercando ALTRO. INVOKER: le vesti CLIENTE sono sotto la row level security dello scope emittente, e quelle che decidono SISTEMA e OPERATORE le vede chiunque. STABLE, senza SET: PostgreSQL la incorpora nella query che la chiama, e il filtro per credenziale arriva alla tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
