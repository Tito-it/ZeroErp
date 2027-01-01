# ⚙️ Funzione `fn_fattura_componi`

```sql
CREATE FUNCTION fn_fattura_componi(p_riga jsonb, p_dettaglio boolean)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_fattura_componi(p_riga jsonb, p_dettaglio boolean)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
    -- Scopo: una riga di shop.fn_fatture_del_cliente nella forma che esce
    --   dall'elenco e dal dettaglio. La riga la porta chi chiama, che ha gia'
    --   deciso che la veste la legge: qui non si rilegge il perimetro.
    WITH mov AS (
        -- I movimenti registrati della fattura. Il tipo segue il centro di
        -- riscossione, con la regola di «cassa» della base dei saldi
        -- (pagamenti.fn_get_importi_fatture): senza centro non e' denaro arrivato.
        SELECT v.id, v.data_effettiva AS data, round(v.importo, 2) AS importo,
               s.numero_rata,
               CASE WHEN k.id IS NULL       THEN 'ALTRO'
                    WHEN k.is_fondo_fattura THEN 'FONDO'
                    WHEN k.is_compensazione THEN 'COMPENSAZIONE'
                    ELSE 'PAGAMENTO' END AS tipo
          FROM pagamenti.vendite_movimenti v
          LEFT JOIN pagamenti.centri_riscossione k ON k.id = v.centro_riscossione_id
          LEFT JOIN vendite.fatture_scadenze s     ON s.id = v.scadenza_id
         WHERE p_dettaglio
           AND v.fattura_id = (p_riga ->> 'fattura_id')::bigint
           AND v.attivo IS TRUE
    )
    SELECT (p_riga - ARRAY['anno', 'serie', 'progressivo'])
           || jsonb_build_object(
                  'fornitura_indirizzo', (SELECT r.snapshot ->> 'display'
                                            FROM anagrafiche.clienti c
                                           CROSS JOIN LATERAL script.fn_resolve_indirizzo_documento(
                                                                  c.soggetto_ruolo_id, c.istanza_utility_id, 'FORNITURA') r
                                           WHERE c.id = (p_riga ->> 'cliente_id')::bigint),
                  -- La stessa lettura di shop.fn_fattura_pdf: il pulsante e il
                  -- download dicono lo stesso.
                  'pdf_disponibile',     pdf.c_e,
                  'pdf_motivo_key',      CASE WHEN NOT pdf.c_e
                                              THEN 'shop.documenti.pdf_reason.non_disponibile' END)
           || shop.fn_fattura_mail_stato(f.id)
           || CASE WHEN p_dettaglio THEN jsonb_build_object(
                  'imponibile',       round(f.imponibile_tot, 2),
                  'imposta',          round(f.imposta_tot, 2),
                  'totale_documento', round(f.totale_doc, 2),
                  'riepilogo_iva',    COALESCE((
                      SELECT jsonb_agg(jsonb_build_object(
                                 'aliquota',   q.aliquota_iva,
                                 'natura',     nt.codice,
                                 'imponibile', round(q.imponibile, 2),
                                 'imposta',    round(q.imposta, 2))
                             ORDER BY q.aliquota_iva NULLS LAST, q.id)
                        FROM vendite.fatture_riepiloghi_iva q
                        LEFT JOIN config.iva_natura nt ON nt.id = q.natura_id
                       WHERE q.fattura_id = f.id),
                      jsonb_build_array()),
                  'rate',             COALESCE((
                      SELECT jsonb_agg(jsonb_build_object(
                                 'numero_rata',   t.numero_rata,
                                 'rate_totali',   t.rate_totali,
                                 'data_scadenza', t.data_scadenza,
                                 'importo',       t.importo,
                                 'pagato',        t.pagato,
                                 'residuo',       t.residuo,
                                 'stato',         t.stato)
                             ORDER BY t.data_scadenza, t.numero_rata, t.scadenza_id)
                        FROM shop.fn_fatture_rate(ARRAY[f.id]) t),
                      jsonb_build_array()),
                  -- Il denaro arrivato, e cio' che ha chiuso un importo in altro
                  -- modo: il cliente non legge «pagamento» dove non ha pagato.
                  'pagamenti',        COALESCE((
                      SELECT jsonb_agg(jsonb_build_object(
                                 'data',        m.data,
                                 'importo',     m.importo,
                                 'numero_rata', m.numero_rata)
                             ORDER BY m.data, m.id)
                        FROM mov m
                       WHERE m.tipo = 'PAGAMENTO'),
                      jsonb_build_array()),
                  'altri_regolamenti', COALESCE((
                      SELECT jsonb_agg(jsonb_build_object(
                                 'data',        m.data,
                                 'importo',     m.importo,
                                 'numero_rata', m.numero_rata,
                                 'tipo',        m.tipo)
                             ORDER BY m.data, m.id)
                        FROM mov m
                       WHERE m.tipo <> 'PAGAMENTO'),
                      jsonb_build_array()))
              ELSE '{}'::jsonb END
      FROM vendite.fatture f
     CROSS JOIN LATERAL (SELECT EXISTS (SELECT 1
                                          FROM shop.fn_stampa_scaricabile('FATTURA', f.id, 'FATTURA_VENDITA')) AS c_e) pdf
     WHERE f.id = (p_riga ->> 'fattura_id')::bigint
$function$

COMMENT ON FUNCTION shop.fn_fattura_componi(p_riga jsonb, p_dettaglio boolean)
IS 'Una fattura nella forma che esce da shop.fn_fatture (p_dettaglio falso) e da shop.fn_fattura (vero), in jsonb. p_riga e'' una riga di shop.fn_fatture_del_cliente resa oggetto: chi chiama ha gia'' deciso che la veste la legge, e qui il perimetro non si rilegge. Rende la riga senza le chiavi d''ordinamento (fattura_id, numero, data, natura, natura_descrizione, cliente_id, utility_descrizione, valuta_codice, valuta_simbolo, totale, residuo, scaduto, scadenza, stato_pagamento, modalita_pagamento) e aggiunge: fornitura_indirizzo (il testo dell''indirizzo di fornitura del cliente, come negli ordini); pdf_disponibile (vero se c''e'' una stampa che il cliente puo'' scaricare con shop.fn_fattura_pdf: shop.fn_stampa_scaricabile) e pdf_motivo_key (la chiave del motivo quando non c''e''); mail_richiedibile, mail_motivo_key, mail_stato, mail_data (shop.fn_fattura_mail_stato). Col dettaglio anche: imponibile, imposta, totale_documento dalla testata; riepilogo_iva (aliquota, natura se c''e'', imponibile, imposta); rate (numero_rata, rate_totali, data_scadenza, importo, pagato, residuo, stato: shop.fn_fatture_rate); pagamenti (il denaro arrivato: data, importo, numero_rata se il movimento e'' su una rata) e altri_regolamenti (cio'' che ha chiuso un importo senza denaro: data, importo, numero_rata, tipo FONDO, COMPENSAZIONE o ALTRO). I movimenti sono quelli registrati e attivi; e'' «pagamento» il movimento di un centro di riscossione che non e'' un fondo ne'' una compensazione, come nella base dei saldi, e senza centro e'' ALTRO. Importi a due decimali. Non rende l''importo «in lavorazione». Interna. INVOKER: gira dentro le funzioni SECURITY DEFINER dell''area clienti.';
```

</div>

---
{% include-markdown "signature-core.md" %}
