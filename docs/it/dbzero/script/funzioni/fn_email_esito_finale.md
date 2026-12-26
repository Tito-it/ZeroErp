{% include-markdown "it/dbzero/script/manual/fn_email_esito_finale.md" %}
# ⚙️ Funzione `fn_email_esito_finale`

```sql
CREATE FUNCTION fn_email_esito_finale(p_stato character varying, p_tentativi integer, p_max_tentativi integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_email_esito_finale(p_stato character varying, p_tentativi integer, p_max_tentativi integer)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
RETURN CASE WHEN ((p_stato)::text = ANY ((ARRAY['SENT'::character varying, 'SIMULATA'::character varying])::text[])) THEN true WHEN ((p_stato)::text = ANY ((ARRAY['FAILED'::character varying, 'RETRY'::character varying])::text[])) THEN script.fn_email_tentativi_esauriti(p_tentativi, p_max_tentativi) WHEN ((p_stato)::text = 'PENDING'::text) THEN false ELSE NULL::boolean END

COMMENT ON FUNCTION script.fn_email_esito_finale(p_stato character varying, p_tentativi integer, p_max_tentativi integer)
IS 'Predicato puro: una riga del registro delle mail (config.email_log) non cambiera'' piu'' esito. SENT e SIMULATA sono finali sempre; FAILED e RETRY lo sono a tentativi esauriti (script.fn_email_tentativi_esauriti), e prima il processo d''invio li riprende; PENDING non lo e'' mai. Sede unica della regola: la leggono il guard del registro (config.trgfn_email_log_guard_registro), che non lascia cambiare l''esito di una riga finale, e chi deve sapere se una mail e'' ancora in viaggio. Uno stato fuori dal vocabolario -> NULL. IMMUTABLE, nessuna lettura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
