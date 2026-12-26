{% include-markdown "it/dbzero/config/manual/fn_email_log_aperto_agli_allegati.md" %}
# ⚙️ Funzione `fn_email_log_aperto_agli_allegati`

```sql
CREATE FUNCTION fn_email_log_aperto_agli_allegati(p_email_log_id bigint, p_email_outbox_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_email_log_aperto_agli_allegati(p_email_log_id bigint, p_email_outbox_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
BEGIN ATOMIC
 SELECT COALESCE(( SELECT (((o.stato)::text = 'READY'::text) AND
                 CASE
                     WHEN (fn_email_log_aperto_agli_allegati.p_email_outbox_id IS NULL) THEN (((l.stato)::text = 'PENDING'::text) AND (l.tentativi = 0))
                     ELSE (l.email_outbox_id = fn_email_log_aperto_agli_allegati.p_email_outbox_id)
                 END)
            FROM (config.email_log l
              JOIN config.email_outbox o ON ((o.id = l.email_outbox_id)))
           WHERE (l.id = fn_email_log_aperto_agli_allegati.p_email_log_id)), false) AS "coalesce";
END

COMMENT ON FUNCTION config.fn_email_log_aperto_agli_allegati(p_email_log_id bigint, p_email_outbox_id bigint)
IS 'Lettura del guard degli allegati (config.trgfn_email_allegato_guard_solo_bozza): a questa riga del registro delle mail si puo'' legare un allegato adesso? Con p_email_outbox_id NULL l''allegato nasce come copia sul registro, e passa solo se la riga non e'' mai stata tentata (PENDING, zero tentativi) ed e'' legata a una bozza in invio (READY): e'' l''istante della conferma, dopo il primo tentativo la storia e'' chiusa. Con p_email_outbox_id valorizzato l''allegato e'' quello di una bozza a cui si scrive la riga del registro, e passa solo se la riga e'' della stessa bozza e la bozza e'' in invio. Risponde un booleano, false anche per la riga che non esiste. SECURITY DEFINER: chi scrive l''allegato puo'' non vedere la riga del registro o la bozza sotto row level security, e il guard deciderebbe su un''assenza apparente. STABLE, non solleva.';
```

</div>

---
{% include-markdown "signature-core.md" %}
