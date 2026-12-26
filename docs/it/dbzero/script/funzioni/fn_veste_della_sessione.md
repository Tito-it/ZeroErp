{% include-markdown "it/dbzero/script/manual/fn_veste_della_sessione.md" %}
# ⚙️ Funzione `fn_veste_della_sessione`

```sql
CREATE FUNCTION fn_veste_della_sessione(p_identita_id bigint, p_auth_user_id integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_veste_della_sessione(p_identita_id bigint, p_auth_user_id integer)
 RETURNS TABLE(identita_id bigint, ruolo_applicativo config.ruolo_applicativo, soggetto_ruolo_id bigint, emittente_soggetto_ruolo_id bigint)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
BEGIN ATOMIC
 SELECT idg.id,
     idg.ruolo_applicativo,
     idg.soggetto_ruolo_id,
     idg.emittente_soggetto_ruolo_id
    FROM anagrafiche.identita_digitali idg
   WHERE ((idg.id = fn_veste_della_sessione.p_identita_id) AND (idg.auth_user_id = fn_veste_della_sessione.p_auth_user_id) AND script.fn_veste_utilizzabile(idg.id));
END

COMMENT ON FUNCTION script.fn_veste_della_sessione(p_identita_id bigint, p_auth_user_id integer)
IS 'La veste di una sessione aperta: una riga se la veste e'' della credenziale ed e'' utilizzabile oggi (script.fn_veste_utilizzabile), nessuna altrimenti, anche per una veste di un''altra credenziale o per argomenti NULL. Rende le colonne di script.fn_vesti_della_porta. Il backend la chiede a ogni richiesta autenticata, prima di scrivere le GUC, e dove la sessione deve ancora valere (refresh, secondo fattore, cambio password). SECURITY DEFINER: prima delle GUC le vesti CLIENTE, sotto la row level security, non si mostrerebbero.';
```

</div>

---
{% include-markdown "signature-core.md" %}
