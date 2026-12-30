# ⚙️ Funzione `fn_stato_invio`

```sql
CREATE FUNCTION fn_stato_invio(p_stato character varying, p_email_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_stato_invio(p_stato character varying, p_email_id bigint)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: DA_FARE, IN_INVIO, SPEDITA o FALLITA. Finche' il processo non ha
    --   confermato la bozza parla la colonna; dopo parla la bozza, che e' la
    --   sede dell'esito della posta.
    SELECT CASE
             WHEN p_stato IS DISTINCT FROM 'IN_INVIO' THEN p_stato::text
             ELSE COALESCE(
                      (SELECT CASE WHEN o.stato IN ('SENT', 'SIMULATA') THEN 'SPEDITA'
                                   WHEN o.stato = 'READY' THEN 'IN_INVIO'
                                   ELSE 'FALLITA'
                              END
                         FROM config.email_outbox o
                        WHERE o.id = p_email_id),
                      'FALLITA')
           END
$function$

COMMENT ON FUNCTION shop.fn_stato_invio(p_stato character varying, p_email_id bigint)
IS 'A che punto e'' una mail del negozio (la conferma di un ordine, l''avviso di una risposta al prezzo), per chi la guarda: DA_FARE, IN_INVIO, SPEDITA, FALLITA; vuoto se non c''e'' niente da mandare. Riceve lo stato che il processo ha scritto (shop.carrelli.conferma_stato, shop.carrelli_righe.avviso_stato) e la bozza. DA_FARE e FALLITA sono del processo, e si rendono come sono. IN_INVIO vuol dire che il processo ha confermato la bozza: da li'' in poi parla config.email_outbox, la sede dell''esito della posta. Bozza spedita o simulata: SPEDITA; in invio: IN_INVIO; tornata in bozza perche'' la posta ha esaurito i tentativi, annullata o non piu'' presente: FALLITA. SECURITY DEFINER: la bozza e'' personale dell''utente tecnico del processo, e l''operatore che guarda l''ordine non la legge; esce il solo stato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
