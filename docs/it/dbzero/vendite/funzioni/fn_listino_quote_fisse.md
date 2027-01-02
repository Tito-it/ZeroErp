{% include-markdown "it/dbzero/vendite/manual/fn_listino_quote_fisse.md" %}
# ⚙️ Funzione `fn_listino_quote_fisse`

```sql
CREATE FUNCTION fn_listino_quote_fisse(p_versione_id bigint, p_articolo_id uuid)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_listino_quote_fisse(p_versione_id bigint, p_articolo_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(articolo_id uuid, uom_id bigint, kit boolean, periodicita character varying, fonte_quantita_attesa character varying, conta_dal_calendario character varying)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT s.articolo_id,
     s.uom_id,
     s.kit,
     vendite.fn_listino_periodicita_articolo(fn_listino_quote_fisse.p_versione_id, s.articolo_id) AS fn_listino_periodicita_articolo,
     er.fonte_quantita_attesa,
     um.conta_dal_calendario
    FROM (((( SELECT DISTINCT ON (lr.articolo_id) lr.articolo_id,
             lr.uom_id,
             false AS kit
            FROM ((vendite.listini_righe lr
              JOIN catalogo.articoli a ON ((a.id = lr.articolo_id)))
              JOIN config.listini_tipologie t ON (((t.id = a.listino_tipologia_id) AND (t.e_quota_fissa IS TRUE))))
           WHERE ((lr.listino_versione_id = fn_listino_quote_fisse.p_versione_id) AND (lr.attivo IS TRUE) AND ((fn_listino_quote_fisse.p_articolo_id IS NULL) OR (lr.articolo_id = fn_listino_quote_fisse.p_articolo_id)))
           ORDER BY lr.articolo_id, (lr.periodicita IS NULL), lr.id)
         UNION ALL
          SELECT DISTINCT a.id,
             a.uom_id,
             true
            FROM ((vendite.listini_righe_componenti lrc
              JOIN catalogo.articoli a ON (((a.id = lrc.articolo_padre_id) AND (a.is_composito IS TRUE))))
              JOIN config.listini_tipologie t ON (((t.id = a.listino_tipologia_id) AND (t.e_quota_fissa IS TRUE))))
           WHERE ((lrc.listino_versione_id = fn_listino_quote_fisse.p_versione_id) AND (lrc.attivo IS TRUE) AND ((fn_listino_quote_fisse.p_articolo_id IS NULL) OR (a.id = fn_listino_quote_fisse.p_articolo_id)))) s
      LEFT JOIN catalogo.unita_misura um ON ((um.id = s.uom_id)))
      LEFT JOIN LATERAL ( SELECT e.fonte_quantita_attesa
            FROM vendite.fn_articolo_erogazioni(s.articolo_id) e(tipo_erogazione, fonte_quantita_attesa, e_default, origine, ordine)
           WHERE ((e.e_default IS TRUE) AND ((e.tipo_erogazione)::text = 'CANONE'::text))
          LIMIT 1) er ON (true));
END

COMMENT ON FUNCTION vendite.fn_listino_quote_fisse(p_versione_id bigint, p_articolo_id uuid)
IS 'Le quote fisse di una versione di listino (config.listini_tipologie.e_quota_fissa), una riga per articolo; con p_articolo_id solo quello. Gli articoli semplici dalla loro riga di listino attiva (kit falso, unita'' della riga), i kit dai componenti attivi della versione (kit vero, unita'' del kit). periodicita: vendite.fn_listino_periodicita_articolo, NULL se il listino non la dice. fonte_quantita_attesa: quella dell''erogazione di default dell''articolo se e'' un canone; NULL vuol dire che la quota non si addebita da se''. conta_dal_calendario: come si misura l''unita'' di una quota a durata. Non guarda se la versione e'' in vigore: lo decide chi chiama. Lettori: vendite.fn_contratti_addebiti_maturati_con_provenienza (quali quote ha avuto il listino), vendite.fn_contratto_canone_pezzi (se la quota c''e'' all''inizio di un periodo). SECURITY INVOKER, STABLE, BEGIN ATOMIC.';
```

</div>

---
{% include-markdown "signature-core.md" %}
