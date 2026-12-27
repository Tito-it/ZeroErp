{% include-markdown "it/dbzero/script/manual/fn_ragione_sociale_completa.md" %}
# ⚙️ Funzione `fn_ragione_sociale_completa`

```sql
CREATE FUNCTION fn_ragione_sociale_completa(p_ragione_sociale text, p_cognome text, p_nome text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_ragione_sociale_completa(p_ragione_sociale text, p_cognome text, p_nome text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT COALESCE(p_ragione_sociale, NULLIF(btrim(((COALESCE(p_cognome, ''::text) || ' '::text) || COALESCE(p_nome, ''::text))), ''::text)) AS "coalesce";
END

COMMENT ON FUNCTION script.fn_ragione_sociale_completa(p_ragione_sociale text, p_cognome text, p_nome text)
IS 'Il nominativo di un soggetto: la ragione sociale, se c''e''; altrimenti cognome e nome separati da uno spazio, senza spazi ai bordi; NULL se non c''e'' niente. La usano la colonna generata anagrafiche.soggetti.ragione_sociale_completa e la lista delle domande d''iscrizione (anagrafiche.vw_iscrizioni_lista), che mostra il nominativo dichiarato con la stessa regola. IMMUTABLE: lo pretende la colonna generata, che e'' STORED; cambiarne il risultato non ricalcola le righe dei soggetti che ci sono.';
```

</div>

---
{% include-markdown "signature-core.md" %}
