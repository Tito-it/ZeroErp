{% include-markdown "it/dbzero/vendite/manual/fn_riferimento_gruppo_fatturabile.md" %}
# ⚙️ Funzione `fn_riferimento_gruppo_fatturabile`

```sql
CREATE FUNCTION fn_riferimento_gruppo_fatturabile(p_gruppo_key text, p_commessa_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_riferimento_gruppo_fatturabile(p_gruppo_key text, p_commessa_id bigint DEFAULT NULL::bigint)
 RETURNS text
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT r.riferimento
    FROM vendite.fn_get_gruppo_fatturabile_riferimento(fn_riferimento_gruppo_fatturabile.p_gruppo_key, fn_riferimento_gruppo_fatturabile.p_commessa_id) r(riferimento, tipo_gruppo, anno, serie, progressivo);
END

COMMENT ON FUNCTION vendite.fn_riferimento_gruppo_fatturabile(p_gruppo_key text, p_commessa_id bigint)
IS 'Il riferimento leggibile di un gruppo fatturabile: cio'' che una persona riconosce al posto della chiave, ''ORDINE_VENDITA:<uid>'' diventa ''ORD0036004''. E'' il solo testo di vendite.fn_get_gruppo_fatturabile_riferimento, dove sta la scala di ripiego: il numero del documento, poi il codice della commessa (quella di p_commessa_id, la commessa del contesto, prima di quella aperta), poi la chiave grezza. Vuoto per una chiave assente: la segnalazione e'' del giro. Non solleva: la chiama una lista. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
