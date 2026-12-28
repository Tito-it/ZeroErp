{% include-markdown "it/dbzero/script/manual/fn_get_identita_soggetti_perimetro.md" %}
# ⚙️ Funzione `fn_get_identita_soggetti_perimetro`

```sql
CREATE FUNCTION fn_get_identita_soggetti_perimetro(p_identita_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_identita_soggetti_perimetro(p_identita_id bigint)
 RETURNS uuid[]
 LANGUAGE sql
 STABLE SECURITY DEFINER COST 5000
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: i soggetti che la veste CLIENTE puo' vedere: il suo, e quello
    --   dell'azienda che le concede l'accesso. NULL se la veste non e' CLIENTE o
    --   non e' utilizzabile oggi: nessuno.
    SELECT array_agg(sr.soggetto_id)
      FROM anagrafiche.identita_digitali idg
      JOIN anagrafiche.soggetti_ruoli sr
        ON sr.id IN (idg.soggetto_ruolo_id, idg.emittente_soggetto_ruolo_id)
     WHERE idg.id = p_identita_id
       AND idg.ruolo_applicativo = 'CLIENTE'::config.ruolo_applicativo
       AND script.fn_veste_utilizzabile(idg.id)
$function$

COMMENT ON FUNCTION script.fn_get_identita_soggetti_perimetro(p_identita_id bigint)
IS 'Il perimetro della veste CLIENTE come soggetti (anagrafiche.soggetti.id): il soggetto della veste e quello dell''azienda che le concede l''accesso. Risponde se l''identita'' e'' una veste CLIENTE utilizzabile oggi (script.fn_veste_utilizzabile); altrimenti NULL, cioe'' nessun soggetto. Non dipende dalla riga: la policy la passa a script.fn_scope_soggetto_perimetro in una sottoquery non correlata, valutata una volta per istruzione, e controlla da se'' che la sessione sia in veste CLIENTE. SECURITY DEFINER: legge la veste senza la row level security di chi la chiama. I conti della stessa veste li da'' script.fn_get_identita_ba_perimetro.';
```

</div>

---
{% include-markdown "signature-core.md" %}
