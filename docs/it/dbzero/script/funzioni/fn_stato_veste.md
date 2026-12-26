{% include-markdown "it/dbzero/script/manual/fn_stato_veste.md" %}
# ⚙️ Funzione `fn_stato_veste`

```sql
CREATE FUNCTION fn_stato_veste(p_identita_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_stato_veste(p_identita_id bigint)
 RETURNS TABLE(stato text, token_scade_at timestamp with time zone)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT
         CASE
             WHEN idg.attivo THEN 'ATTIVO'::text
             WHEN (idg.revocata_at IS NOT NULL) THEN 'REVOCATA'::text
             WHEN (tk.scade_at IS NULL) THEN 'DISATTIVO'::text
             WHEN ((idg.invito_inviato_at IS NOT NULL) AND (idg.invito_inviato_at >= tk.emesso_at)) THEN 'PENDING'::text
             ELSE 'NON_SPEDITO'::text
         END AS "case",
     tk.scade_at
    FROM (anagrafiche.identita_digitali idg
      CROSS JOIN LATERAL config.fn_invito_pendente_della_veste(idg.id) tk(scade_at, emesso_at))
   WHERE (idg.id = fn_stato_veste.p_identita_id);
END

COMMENT ON FUNCTION script.fn_stato_veste(p_identita_id bigint)
IS 'Lo stato di una veste: ATTIVO (accesa), REVOCATA (spenta dall''amministratore, porta revocata_at: non si riaccende finche'' un nuovo invito non toglie il segno, anche se un token e'' in volo), PENDING (spenta, invito pendente e la sua email partita: invito_inviato_at non precede l''emissione del token), NON_SPEDITO (spenta, invito pendente, email di quel token non partita), DISATTIVO (spenta, nessun invito pendente). L''invito pendente lo legge config.fn_invito_pendente_della_veste (i token della veste non usati e non scaduti). token_scade_at = scadenza del token pendente piu'' lontano, anche per una veste REVOCATA. Zero righe per un id assente. La leggono anagrafiche.vw_accessi_altri e il backend, per lo stato degli accessi nelle schede. STABLE, INVOKER: la veste la vede chi ha l''azienda nel perimetro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
