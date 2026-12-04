# ⚙️ Funzione `fn_azienda_della_porta`

```sql
CREATE FUNCTION fn_azienda_della_porta(p_indirizzo text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_azienda_della_porta(p_indirizzo text)
 RETURNS bigint
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT p.emittente_soggetto_ruolo_id
    FROM (anagrafiche.emittenti_fiscali_porte p
      CROSS JOIN ( SELECT script.fn_porta_indirizzo_canonico(fn_azienda_della_porta.p_indirizzo) AS canonico) r)
   WHERE (p.attivo AND ((r.canonico = (p.indirizzo)::text) OR ("left"(r.canonico, (length((p.indirizzo)::text) + 1)) = ((p.indirizzo)::text || '/'::text))))
   ORDER BY (length((p.indirizzo)::text)) DESC
  LIMIT 1;
END

COMMENT ON FUNCTION script.fn_azienda_della_porta(p_indirizzo text)
IS 'L''azienda (emittente_soggetto_ruolo_id) della porta da cui arriva una richiesta. L''indirizzo si porta nella forma canonica (script.fn_porta_indirizzo_canonico) e si confronta con le porte accese di anagrafiche.emittenti_fiscali_porte: combacia una porta uguale, o un prefisso che finisce a una barra; fra piu'' porte vince la piu'' lunga. NULL se nessuna porta accesa combacia, o se l''indirizzo non ha una forma valida. La chiama script.fn_vesti_della_porta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
