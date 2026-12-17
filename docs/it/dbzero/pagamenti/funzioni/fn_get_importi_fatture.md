{% include-markdown "it/dbzero/pagamenti/manual/fn_get_importi_fatture.md" %}
# ⚙️ Funzione `fn_get_importi_fatture`

```sql
CREATE FUNCTION fn_get_importi_fatture(p_fattura_ids bigint[], p_escludi_contabile_riga_id bigint, p_righe_ipotetiche jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_importi_fatture(p_fattura_ids bigint[], p_escludi_contabile_riga_id bigint DEFAULT NULL::bigint, p_righe_ipotetiche jsonb DEFAULT NULL::jsonb)
 RETURNS TABLE(fattura_id bigint, scadenza_id bigint, movimenti numeric, incassato numeric, n_movimenti bigint, in_lavorazione numeric)
 LANGUAGE sql
 STABLE
AS $function$
-- Scopo: il denaro di N fatture, sommato per fattura e rata (scadenza_id
--        NULL = senza rata): quanto e' registrato, quanto di quello e'
--        cassa, quanto e' in lavorazione.
-- p_righe_ipotetiche: array di (fattura_id, scadenza_id o null, importo),
--        contate fra le righe in lavorazione come se fossero gia' scritte.
SELECT x.fattura_id,
       x.scadenza_id,
       COALESCE(sum(x.importo) FILTER (WHERE x.registrato), 0)             AS movimenti,
       COALESCE(sum(x.importo) FILTER (WHERE x.registrato AND x.cassa), 0) AS incassato,
       count(*) FILTER (WHERE x.registrato)                                AS n_movimenti,
       COALESCE(sum(x.importo) FILTER (WHERE NOT x.registrato), 0)         AS in_lavorazione
  FROM (
    -- Il REGISTRATO. E' cassa se il centro c'e' e non e' un trasferimento
    -- interno: senza centro il canale non e' dichiarato, e non e' «denaro
    -- arrivato».
    SELECT m.fattura_id, m.scadenza_id, m.importo,
           true AS registrato,
           (c.id IS NOT NULL
            AND c.is_fondo_fattura IS FALSE
            AND c.is_compensazione IS FALSE) AS cassa
      FROM pagamenti.vendite_movimenti m
      LEFT JOIN pagamenti.centri_riscossione c ON c.id = m.centro_riscossione_id
     WHERE m.attivo IS TRUE
       AND m.fattura_id = ANY (p_fattura_ids)
       AND (p_escludi_contabile_riga_id IS NULL
            OR m.contabile_riga_id IS DISTINCT FROM p_escludi_contabile_riga_id)
    UNION ALL
    -- Il DICHIARATO.
    SELECT r.fattura_id, r.scadenza_id, r.importo, false, false
      FROM pagamenti.fn_get_righe_in_lavorazione(p_fattura_ids) r
     WHERE p_escludi_contabile_riga_id IS NULL
        OR r.contabile_riga_id <> p_escludi_contabile_riga_id
    UNION ALL
    -- Cio' che chi chiede sta per scrivere.
    SELECT h.fattura_id, h.scadenza_id, h.importo, false, false
      -- Tipi NUDI: l'elenco di colonne di una funzione non ammette %TYPE.
      FROM jsonb_to_recordset(p_righe_ipotetiche)
           AS h(fattura_id bigint, scadenza_id bigint, importo numeric)
     WHERE p_righe_ipotetiche IS NOT NULL
       AND h.fattura_id = ANY (p_fattura_ids)
       ) x
 GROUP BY x.fattura_id, x.scadenza_id;
$function$

COMMENT ON FUNCTION pagamenti.fn_get_importi_fatture(p_fattura_ids bigint[], p_escludi_contabile_riga_id bigint, p_righe_ipotetiche jsonb)
IS 'Il denaro di N fatture sommato per fattura e rata, una riga per coppia che ne ha (scadenza_id NULL = senza rata). movimenti = i movimenti attivi; incassato = quanto di quelli e'' denaro davvero arrivato (centro presente, ne'' fondo fattura ne'' compensazione); n_movimenti = quanti sono; in_lavorazione = le righe di pagamenti.fn_get_righe_in_lavorazione. E'' la base comune dei due nuclei dei saldi, pagamenti.fn_get_saldi_rate_con_ipotesi e pagamenti.fn_get_saldi_fatture: rata e documento sommano le stesse righe. p_escludi_contabile_riga_id toglie la riga che chi chiede sta scrivendo, col suo movimento. p_righe_ipotetiche e'' un array jsonb di oggetti con fattura_id, scadenza_id (o null) e importo, contati fra le righe in lavorazione; NULL = nessuna ipotesi. p_fattura_ids e'' obbligatorio: NULL da'' zero righe. STABLE, LANGUAGE sql, INVOKER: non solleva, e somma cio'' che chi legge vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
