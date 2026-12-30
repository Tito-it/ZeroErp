# ⚙️ Funzione `fn_conferma_mail_riparti`

```sql
CREATE FUNCTION fn_conferma_mail_riparti(p_ordine_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_conferma_mail_riparti(p_ordine_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_conferma_mail_riparti';
BEGIN
    -- Scopo: l'operatore fa ripartire la conferma per mail di un ordine del
    --   negozio rimasta fallita, per il processo o per la posta.
    PERFORM shop.fn_guard_scrittura_negozio(c_chi);

    PERFORM 1 FROM shop.carrelli k WHERE k.ordine_id = p_ordine_id FOR UPDATE;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'shop', c_chi,
        shop.fn_check_conferma_mail_ripartibile(p_ordine_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('ordine_id', p_ordine_id));

    UPDATE shop.carrelli
       SET conferma_stato = 'DA_FARE',
           conferma_email_id = NULL,
           conferma_tentativi = 0,
           conferma_ultimo_errore = NULL
     WHERE ordine_id = p_ordine_id;
END
$function$

COMMENT ON FUNCTION shop.fn_conferma_mail_riparti(p_ordine_id bigint)
IS 'Verbo dell''operatore: fa ripartire la conferma per mail di un ordine del negozio rimasta fallita. Vale per le due cause: il processo che ha esaurito i tentativi, e la posta che non ha consegnato la mail gia'' confermata. La conferma torna DA_FARE, i tentativi a zero, l''errore e la bozza si staccano: il processo ne scrive una nuova, e quella vecchia resta nel registro delle mail. Permesso: il livello di scrittura sul negozio (shop.fn_guard_scrittura_negozio). Che cosa lo ferma lo dice shop.fn_check_conferma_mail_ripartibile, di cui solleva il primo motivo: E_ORD_NOT_FOUND, E_SHOP_CONFERMA_NON_FALLITA. SECURITY DEFINER: shop.carrelli si scrive solo dai verbi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
