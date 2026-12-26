{% include-markdown "it/dbzero/script/manual/fn_porta_dell_indirizzo.md" %}
# ⚙️ Funzione `fn_porta_dell_indirizzo`

```sql
CREATE FUNCTION fn_porta_dell_indirizzo(p_indirizzo text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_porta_dell_indirizzo(p_indirizzo text)
 RETURNS TABLE(porta_id bigint, emittente_soggetto_ruolo_id bigint, indirizzo character varying, url character varying, percorso text)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT p.id,
     p.emittente_soggetto_ruolo_id,
     p.indirizzo,
     p.url,
     COALESCE("substring"((p.url)::text, '^[a-z]+://[^/]+(/.*)$'::text), ''::text) AS "coalesce"
    FROM (anagrafiche.emittenti_fiscali_porte p
      CROSS JOIN ( SELECT script.fn_porta_indirizzo_canonico(fn_porta_dell_indirizzo.p_indirizzo) AS canonico) r)
   WHERE (p.attivo AND ((r.canonico = (p.indirizzo)::text) OR ("left"(r.canonico, (length((p.indirizzo)::text) + 1)) = ((p.indirizzo)::text || '/'::text))))
   ORDER BY (length((p.indirizzo)::text)) DESC
  LIMIT 1;
END

COMMENT ON FUNCTION script.fn_porta_dell_indirizzo(p_indirizzo text)
IS 'La porta da cui arriva una richiesta: l''indirizzo (host, o host piu'' percorso) si porta nella forma canonica (script.fn_porta_indirizzo_canonico) e si confronta con le porte accese di anagrafiche.emittenti_fiscali_porte; combacia una porta uguale, o un prefisso che finisce a una barra, e fra piu'' porte vince la piu'' lunga. Rende una riga (la porta, la sua azienda, la chiave indirizzo, l''url pubblico, il percorso) o nessuna, se nessuna porta accesa combacia o l''indirizzo non ha una forma valida. Il percorso e'' quello dell''url pubblico, con le maiuscole scritte dal super admin («/Rossi»; vuoto per una porta solo host), anche quando la richiesta lo scrive in un''altra grafia: il confronto non guarda le maiuscole, la base della pagina e i link usano la grafia della porta. Sede unica della regola: la leggono script.fn_vesti_della_porta, anagrafiche.fn_registra_iscrizione (l''azienda di una domanda d''iscrizione) e il backend (la base della pagina, i link che nascono da una richiesta, che si scrivono con l''url della porta e mai con l''host grezzo). Si chiama anche senza utente in sessione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
