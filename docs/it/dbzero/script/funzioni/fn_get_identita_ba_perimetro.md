{% include-markdown "it/dbzero/script/manual/fn_get_identita_ba_perimetro.md" %}
# ⚙️ Funzione `fn_get_identita_ba_perimetro`

```sql
CREATE FUNCTION fn_get_identita_ba_perimetro(p_identita_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_identita_ba_perimetro(p_identita_id bigint)
 RETURNS bigint[]
 LANGUAGE sql
 STABLE SECURITY DEFINER COST 5000
 SET search_path TO 'pg_catalog', 'pg_temp'
BEGIN ATOMIC
 SELECT script.fn_conti_soggetto_ruolo_azienda(idg.soggetto_ruolo_id, idg.emittente_soggetto_ruolo_id) AS fn_conti_soggetto_ruolo_azienda
    FROM anagrafiche.identita_digitali idg
   WHERE ((idg.id = fn_get_identita_ba_perimetro.p_identita_id) AND (idg.ruolo_applicativo = 'CLIENTE'::config.ruolo_applicativo) AND script.fn_veste_utilizzabile(idg.id));
END

COMMENT ON FUNCTION script.fn_get_identita_ba_perimetro(p_identita_id bigint)
IS 'Il perimetro della veste CLIENTE: i conti (anagrafiche.billing_account) del suo soggetto-ruolo con la sua azienda, da script.fn_conti_soggetto_ruolo_azienda. Risponde se l''identita'' e'' una veste CLIENTE utilizzabile oggi (script.fn_veste_utilizzabile); altrimenti NULL, cioe'' nessun conto. Un array vuoto vuol dire lo stesso. Non dipende dalla riga: la policy la passa a script.fn_scope_ba_perimetro in una sottoquery non correlata, valutata una volta per istruzione. La policy le passa l''identita'' della sessione (app.current_identita_id) e controlla da se'' che la sessione sia in veste CLIENTE. SECURITY DEFINER: legge la veste senza la RLS di chi la chiama. Il fornitore ha il suo perimetro, script.fn_get_identita_sr_perimetro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
