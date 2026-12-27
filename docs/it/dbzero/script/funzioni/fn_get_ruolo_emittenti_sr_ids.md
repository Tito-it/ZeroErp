{% include-markdown "it/dbzero/script/manual/fn_get_ruolo_emittenti_sr_ids.md" %}
# ⚙️ Funzione `fn_get_ruolo_emittenti_sr_ids`

```sql
CREATE FUNCTION fn_get_ruolo_emittenti_sr_ids(p_soggetto_ruolo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_ruolo_emittenti_sr_ids(p_soggetto_ruolo_id bigint)
 RETURNS bigint[]
 LANGUAGE sql
 STABLE SECURITY DEFINER COST 5000
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: con quali aziende il ruolo ha un billing account. Vuoto se non ne ha.
    --   L'azienda di un conto la dice script.fn_get_ba_emittente_sr_id, la
    --   stessa della policy di anagrafiche.billing_account.
    -- SECURITY DEFINER: letto sotto la policy del conto risponderebbe «le aziende
    --   che vedo io», e per ogni riga rieseguirebbe quella policy.
    SELECT coalesce(array_agg(DISTINCT script.fn_get_ba_emittente_sr_id(ba.id)), '{}'::bigint[])
      FROM anagrafiche.billing_account ba
     WHERE ba.soggetto_ruolo_id = p_soggetto_ruolo_id
$function$

COMMENT ON FUNCTION script.fn_get_ruolo_emittenti_sr_ids(p_soggetto_ruolo_id bigint)
IS 'Le aziende, come soggetto-ruolo dell''emittente, con cui il ruolo ha un billing account; array vuoto se non ne ha nessuno. Domanda di fatto, non di permesso: SECURITY DEFINER del proprietario, perche'' billing_account ha la row security e una lettura dalla policy di un figlio la rieseguirebbe per ogni riga. L''azienda di ogni conto la dice script.fn_get_ba_emittente_sr_id. Il permesso lo decide chi chiama con script.fn_scope_ruolo_perimetro: le policy dei figli del ruolo e script.fn_ruolo_in_perimetro. Dipende dalla row security non forzata.';
```

</div>

---
{% include-markdown "signature-core.md" %}
