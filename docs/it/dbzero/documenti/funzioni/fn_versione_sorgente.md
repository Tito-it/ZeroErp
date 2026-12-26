# ⚙️ Funzione `fn_versione_sorgente`

```sql
CREATE FUNCTION fn_versione_sorgente(p_sorgente_tipo_id bigint, p_sorgente_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION documenti.fn_versione_sorgente(p_sorgente_tipo_id bigint, p_sorgente_id bigint)
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
BEGIN ATOMIC
 SELECT (
         CASE
             WHEN (EXISTS ( SELECT 1
                FROM config.sorgenti s
               WHERE ((s.id = fn_versione_sorgente.p_sorgente_tipo_id) AND ((s.codice_interno)::text = 'FATTURA'::text)))) THEN (( SELECT (count(*) + count(c.chiusa_il))
                FROM vendite.correzioni_fatture c
               WHERE (c.fattura_id = fn_versione_sorgente.p_sorgente_id)) + ( SELECT count(*) AS count
                FROM vendite.recuperi_numeri_fatture r
               WHERE (r.fattura_id = fn_versione_sorgente.p_sorgente_id)))
             ELSE (0)::bigint
         END)::integer AS int4;
END

COMMENT ON FUNCTION documenti.fn_versione_sorgente(p_sorgente_tipo_id bigint, p_sorgente_id bigint)
IS 'La versione di un documento da stampare: per una fattura, quante correzioni sono state aperte e quante chiuse (vendite.correzioni_fatture), piu'' quante volte il suo numero e'' stato recuperato (vendite.recuperi_numeri_fatture); 0 per ogni altro tipo di documento e per un documento citato con l''uid. Conta anche la chiusura: una stampa cominciata a correzione aperta ha letto una fattura vuota. Le due tracce non si cancellano, quindi il numero puo'' solo crescere. Chi stampa la legge PRIMA di leggere il documento e la scrive in documenti.documenti_generati.versione_sorgente; documenti.trgfn_documenti_generati_guard_versione_sorgente la rilegge al salvataggio. SECURITY DEFINER: rende un conteggio, uguale per chi stampa e per il guard.';
```

</div>

---
{% include-markdown "signature-core.md" %}
