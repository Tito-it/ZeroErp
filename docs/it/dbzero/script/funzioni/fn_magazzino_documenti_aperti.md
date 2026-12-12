{% include-markdown "it/dbzero/script/manual/fn_magazzino_documenti_aperti.md" %}
# ⚙️ Funzione `fn_magazzino_documenti_aperti`

```sql
CREATE FUNCTION fn_magazzino_documenti_aperti(p_magazzino_id bigint, p_ubicazione_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_magazzino_documenti_aperti(p_magazzino_id bigint, p_ubicazione_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(famiglia text, documento_id bigint, lato text, etichetta text, merce_in_viaggio boolean)
 LANGUAGE sql
 STABLE
AS $function$
    -- Scopo: i documenti che possono ancora far entrare o uscire merce dal
    --   magazzino (con p_ubicazione_id, solo quelli che nominano
    --   l'ubicazione). lato: PARTENZA, ARRIVO o INTERNO. etichetta: il
    --   documento come si nomina in una frase («la bolla 12 del ...»).
    --   merce_in_viaggio: la bolla di trasferimento e' partita e non e'
    --   ancora arrivata.
    -- Consumatori: script.fn_check_magazzino_ritirabile e
    --   magazzino.trgfn_magazzini_guard_usa_ubicazioni.
    -- Perimetro: INVOKER. Vede i documenti che vede chi la chiama: i verbi
    --   DEFINER tutti, l'applicazione i suoi.
    WITH bolle AS (
        SELECT d.id, d.numero, d.data, d.stato_doc_ddt_id, l.lato
          FROM vendite.ddt d
         CROSS JOIN LATERAL (VALUES ('PARTENZA'::text, d.magazzino_id),
                                    ('ARRIVO'::text,   d.magazzino_arrivo_id)) AS l(lato, magazzino_id)
         WHERE l.magazzino_id = p_magazzino_id
           AND (p_ubicazione_id IS NULL
                OR EXISTS (SELECT 1
                             FROM vendite.ddt_righe dr
                             JOIN vendite.ddt_righe_prelievi p ON p.ddt_riga_id = dr.id
                            WHERE dr.ddt_id = d.id
                              AND CASE l.lato WHEN 'PARTENZA' THEN p.ubicazione_id
                                              ELSE p.ubicazione_arrivo_id END = p_ubicazione_id))
    )
    -- 1. La bolla da cui la merce puo' ancora uscire, o rientrare con l'annullo.
    SELECT 'DDT_VENDITA'::text, b.id, b.lato,
           'la bolla ' || COALESCE(NULLIF(btrim(b.numero), ''), 'in bozza') || ' del ' || to_char(b.data, 'DD/MM/YYYY'),
           false
      FROM bolle b
     WHERE b.lato = 'PARTENZA'
       AND EXISTS (SELECT 1
                     FROM config.transizioni_stati_ddt t
                     JOIN config.stati_doc_ddt a ON a.id = t.stato_a_id
                    WHERE t.stato_da_id = b.stato_doc_ddt_id
                      AND t.attivo
                      AND (a.emissione OR a.is_abortito))
    UNION ALL
    -- 2. La bolla di trasferimento che deve ancora arrivare.
    SELECT 'DDT_VENDITA', b.id, b.lato,
           'la bolla ' || COALESCE(NULLIF(btrim(b.numero), ''), 'in bozza') || ' del ' || to_char(b.data, 'DD/MM/YYYY'),
           COALESCE(mp.merce_partita, false)
      FROM bolle b
      JOIN config.stati_doc_ddt s ON s.id = b.stato_doc_ddt_id
      LEFT JOIN script.vw_stati_doc_ddt_merce_partita mp ON mp.id = s.id
     WHERE b.lato = 'ARRIVO'
       AND NOT s.is_abortito
       AND s.ordine < (SELECT c.ordine FROM config.stati_doc_ddt c WHERE c.codice_interno = 'CONSEGNATO')
    UNION ALL
    -- 3. Il reso ancora da confermare.
    SELECT 'RESO_VENDITA', r.id, 'ARRIVO',
           'il reso ' || COALESCE(NULLIF(btrim(r.numero), ''), 'in bozza') || ' del ' || to_char(r.data, 'DD/MM/YYYY'),
           false
      FROM vendite.resi r
     WHERE r.magazzino_id = p_magazzino_id
       AND EXISTS (SELECT 1
                     FROM config.transizioni_stati_reso t
                     JOIN config.stati_doc_reso a ON a.id = t.stato_a_id
                    WHERE t.stato_da_id = r.stato_doc_reso_id
                      AND t.attivo
                      AND a.emissione)
       AND (p_ubicazione_id IS NULL
            OR EXISTS (SELECT 1
                         FROM vendite.resi_righe rr
                         JOIN vendite.resi_righe_rientri x ON x.resi_riga_id = rr.id
                        WHERE rr.reso_id = r.id
                          AND x.ubicazione_id = p_ubicazione_id))
    UNION ALL
    -- 4. I documenti interni non ancora registrati ne' annullati.
    SELECT 'INVENTARIO', i.id, 'INTERNO', 'l''inventario del ' || to_char(i.data, 'DD/MM/YYYY'), false
      FROM magazzino.inventari i
     WHERE i.magazzino_id = p_magazzino_id
       AND cardinality(magazzino.fn_documento_interno_transizioni(i.stato_mag_inventario)) > 0
       AND (p_ubicazione_id IS NULL
            OR EXISTS (SELECT 1 FROM magazzino.inventari_righe ir
                        WHERE ir.inventario_id = i.id AND ir.ubicazione_id = p_ubicazione_id))
    UNION ALL
    SELECT 'RETTIFICA', e.id, 'INTERNO', 'la rettifica del ' || to_char(e.data, 'DD/MM/YYYY'), false
      FROM magazzino.rettifiche e
     WHERE e.magazzino_id = p_magazzino_id
       AND cardinality(magazzino.fn_documento_interno_transizioni(e.stato_mag_rettifiche)) > 0
       AND (p_ubicazione_id IS NULL
            OR EXISTS (SELECT 1 FROM magazzino.rettifiche_righe er
                        WHERE er.rettifica_id = e.id AND er.ubicazione_id = p_ubicazione_id))
    UNION ALL
    SELECT 'TRASFERIMENTO', t.id, l.lato, 'il trasferimento del ' || to_char(t.data, 'DD/MM/YYYY'), false
      FROM magazzino.trasferimenti t
     CROSS JOIN LATERAL (VALUES ('PARTENZA'::text, t.magazzino_id_from),
                                ('ARRIVO'::text,   t.magazzino_id_to)) AS l(lato, magazzino_id)
     WHERE l.magazzino_id = p_magazzino_id
       AND cardinality(magazzino.fn_documento_interno_transizioni(t.stato_trasferimento)) > 0
       AND (p_ubicazione_id IS NULL
            OR EXISTS (SELECT 1 FROM magazzino.trasferimenti_righe tr
                        WHERE tr.trasferimento_id = t.id
                          AND CASE l.lato WHEN 'PARTENZA' THEN tr.ubicazione_id_da
                                          ELSE tr.ubicazione_id_a END = p_ubicazione_id));
$function$

COMMENT ON FUNCTION script.fn_magazzino_documenti_aperti(p_magazzino_id bigint, p_ubicazione_id bigint)
IS 'I documenti che possono ancora far entrare o uscire merce dal magazzino p_magazzino_id; con p_ubicazione_id, solo quelli che nominano quell''ubicazione. Conta: la bolla in partenza finche'' si puo'' emettere o annullare (l''annullo rimette la merce a posto); la bolla di trasferimento in arrivo finche'' non e'' consegnata; il reso finche'' si puo'' confermare; inventario, rettifica e trasferimento interno finche'' non sono registrati o annullati. Un reso confermato non conta, anche se si puo'' annullare. Che cosa e'' ancora possibile lo dicono le matrici delle transizioni; per la bolla in arrivo, l''ordine del suo stato rispetto a CONSEGNATO. lato: PARTENZA, ARRIVO o INTERNO; etichetta: il documento come si nomina in una frase; merce_in_viaggio: la bolla di trasferimento e'' partita e non arrivata. STABLE, INVOKER: vede i documenti che vede chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
