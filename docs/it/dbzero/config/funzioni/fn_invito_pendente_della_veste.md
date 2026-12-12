# ⚙️ Funzione `fn_invito_pendente_della_veste`

```sql
CREATE FUNCTION fn_invito_pendente_della_veste(p_identita_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_invito_pendente_della_veste(p_identita_id bigint)
 RETURNS TABLE(scade_at timestamp with time zone, emesso_at timestamp with time zone)
 LANGUAGE sql
 STABLE SECURITY DEFINER ROWS 1
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
BEGIN ATOMIC
 SELECT max(t.scadenza) AS max,
     max(t.data_insert) AS max
    FROM config.token_monouso t
   WHERE ((t.identita_id = fn_invito_pendente_della_veste.p_identita_id) AND (NOT t.utilizzato) AND (t.scadenza > now()));
END

COMMENT ON FUNCTION config.fn_invito_pendente_della_veste(p_identita_id bigint)
IS 'L''invito pendente di una veste: la scadenza piu'' lontana e l''emissione piu'' recente dei suoi token non usati e non scaduti. Una riga sempre, coi valori NULL se non c''e'' un invito pendente. Rende solo le due date, mai l''hash ne'' altro del token: e'' la lettura del token per script.fn_stato_veste, che gira coi permessi di chi chiede e applica la RLS delle vesti. SECURITY DEFINER, search_path fissato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
