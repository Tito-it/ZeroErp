{% include-markdown "it/dbzero/anagrafiche/manual/fn_aziende_dei_conti_del_soggetto.md" %}
# ⚙️ Funzione `fn_aziende_dei_conti_del_soggetto`

```sql
CREATE FUNCTION fn_aziende_dei_conti_del_soggetto(p_soggetto_id uuid)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_aziende_dei_conti_del_soggetto(p_soggetto_id uuid)
 RETURNS TABLE(billing_account_id bigint, emittente_soggetto_ruolo_id bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
    SELECT ba.id, efba.emittente_soggetto_ruolo_id
      FROM anagrafiche.soggetti_ruoli sr
      JOIN anagrafiche.billing_account ba ON ba.soggetto_ruolo_id = sr.id
      LEFT JOIN anagrafiche.emittenti_fiscali_billing_account efba
             ON efba.billing_account_id = ba.id
     WHERE sr.soggetto_id = p_soggetto_id;
$function$

COMMENT ON FUNCTION anagrafiche.fn_aziende_dei_conti_del_soggetto(p_soggetto_id uuid)
IS 'I conti del soggetto, di qualunque suo ruolo (anagrafiche.billing_account.soggetto_ruolo_id), ciascuno con l''azienda della sua riga in anagrafiche.emittenti_fiscali_billing_account; NULL se il conto non ne ha una. E'' il percorso che leggono le domande sul perimetro del soggetto: anagrafiche.fn_check_verifica_soggetto (un conto della mia azienda) e anagrafiche.fn_check_correzione_id_fiscale (tutti i conti della mia azienda), ciascuna col controllo canonico dello scope. Soggetto NULL o senza conti: nessuna riga. SECURITY DEFINER: vede tutti i conti sotto RLS, e rende solo gli id.';
```

</div>

---
{% include-markdown "signature-core.md" %}
