{% include-markdown "it/dbzero/shop/manual/vw_richieste_prezzo_lista.md" %}
# 🔍 View `vw_richieste_prezzo_lista`

> 📝 **Descrizione**
>
> Le richieste di prezzo del negozio dell'area clienti, per l'operatore: una riga per riga di un carrello aperto di cui il cliente ha chiesto il prezzo. Sorgente della lista configurabile shop.richieste_prezzo. Colonne: riga_id, carrello_id; il cliente (cliente_id, cliente_ragione_sociale) e la sua azienda (emittente_soggetto_ruolo_id, emittente_ragione_sociale: quella del suo conto); l'articolo (articolo_id, articolo_codice, articolo_descrizione), l'unita' e la quantita' chieste (uom_id, uom_codice, quantita), che dalla richiesta in poi sono ferme; prezzo_chiesto_at; stato, lo stesso che legge il cliente (shop.fn_richiesta_prezzo_stato: IN_ATTESA, RISPOSTA, RIFIUTATA, SCADUTA, e PRONTA quando il listino ha cominciato a dare un prezzo); la risposta (risposta_prezzo per unita' della riga, senza IVA; risposta_valida_fino, risposta_at) o il rifiuto (rifiuto_motivo, rifiuto_at), e chi ha deciso (risposta_da_auth_user_id, risposta_da); l'avviso per mail al cliente (avviso_stato, avviso_tentativi, avviso_ultimo_errore); le sei colonne dei motivi delle azioni rispondi, rifiuta e fai ripartire l'avviso, vuote se l'azione e' ammessa, prese da shop.vw_richieste_prezzo_azioni. Una richiesta esce dalla lista quando il cliente conferma il carrello, toglie la riga o ne cambia la quantita'. security_invoker: decide la row level security dei carrelli, che passa dai clienti dell'azienda dell'operatore.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW shop.vw_richieste_prezzo_lista
WITH (security_invoker=true) AS
SELECT r.id AS riga_id,
    r.carrello_id,
    k.cliente_id,
    s_cl.ragione_sociale_completa AS cliente_ragione_sociale,
    ef.emittente_soggetto_ruolo_id,
    s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
    r.articolo_id,
    a.codice AS articolo_codice,
    a.descrizione AS articolo_descrizione,
    r.uom_id,
    um.codice AS uom_codice,
    r.quantita,
    r.prezzo_chiesto_at,
    st.stato,
    r.risposta_prezzo,
    r.risposta_valida_fino,
    r.risposta_at,
    r.rifiuto_motivo,
    r.rifiuto_at,
    r.risposta_da_auth_user_id,
    cr.username AS risposta_da,
    az.avviso_stato,
    az.avviso_tentativi,
    az.avviso_ultimo_errore,
    az.risposta_blocco_reason,
    az.risposta_blocco_reason_key,
    az.rifiuto_blocco_reason,
    az.rifiuto_blocco_reason_key,
    az.avviso_riparti_blocco_reason,
    az.avviso_riparti_blocco_reason_key
   FROM ((((((((((((shop.carrelli_righe r
     JOIN shop.carrelli k ON (((k.id = r.carrello_id) AND ((k.stato)::text = 'APERTO'::text))))
     JOIN shop.vw_richieste_prezzo_azioni az ON ((az.riga_id = r.id)))
     JOIN anagrafiche.clienti c ON ((c.id = k.cliente_id)))
     JOIN anagrafiche.soggetti_ruoli sr_cl ON ((sr_cl.id = c.soggetto_ruolo_id)))
     JOIN anagrafiche.soggetti s_cl ON ((s_cl.id = sr_cl.soggetto_id)))
     JOIN catalogo.articoli a ON ((a.id = r.articolo_id)))
     JOIN catalogo.unita_misura um ON ((um.id = r.uom_id)))
     CROSS JOIN LATERAL ( SELECT script.fn_get_ba_emittente_sr_id_installazione(c.billing_account_id) AS emittente_soggetto_ruolo_id) ef)
     LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON ((sr_ef.id = ef.emittente_soggetto_ruolo_id)))
     LEFT JOIN anagrafiche.soggetti s_ef ON ((s_ef.id = sr_ef.soggetto_id)))
     LEFT JOIN script.fn_credenziali() cr(auth_user_id, username, email, nome, cognome, is_active, last_login) ON ((cr.auth_user_id = r.risposta_da_auth_user_id)))
     CROSS JOIN LATERAL ( SELECT shop.fn_richiesta_prezzo_stato(r.id) AS stato) st)
  WHERE (r.prezzo_chiesto_at IS NOT NULL);
```

</div>


---
{% include-markdown "signature-core.md" %}
