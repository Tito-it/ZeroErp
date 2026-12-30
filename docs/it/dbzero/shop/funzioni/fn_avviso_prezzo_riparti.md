# ⚙️ Funzione `fn_avviso_prezzo_riparti`

```sql
CREATE FUNCTION fn_avviso_prezzo_riparti(p_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_avviso_prezzo_riparti(p_riga_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    c_chi CONSTANT text := 'shop.fn_avviso_prezzo_riparti';
BEGIN
    -- Scopo: l'operatore fa ripartire l'avviso al cliente di una risposta o
    --   di un rifiuto al prezzo, rimasto fallito.
    PERFORM script.fn_guard_azione(script.fn_utente_di_sessione(c_chi), 'rispondi_prezzo_negozio');

    PERFORM 1 FROM shop.carrelli_righe r WHERE r.id = p_riga_id FOR UPDATE;

    PERFORM script.fn_raise_primo_motivo_se_presente(
        'shop', c_chi,
        shop.fn_check_avviso_prezzo_ripartibile(p_riga_id),
        NULL,
        NULL::uuid,
        jsonb_build_object('riga_id', p_riga_id));

    UPDATE shop.carrelli_righe
       SET avviso_stato = 'DA_FARE',
           avviso_email_id = NULL,
           avviso_tentativi = 0,
           avviso_ultimo_errore = NULL
     WHERE id = p_riga_id;
END
$function$

COMMENT ON FUNCTION shop.fn_avviso_prezzo_riparti(p_riga_id bigint)
IS 'Verbo dell''operatore: fa ripartire l''avviso per mail con cui il cliente sa che la sua richiesta di prezzo ha una risposta o un rifiuto, rimasto fallito per il processo o per la posta. L''avviso torna DA_FARE, i tentativi a zero, l''errore e la bozza si staccano. Permesso: l''azione rispondi_prezzo_negozio, la stessa di chi risponde. Che cosa lo ferma lo dice shop.fn_check_avviso_prezzo_ripartibile, di cui solleva il primo motivo: E_SHOP_RIGA_NON_TROVATA, E_SHOP_AVVISO_NON_FALLITO. SECURITY DEFINER: shop.carrelli_righe si scrive solo dai verbi.';
```

</div>

---
{% include-markdown "signature-core.md" %}
