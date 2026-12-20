{% include-markdown "it/dbzero/script/manual/fn_identificativo_fiscale_forma.md" %}
# ⚙️ Funzione `fn_identificativo_fiscale_forma`

```sql
CREATE FUNCTION fn_identificativo_fiscale_forma(p_valore text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_identificativo_fiscale_forma(p_valore text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
RETURN NULLIF(upper(regexp_replace(p_valore, '\s'::text, ''::text, 'g'::text)), ''::text)

COMMENT ON FUNCTION script.fn_identificativo_fiscale_forma(p_valore text)
IS 'La forma di un identificativo fiscale (codice fiscale, partita IVA, partita IVA del gruppo): maiuscole, nessuno spazio, la stringa vuota diventa NULL. E'' la forma che confrontano l''indice uq_soggetto_idstato_id_fiscale_univoco, il guard dell''identificativo e il validatore del formato. Sede unica: la applicano anagrafiche.trgfn_soggetti_normalize a ogni scrittura del soggetto e il vincolo della domanda d''iscrizione (anagrafiche.iscrizioni), che salva l''identificativo dichiarato in questa forma. Non valida: la forma corretta di un codice la dice il validatore.';
```

</div>

---
{% include-markdown "signature-core.md" %}
