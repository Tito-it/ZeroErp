{% include-markdown "it/dbzero/script/manual/fn_messaggio_errore_riga.md" %}
# ⚙️ Funzione `fn_messaggio_errore_riga`

```sql
CREATE FUNCTION fn_messaggio_errore_riga(p_codice text, p_lingua text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_messaggio_errore_riga(p_codice text, p_lingua text DEFAULT NULL::text)
 RETURNS TABLE(id bigint, messaggio text, causa text, soluzione text)
 LANGUAGE sql
 STABLE ROWS 1
BEGIN ATOMIC
 SELECT m.id,
     m.messaggio,
     m.causa,
     m.soluzione
    FROM (config.messaggi_errore m
      CROSS JOIN ( SELECT COALESCE(NULLIF(fn_messaggio_errore_riga.p_lingua, ''::text), NULLIF(current_setting('myapp.user_language'::text, true), ''::text), 'it'::text) AS lingua) l)
   WHERE ((m.codice = fn_messaggio_errore_riga.p_codice) AND ((m.lingua = l.lingua) OR (m.lingua = 'it'::text)))
   ORDER BY (m.lingua = l.lingua) DESC
  LIMIT 1;
END

COMMENT ON FUNCTION script.fn_messaggio_errore_riga(p_codice text, p_lingua text)
IS 'La riga di config.messaggi_errore di un codice, nella lingua chiesta; senza lingua, in quella di sessione (myapp.user_language); se la traduzione non c''e'', in italiano. La riga vince intera: una causa o una soluzione mancante nella traduzione resta NULL, non si prende dall''italiano. Codice fuori catalogo: nessuna riga. Il messaggio e'' il modello, coi segnaposto: lo compone script.fn_messaggio_errore_composto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
