# ⚙️ Funzione `fn_carrello_righe_calcolate`

```sql
CREATE FUNCTION fn_carrello_righe_calcolate(p_carrello_id bigint, p_billing_account_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_emittente_fiscale_id bigint, p_soggetto_id uuid, p_data date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_carrello_righe_calcolate(p_carrello_id bigint, p_billing_account_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_emittente_fiscale_id bigint, p_soggetto_id uuid, p_data date)
 RETURNS TABLE(riga_id bigint, articolo_id uuid, uom_id bigint, quantita numeric, stato text, motivo_key text, imponibile numeric, aliquota numeric, prezzo_con_iva numeric, ordinabile boolean, omaggio boolean, richiedibile boolean, modificabile boolean, e_kit boolean, fattore numeric, quantita_base numeric, prezzo_base numeric, importo_pieno numeric, iva_id integer, origine_prezzo character varying, listino_versione_id bigint, listino_riga_id bigint, resolver_context jsonb, prezzo_chiesto_at timestamp with time zone, risposta_valida_fino date, rifiuto_motivo text)
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: le righe di un carrello come stanno alla data: lo stato, il
    --   prezzo che vale, l'importo. Lo stato e' il primo che si verifica.
    SELECT r.id, r.articolo_id, r.uom_id, r.quantita,
           s.stato,
           CASE WHEN s.stato IN ('NON_VENDIBILE', 'RISPOSTA') THEN NULL ELSE p.motivo_key END,
           e.imponibile,
           e.aliquota,
           round(e.imponibile * (1 + e.aliquota / 100), 2),
           s.stato IN ('PRONTA', 'RISPOSTA'),
           s.stato = 'PRONTA' AND p.omaggio,
           s.stato IN ('SENZA_PREZZO', 'SCADUTA') AND coalesce(p.richiedibile, false),
           s.stato IN ('PRONTA', 'NON_ORDINABILE', 'SENZA_PREZZO'),
           coalesce(p.e_kit, a.is_composito),
           u.fattore,
           b.quantita_base,
           b.prezzo_base,
           script.fn_imponibile_riga(b.quantita_base, b.prezzo_base, 0::numeric),
           p.iva_id,
           CASE WHEN s.stato = 'RISPOSTA' THEN 'MANUALE' ELSE p.origine_prezzo END,
           CASE WHEN s.stato = 'PRONTA' THEN p.listino_versione_id END,
           CASE WHEN s.stato = 'PRONTA' THEN p.listino_riga_id END,
           CASE WHEN s.stato = 'PRONTA' THEN p.resolver_context END,
           r.prezzo_chiesto_at, r.risposta_valida_fino, r.rifiuto_motivo
      FROM shop.carrelli_righe r
      JOIN catalogo.articoli a ON a.id = r.articolo_id
      -- L'articolo si vede ancora?
      LEFT JOIN LATERAL shop.fn_articoli_in_vista(
                    p_emittente_soggetto_ruolo_id, p_utility_id, r.articolo_id) v ON true
      -- L'unita' della riga e' ancora una sua unita' di vendita?
      LEFT JOIN LATERAL (SELECT uv.fattore
                           FROM shop.fn_unita_vendita(r.articolo_id, p_data) uv
                          WHERE uv.uom_id = r.uom_id) u ON true
      LEFT JOIN LATERAL shop.fn_prezzo(
                    r.articolo_id, r.uom_id,
                    p_billing_account_id, p_utility_id,
                    p_emittente_soggetto_ruolo_id, p_emittente_fiscale_id,
                    p_soggetto_id, v.omaggio, p_data) p
             ON v.articolo_id IS NOT NULL AND u.fattore IS NOT NULL
     CROSS JOIN LATERAL (
            SELECT CASE
                       WHEN v.articolo_id IS NULL OR u.fattore IS NULL THEN 'NON_VENDIBILE'
                       WHEN p.ordinabile                               THEN 'PRONTA'
                       WHEN p.motivo_key IN ('zero_non_omaggio', 'iva_assente')
                                                                       THEN 'NON_ORDINABILE'
                       WHEN r.rifiuto_at IS NOT NULL                   THEN 'RIFIUTATA'
                       WHEN r.risposta_valida_fino >= p_data           THEN 'RISPOSTA'
                       WHEN r.risposta_at IS NOT NULL                  THEN 'SCADUTA'
                       WHEN r.prezzo_chiesto_at IS NOT NULL            THEN 'IN_ATTESA'
                       ELSE 'SENZA_PREZZO'
                   END AS stato) s
     -- Il prezzo che vale: la risposta dell'operatore, o il risolutore.
     CROSS JOIN LATERAL (
            SELECT CASE WHEN s.stato = 'RISPOSTA' THEN r.risposta_prezzo ELSE p.imponibile END AS imponibile,
                   CASE WHEN s.stato = 'RISPOSTA' THEN p.iva_aliquota    ELSE p.aliquota   END AS aliquota) e
     -- Come li porta la riga d'ordine: quantita' e prezzo nell'unita' base.
     CROSS JOIN LATERAL (
            SELECT round(r.quantita * u.fattore, 6)   AS quantita_base,
                   round(e.imponibile / u.fattore, 6) AS prezzo_base) b
     WHERE r.carrello_id = p_carrello_id
$function$

COMMENT ON FUNCTION shop.fn_carrello_righe_calcolate(p_carrello_id bigint, p_billing_account_id bigint, p_utility_id integer, p_emittente_soggetto_ruolo_id bigint, p_emittente_fiscale_id bigint, p_soggetto_id uuid, p_data date)
IS 'Le righe di un carrello del negozio come stanno a una data: sede unica dello stato, del prezzo che vale e dell''importo, letta dal carrello a video e dalla conferma. stato, il primo che si verifica: NON_VENDIBILE (l''articolo non si vede piu'', shop.fn_articoli_in_vista, o l''unita'' della riga non e'' piu'' una sua unita'' di vendita, shop.fn_unita_vendita); PRONTA (shop.fn_prezzo da'' un prezzo ordinabile, anche se la riga ha una richiesta); NON_ORDINABILE (zero senza omaggio, IVA assente); RIFIUTATA; RISPOSTA (prezzo dell''operatore non scaduto); SCADUTA (risposta_valida_fino precede la data); IN_ATTESA (prezzo chiesto, nessun esito); SENZA_PREZZO. Il prezzo che vale e'' la risposta dell''operatore per RISPOSTA, altrimenti quello di shop.fn_prezzo, per una unita'' della riga. ordinabile: PRONTA o RISPOSTA. richiedibile: SENZA_PREZZO o SCADUTA, se shop.fn_prezzo dice che si chiede. modificabile (quantita'' e unita''): PRONTA, NON_ORDINABILE, SENZA_PREZZO. Per chi scrive l''ordine: fattore, quantita_base (quantita'' per fattore, a sei decimali) e prezzo_base (il prezzo diviso il fattore, a sei decimali: la riga d''ordine moltiplica il prezzo per la quantita'' base), importo_pieno (script.fn_imponibile_riga, non arrotondato), iva_id, origine_prezzo (MANUALE per RISPOSTA) e i riferimenti di listino. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
