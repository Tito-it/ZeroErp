{% include-markdown "it/dbzero/script/manual/fn_like_letterale.md" %}
# ⚙️ Funzione `fn_like_letterale`

```sql
CREATE FUNCTION fn_like_letterale(p_testo text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_like_letterale(p_testo text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
RETURN replace(replace(replace(p_testo, '\'::text, '\\'::text), '%'::text, '\%'::text), '_'::text, '\_'::text)

COMMENT ON FUNCTION script.fn_like_letterale(p_testo text)
IS 'Il testo come letterale dentro un pattern LIKE o ILIKE: la barra rovescia, il segno di percentuale e il trattino basso ricevono la barra rovescia davanti, che e'' il carattere di escape di default. Chi chiama scrive i propri jolly attorno al risultato (''%'' || script.fn_like_letterale(termine) || ''%'') e non dichiara ESCAPE. NULL resta NULL. Sede unica della regola «il termine digitato si cerca com''e''»: la chiamano script.fn_search_stradario, script.fn_search_stradario_generale e script.fn_search_soggetti_universale.';
```

</div>

---
{% include-markdown "signature-core.md" %}
