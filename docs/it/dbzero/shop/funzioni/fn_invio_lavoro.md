{% include-markdown "it/dbzero/shop/manual/fn_invio_lavoro.md" %}
# ⚙️ Funzione `fn_invio_lavoro`

```sql
CREATE FUNCTION fn_invio_lavoro(p_limite integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_invio_lavoro(p_limite integer DEFAULT 50)
 RETURNS TABLE(tipo text, id bigint, emittente_fiscale_id bigint, cliente_id bigint, soggetto_ruolo_id bigint, destinatario character varying, email_id bigint, tentativi integer, ordine_id bigint, ordine_numero character varying, esito text, articolo_codice character varying, articolo_descrizione character varying, quantita numeric, uom_codice character varying, prezzo numeric, valido_fino date, motivo text, fattura_id bigint, fattura_numero character varying, documento_generato_id bigint)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
DECLARE
    c_chi CONSTANT text := 'shop.fn_invio_lavoro';
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE;
BEGIN
    -- Scopo: le mail del negozio che il processo deve ancora mandare, per le
    --   aziende che la sua identita' serve. Le piu' vecchie prima.
    v_utente := shop.fn_guard_processo_invio(c_chi);

    RETURN QUERY
    WITH lavoro AS (
        SELECT 'CONFERMA'::text AS tipo, k.id, k.cliente_id,
               k.conferma_email_id AS email_id, k.conferma_tentativi AS tentativi,
               k.confermato_at AS quando, k.ordine_id, NULL::bigint AS riga_id, NULL::bigint AS fattura_id
          FROM shop.carrelli k
         WHERE k.conferma_stato = 'DA_FARE'
        UNION ALL
        SELECT 'AVVISO'::text, r.id, k.cliente_id,
               r.avviso_email_id, r.avviso_tentativi,
               COALESCE(r.risposta_at, r.rifiuto_at), NULL::bigint, r.id, NULL::bigint
          FROM shop.carrelli_righe r
          JOIN shop.carrelli k ON k.id = r.carrello_id
         WHERE r.avviso_stato = 'DA_FARE'
           AND k.stato = 'APERTO'
        UNION ALL
        -- La richiesta di mail di una fattura: l'azienda e' quella della
        -- fattura, il destinatario quello del cliente del suo conto.
        SELECT 'FATTURA'::text, q.id, c.id,
               q.email_id, q.tentativi,
               q.chiesta_at, NULL::bigint, NULL::bigint, q.fattura_id
          FROM shop.fatture_mail_richieste q
          JOIN vendite.fatture f ON f.id = q.fattura_id
          JOIN anagrafiche.clienti c ON c.billing_account_id = f.billing_account_id
         WHERE q.stato = 'DA_FARE'
    )
    SELECT l.tipo, l.id,
           COALESCE(o.emittente_fiscale_id, fe.id, x.emittente_fiscale_id),
           l.cliente_id, x.soggetto_ruolo_id,
           -- Fra i predefiniti di istanza, ruolo e soggetto, il primo con una
           -- mail (script.fn_contatto_predefinito_con_email). Non
           -- script.fn_get_contatto_default: li' un predefinito senza mail
           -- vince lo stesso, e qui nessuno vedrebbe il campo vuoto.
           (SELECT pe.email
              FROM script.fn_contatto_predefinito_con_email(
                       x.soggetto_id, x.soggetto_ruolo_id, x.istanza_utility_id) pe),
           l.email_id, l.tentativi, l.ordine_id, o.numero,
           CASE WHEN r.risposta_at IS NOT NULL THEN 'RISPOSTA'
                WHEN r.rifiuto_at  IS NOT NULL THEN 'RIFIUTO'
           END,
           a.codice, a.descrizione, r.quantita, u.codice,
           r.risposta_prezzo, r.risposta_valida_fino, r.rifiuto_motivo,
           l.fattura_id,
           vendite.fn_numero_documento_fattura(f.numero, f.serie),
           -- La stampa che il cliente scaricherebbe: il processo la allega, e
           -- non ne produce una. Vuota se non c'e' piu' una stampa che esce.
           (SELECT s.documento_generato_id
              FROM shop.fn_stampa_scaricabile('FATTURA', l.fattura_id, 'FATTURA_VENDITA') s)
      FROM lavoro l
     CROSS JOIN LATERAL shop.fn_cliente_contesto(l.cliente_id) x
      LEFT JOIN vendite.ordini o ON o.id = l.ordine_id
      LEFT JOIN shop.carrelli_righe r ON r.id = l.riga_id
      LEFT JOIN catalogo.articoli a ON a.id = r.articolo_id
      LEFT JOIN catalogo.unita_misura u ON u.id = r.uom_id
      LEFT JOIN vendite.fatture f ON f.id = l.fattura_id
      LEFT JOIN anagrafiche.emittenti_fiscali fe ON fe.soggetto_ruolo_id = f.emittente_soggetto_ruolo_id
     WHERE script.fn_check_user_emittente_scope(
               v_utente, COALESCE(o.emittente_fiscale_id, fe.id, x.emittente_fiscale_id))
     ORDER BY l.quando, l.tipo, l.id
     LIMIT GREATEST(COALESCE(p_limite, 50), 1);
END
$function$

COMMENT ON FUNCTION shop.fn_invio_lavoro(p_limite integer)
IS 'Il lavoro del processo invia_conferme_negozio: le mail dell''area clienti ancora da mandare, per le aziende del perimetro della sua identita'' (script.fn_check_user_emittente_scope), le piu'' vecchie prima, al massimo p_limite. Tre tipi. CONFERMA: un carrello confermato la cui conferma e'' DA_FARE; id e'' il carrello, con ordine_id e ordine_numero, e l''azienda e'' quella dell''ordine. AVVISO: la riga di un carrello aperto la cui richiesta di prezzo ha avuto una risposta o un rifiuto, col suo avviso DA_FARE; id e'' la riga, con esito (RISPOSTA, RIFIUTO), articolo, quantita'', unita'', prezzo e scadenza della risposta, motivo del rifiuto. FATTURA: una richiesta DA_FARE con cui il cliente ha chiesto per mail una sua fattura (shop.fatture_mail_richieste); id e'' la richiesta, con fattura_id, fattura_numero (gia'' composto con la serie) e documento_generato_id, la stampa che il cliente scaricherebbe (shop.fn_stampa_scaricabile) e che la mail allega; vuoto se la fattura non ha piu'' una stampa che puo'' uscire, e allora il tentativo e'' fallito: il processo non ne produce una. L''azienda e'' quella della fattura, il cliente quello del suo conto. Per tutti e tre: cliente_id, soggetto_ruolo_id del cliente, destinatario (la posta del primo contatto predefinito che ne ha una, nell''ordine istanza, ruolo, soggetto, letta da script.fn_contatto_predefinito_con_email; vuoto se nessuno ce l''ha. Un contatto non predefinito non si sceglie), email_id (la bozza gia'' creata in un giro precedente, da cui ripartire) e tentativi. Non c''e'' una coda: il lavoro e'' lo stato scritto sul carrello, sulla riga e sulla richiesta. Solo il processo: ogni altro E_PERMESSO_NEGATO. SECURITY DEFINER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
