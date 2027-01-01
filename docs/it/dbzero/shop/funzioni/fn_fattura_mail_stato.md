# ⚙️ Funzione `fn_fattura_mail_stato`

```sql
CREATE FUNCTION fn_fattura_mail_stato(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fattura_mail_stato(p_fattura_id bigint)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: i quattro campi della mail di una fattura, come li legge il
    --   cliente. Mai l'indirizzo. Non guarda chi chiede.
    SELECT jsonb_build_object(
               'mail_richiedibile', jsonb_array_length(m.motivi) = 0,
               'mail_motivo_key',   m.motivi -> 0 ->> 'reason_key',
               'mail_stato',        COALESCE(u.stato, 'NESSUNA'),
               'mail_data',         u.chiesta_at)
      FROM (SELECT shop.fn_check_fattura_mail_richiedibile(p_fattura_id) AS motivi) m
      LEFT JOIN LATERAL (
               SELECT CASE shop.fn_stato_invio(r.stato, r.email_id)
                          WHEN 'SPEDITA' THEN 'INVIATA'
                          WHEN 'FALLITA' THEN 'FALLITA'
                          ELSE 'IN_CORSO'
                      END AS stato,
                      r.chiesta_at
                 FROM shop.fatture_mail_richieste r
                WHERE r.fattura_id = p_fattura_id
                ORDER BY r.chiesta_at DESC, r.id DESC
                LIMIT 1) u ON true
$function$

COMMENT ON FUNCTION shop.fn_fattura_mail_stato(p_fattura_id bigint)
IS 'I quattro campi della mail di una fattura come li legge il cliente dell''area clienti, in jsonb: mail_richiedibile (vero se la richiesta si puo'' fare adesso), mail_motivo_key (la chiave del motivo quando non si puo'', da shop.fn_check_fattura_mail_richiedibile; altrimenti vuota), mail_stato (lo stato dell''ultima richiesta: NESSUNA se non ce n''e'', IN_CORSO se e'' da fare o partita senza esito, INVIATA se la posta l''ha spedita, FALLITA se il processo o la posta non ci sono riusciti; da shop.fn_stato_invio) e mail_data (quando e'' stata fatta l''ultima richiesta, o vuota). Non rende mai l''indirizzo. Non guarda chi chiede. La leggono shop.fn_fattura_componi e shop.fn_fattura_chiedi_mail. Interna. INVOKER: gira dentro le funzioni SECURITY DEFINER dell''area clienti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
