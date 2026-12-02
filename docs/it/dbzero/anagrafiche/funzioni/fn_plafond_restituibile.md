{% include-markdown "it/dbzero/anagrafiche/manual/fn_plafond_restituibile.md" %}
# ⚙️ Funzione `fn_plafond_restituibile`

```sql
CREATE FUNCTION fn_plafond_restituibile(p_titolo_iva_id bigint, p_riga_rettificata_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_plafond_restituibile(p_titolo_iva_id bigint, p_riga_rettificata_id bigint)
 RETURNS TABLE(consumo_riga numeric, restituito_riga numeric, consumo_fattura numeric, restituito_fattura numeric, restituibile numeric)
 LANGUAGE sql
 STABLE
AS $function$
-- Scopo: quanto plafond la riga rettificata puo' ancora restituire
--   al titolo: il minore dei due residui, mai sotto zero.
--   Chiamanti: anagrafiche.fn_restituisci_plafond_nota_credito (quanto
--   scrive) e anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento
--   (quanto accetta). Una riga sola, sempre: senza movimenti, zeri.
SELECT c.consumo_riga,
       c.restituito_riga,
       c.consumo_fattura,
       c.restituito_fattura,
       GREATEST(LEAST(GREATEST(c.consumo_riga, 0) + c.restituito_riga,
                      GREATEST(c.consumo_fattura, 0) + c.restituito_fattura),
                0)
  FROM (SELECT
          -- il consumo della riga rettificata sul titolo (D-T10-2)
          (SELECT COALESCE(sum(m.imponibile), 0)
             FROM anagrafiche.soggetti_titoli_iva_movimenti m
            WHERE m.titolo_iva_id   = p_titolo_iva_id
              AND m.tipo_movimento  = 'FATTURA'
              AND m.fattura_riga_id = p_riga_rettificata_id) AS consumo_riga,
          -- gia' restituito alla riga, da ogni nota di credito (<= 0)
          (SELECT COALESCE(sum(m.imponibile), 0)
             FROM anagrafiche.soggetti_titoli_iva_movimenti m
             JOIN vendite.fatture_righe r ON r.id = m.fattura_riga_id
            WHERE m.titolo_iva_id      = p_titolo_iva_id
              AND m.tipo_movimento     = 'NOTA_CREDITO'
              AND r.riga_rettificata_id = p_riga_rettificata_id) AS restituito_riga,
          -- il consumo NETTO della sua fattura sul titolo: le righe
          -- negative col loro segno, decisione C (D-T10-13)
          (SELECT COALESCE(sum(m.imponibile), 0)
             FROM anagrafiche.soggetti_titoli_iva_movimenti m
             JOIN vendite.fatture_righe rr ON rr.fattura_id = m.fattura_id
            WHERE rr.id            = p_riga_rettificata_id
              AND m.titolo_iva_id  = p_titolo_iva_id
              AND m.tipo_movimento = 'FATTURA') AS consumo_fattura,
          -- gia' restituito verso le righe di quella fattura (<= 0)
          (SELECT COALESCE(sum(m.imponibile), 0)
             FROM anagrafiche.soggetti_titoli_iva_movimenti m
             JOIN vendite.fatture_righe r   ON r.id  = m.fattura_riga_id
             JOIN vendite.fatture_righe rr  ON rr.id = r.riga_rettificata_id
             JOIN vendite.fatture_righe rr0 ON rr0.fattura_id = rr.fattura_id
            WHERE rr0.id           = p_riga_rettificata_id
              AND m.titolo_iva_id  = p_titolo_iva_id
              AND m.tipo_movimento = 'NOTA_CREDITO') AS restituito_fattura
       ) c;
$function$

COMMENT ON FUNCTION anagrafiche.fn_plafond_restituibile(p_titolo_iva_id bigint, p_riga_rettificata_id bigint)
IS 'Quanto plafond una riga di fattura rettificata puo'' ancora restituire a un titolo IVA: il minore fra (consumo FATTURA della riga sul titolo + gia'' restituito alla riga da ogni nota di credito) e (consumo netto della sua fattura sul titolo, le righe negative col loro segno + gia'' restituito verso le righe di quella fattura), ogni consumo preso da zero in su, mai sotto zero. Sono i due tetti della restituzione (D-T10-2 per riga, D-T10-13 per fattura: la decisione C letta dalla nota). Una riga che non ha consumato, per esempio uno sconto, ha zero da restituire. Ritorna sempre una riga: le quattro parti e il restituibile. ⭐ Sede unica dei due tetti: la chiamano anagrafiche.fn_restituisci_plafond_nota_credito, che scrive GREATEST(imponibile della rettifica, -restituibile), e anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento, che rifiuta una restituzione oltre il restituibile. STABLE, SECURITY INVOKER: legge con i diritti di chi la chiama (la madre con la policy dell''operatore, il guard da proprietario).';
```

</div>

---
{% include-markdown "signature-core.md" %}
