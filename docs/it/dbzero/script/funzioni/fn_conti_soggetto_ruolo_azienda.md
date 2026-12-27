{% include-markdown "it/dbzero/script/manual/fn_conti_soggetto_ruolo_azienda.md" %}
# ⚙️ Funzione `fn_conti_soggetto_ruolo_azienda`

```sql
CREATE FUNCTION fn_conti_soggetto_ruolo_azienda(p_soggetto_ruolo_id bigint, p_emittente_soggetto_ruolo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_conti_soggetto_ruolo_azienda(p_soggetto_ruolo_id bigint, p_emittente_soggetto_ruolo_id bigint)
 RETURNS bigint[]
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
BEGIN ATOMIC
 SELECT COALESCE(array_agg(ba.id ORDER BY ba.id), '{}'::bigint[]) AS "coalesce"
    FROM anagrafiche.billing_account ba
   WHERE ((ba.soggetto_ruolo_id = fn_conti_soggetto_ruolo_azienda.p_soggetto_ruolo_id) AND (script.fn_get_ba_emittente_sr_id_installazione(ba.id) = fn_conti_soggetto_ruolo_azienda.p_emittente_soggetto_ruolo_id));
END

COMMENT ON FUNCTION script.fn_conti_soggetto_ruolo_azienda(p_soggetto_ruolo_id bigint, p_emittente_soggetto_ruolo_id bigint)
IS 'I conti (anagrafiche.billing_account) di un soggetto-ruolo con un''azienda, in ordine di id; un array vuoto se non ce ne sono, o se uno dei due argomenti e'' vuoto. L''azienda di un conto la dice script.fn_get_ba_emittente_sr_id_installazione. Sede unica della domanda: la leggono i due guard «la veste CLIENTE ha un conto con la sua azienda» (anagrafiche.trgfn_identita_digitali_guard_conto_azienda, sulla veste, e anagrafiche.trgfn_efba_guard_vesti_accese_conto, sul conto) e il perimetro della veste CLIENTE (script.fn_get_identita_ba_perimetro). SECURITY DEFINER, search_path bloccato: risponde senza la RLS di chi la chiama, e rende solo gli id. BEGIN ATOMIC, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
