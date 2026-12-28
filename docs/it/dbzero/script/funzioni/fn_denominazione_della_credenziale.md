{% include-markdown "it/dbzero/script/manual/fn_denominazione_della_credenziale.md" %}
# ⚙️ Funzione `fn_denominazione_della_credenziale`

```sql
CREATE FUNCTION fn_denominazione_della_credenziale(p_auth_user_id integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_denominazione_della_credenziale(p_auth_user_id integer)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
BEGIN ATOMIC
 SELECT s.ragione_sociale_completa
    FROM ((anagrafiche.identita_digitali idg
      JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = idg.soggetto_ruolo_id)))
      JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)))
   WHERE (idg.auth_user_id = fn_denominazione_della_credenziale.p_auth_user_id)
   ORDER BY (idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo) DESC, idg.attivo DESC, idg.id
  LIMIT 1;
END

COMMENT ON FUNCTION script.fn_denominazione_della_credenziale(p_auth_user_id integer)
IS 'La ragione sociale completa del soggetto di una credenziale, per le variabili e il saluto delle email: quello della veste OPERATORE, poi delle vesti accese, a parita'' la piu'' vecchia. NULL se la credenziale non ha vesti o e'' NULL. SECURITY DEFINER: la chiedono anche le richieste anonime (il reset della password) e l''operatore che invita una persona con vesti su un''altra azienda, e sotto la row level security quelle vesti non si mostrerebbero. Rende un testo, non le vesti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
