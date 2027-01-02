# ⚙️ Funzione `fn_ordine_componi`

```sql
CREATE FUNCTION fn_ordine_componi(p_chi text, p_ordine_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.fn_ordine_componi(p_chi text, p_ordine_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_t   record;
    v_out jsonb;
BEGIN
    -- Scopo: un ordine che la veste legge, nella forma che esce dal
    --   dettaglio e dalla conferma del carrello.
    SELECT * INTO v_t FROM shop.fn_ordini_del_cliente(p_chi, p_ordine_id);
    IF NOT FOUND OR p_ordine_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'shop', p_chi, 'E_ORD_NOT_FOUND',
            jsonb_build_object('campo', 'ordine_id', 'ordine_id', p_ordine_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    SELECT jsonb_build_object(
               'ordine_id',           v_t.ordine_id,
               'numero',              v_t.numero,
               'data',                v_t.data,
               'stato',               v_t.stato,
               'stato_descrizione',   v_t.stato_descrizione,
               'cliente_id',          v_t.cliente_id,
               'utility_descrizione', v_t.utility_descrizione,
               'fornitura_indirizzo', v_t.fornitura_indirizzo,
               -- Da dove e' nato l'ordine: lo scrive chi lo crea e non cambia.
               'canale_origine',      o.canale_origine,
               'consegna',            (SELECT oi.snapshot ->> 'display'
                                         FROM vendite.ordini_indirizzi oi
                                         JOIN config.tipi_indirizzi t ON t.id = oi.tipo_indirizzo_id
                                        WHERE oi.ordine_id = o.id
                                          AND t.codice_interno = 'CON'),
               'documento',           'FATTURA',
               -- La stampa che il cliente puo' scaricare: la stessa lettura di
               -- shop.fn_ordine_pdf, cosi' il pulsante e il download dicono lo stesso.
               'pdf_disponibile',     pdf.c_e,
               'pdf_motivo_key',      CASE WHEN NOT pdf.c_e
                                           THEN 'shop.documenti.pdf_reason.non_disponibile' END,
               'righe',               coalesce((
                   SELECT jsonb_agg(jsonb_build_object(
                              'riga_nr',         r.riga_nr,
                              'articolo_id',     r.articolo_id,
                              'codice',          a.codice,
                              'descrizione',     r.descrizione,
                              'quantita',        coalesce(r.qta_operativa, r.quantita),
                              'uom_codice',      um.codice,
                              -- Il prezzo di una unita' della riga: la riga lo porta
                              -- per l'unita' base.
                              'prezzo_unitario', round(r.prezzo_unitario * r.factor_to_base, 6),
                              'aliquota',        b.aliquota_effettiva,
                              'importo',         round(b.imponibile_riga_full, 2),
                              'omaggio',         (r.prezzo_unitario = 0),
                              'componenti',      coalesce((
                                  SELECT jsonb_agg(jsonb_build_object(
                                             'codice',      ca.codice,
                                             'descrizione', ca.descrizione,
                                             'quantita',    k.quantita,
                                             'uom_codice',  cu.codice)
                                         ORDER BY k.ordine, k.id)
                                    FROM vendite.ordini_righe_componenti k
                                    JOIN catalogo.articoli ca     ON ca.id = k.componente_id
                                    JOIN catalogo.unita_misura cu ON cu.id = coalesce(k.uom_operativa_id, ca.uom_id)
                                   WHERE k.riga_ordine_id = r.id
                                     AND k.attivo),
                                  jsonb_build_array()))
                          ORDER BY r.riga_nr, r.id)
                     FROM vendite.ordini_righe r
                     JOIN vendite.vw_ordini_righe_iva_base b ON b.riga_id = r.id
                     JOIN catalogo.articoli a      ON a.id  = r.articolo_id
                     JOIN catalogo.unita_misura um ON um.id = coalesce(r.uom_operativa_id, a.uom_id)
                    WHERE r.ordine_id = o.id),
                   jsonb_build_array()),
               'riepilogo_iva',       coalesce((
                   SELECT jsonb_agg(jsonb_build_object(
                              'aliquota',   q.iva_aliquota,
                              'imponibile', q.imponibile,
                              'imposta',    q.imposta)
                          ORDER BY q.iva_aliquota, q.iva_id)
                     FROM vendite.vw_ordini_riepilogo_iva_dettaglio q
                    WHERE q.ordine_id = o.id),
                   jsonb_build_array()),
               'imponibile_tot',      round(o.imponibile_tot, 2),
               'iva_tot',             round(o.iva_tot, 2),
               'totale_con_iva',      round(o.totale_doc, 2),
               'note',                coalesce((
                   SELECT jsonb_agg(coalesce(n.testo, n.testo_md) ORDER BY n.posizione, n.seq, n.id)
                     FROM vendite.note_ordini n
                    WHERE n.target_id = o.id
                      AND n.anchor_tipo = 'DOCUMENTO'
                      AND n.in_stampa),
                   jsonb_build_array()))
      INTO v_out
      FROM vendite.ordini o
     CROSS JOIN LATERAL (SELECT EXISTS (SELECT 1
                                          FROM shop.fn_stampa_scaricabile('ORDINE_VENDITA', o.id, 'ORDINE_VENDITA')) AS c_e) pdf
     WHERE o.id = v_t.ordine_id;

    RETURN v_out;
END;
$function$

COMMENT ON FUNCTION shop.fn_ordine_componi(p_chi text, p_ordine_id bigint)
IS 'Un ordine che la veste CLIENTE della sessione legge (shop.fn_ordini_del_cliente), nella forma che esce da shop.fn_ordine e da shop.fn_carrello_conferma, in jsonb. La testata come una riga di shop.fn_ordini (ordine_id, numero, data, stato, stato_descrizione, cliente_id, utility_descrizione, fornitura_indirizzo, canale_origine); consegna (il testo dell''indirizzo di consegna dell''ordine, o vuoto); documento (sempre FATTURA); pdf_disponibile (vero se c''e'' una stampa che il cliente puo'' scaricare con shop.fn_ordine_pdf: shop.fn_stampa_scaricabile) e pdf_motivo_key (la chiave del motivo quando non c''e'', altrimenti vuota); righe (le sole righe accese con una quantita'': riga_nr, articolo_id, codice, descrizione, quantita e uom_codice nell''unita'' della riga, prezzo_unitario per quella unita'', aliquota, importo senza IVA a due decimali, omaggio = prezzo zero, componenti accesi di un kit con codice, descrizione, quantita, uom_codice); riepilogo_iva (aliquota, imponibile, imposta, da vendite.vw_ordini_riepilogo_iva_dettaglio); imponibile_tot, iva_tot, totale_con_iva dalla testata; note (i testi delle note del documento segnate per la stampa). Ordine di un altro, in bozza o che non esiste: E_ORD_NOT_FOUND, uguale nei tre casi. p_chi e'' il nome di chi chiama, per i messaggi. INVOKER: gira dentro le funzioni SECURITY DEFINER del negozio.';
```

</div>

---
{% include-markdown "signature-core.md" %}
