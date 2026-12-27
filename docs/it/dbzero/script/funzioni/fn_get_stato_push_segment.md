{% include-markdown "it/dbzero/script/manual/fn_get_stato_push_segment.md" %}
# ⚙️ Funzione `fn_get_stato_push_segment`

```sql
CREATE FUNCTION fn_get_stato_push_segment(p_segment_key character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_stato_push_segment(p_segment_key character varying)
 RETURNS text
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT
         CASE
             WHEN (count(*) = 0) THEN 'LIBERA'::text
             WHEN bool_and(((ca.stato_emissione)::text = 'EMESSA'::text)) THEN 'EMESSA'::text
             ELSE 'ALLOCATA'::text
         END AS "case"
    FROM vendite.commesse_attivita ca
   WHERE (((ca.segment_base)::text = split_part((fn_get_stato_push_segment.p_segment_key)::text, '#'::text, 1)) AND (((ca.segment_key)::text = (fn_get_stato_push_segment.p_segment_key)::text) OR (((ca.segment_key)::text ~>=~ ((fn_get_stato_push_segment.p_segment_key)::text || '#CMP:'::text)) AND ((ca.segment_key)::text ~<~ ((fn_get_stato_push_segment.p_segment_key)::text || '#CMP;'::text))) OR (((ca.segment_key)::text ~>=~ ((fn_get_stato_push_segment.p_segment_key)::text || '#RET:'::text)) AND ((ca.segment_key)::text ~<~ ((fn_get_stato_push_segment.p_segment_key)::text || '#RET;'::text)))) AND ((ca.stato_emissione)::text <> 'ANNULLATA'::text));
END

COMMENT ON FUNCTION script.fn_get_stato_push_segment(p_segment_key character varying)
IS 'Classifica una segment_key rispetto a vendite.commesse_attivita: LIBERA (nessuna attivita'' viva: mai instradata, o instradata e ritirata), ALLOCATA (attivita'' vive, non tutte emesse), EMESSA (attivita'' vive tutte fatturate). Fonte unica del predicato «gia'' inviato»: la leggono gli elenchi di cio'' che resta da inviare in commessa, la diagnosi della bolla, le viste dello smistamento dei preventivi e la capability dell''ordine. Conta anche i segmenti dei componenti (#CMP:) e delle rettifiche (#RET:<n>, con o senza #CMP a seguire): una partita fatturata dall''ordine e poi accreditata resta occupata dalla sua rettifica. Una riga ANNULLATA non occupa il segmento, perche'' nasce dal ritiro all''annullo ed e'' irreversibile; la condizione e'' scritta «diverso da ANNULLATA» e non come elenco degli stati vivi, cosi'' uno stato nuovo occupa. ⛔ Niente LIKE nel corpo: la tabella e'' sotto RLS, e sotto una policy un LIKE non usa l''indice. Si entra dall''uguaglianza su segment_base e si confrontano i suffissi con gli operatori a byte; lo tiene fermo script/test-fn-get-stato-push-segment-v1. BEGIN ATOMIC, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
