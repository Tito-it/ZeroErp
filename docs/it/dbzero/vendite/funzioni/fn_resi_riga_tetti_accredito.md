{% include-markdown "it/dbzero/vendite/manual/fn_resi_riga_tetti_accredito.md" %}
# ⚙️ Funzione `fn_resi_riga_tetti_accredito`

```sql
CREATE FUNCTION fn_resi_riga_tetti_accredito(p_resi_riga_id bigint, p_fattura_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_resi_riga_tetti_accredito(p_resi_riga_id bigint, p_fattura_riga_id bigint)
 RETURNS TABLE(accredito_dovuto numeric, qta_riga_fattura numeric, righe_fattura bigint[])
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
 SET plan_cache_mode TO 'force_generic_plan'
AS $function$
-- Scopo: i due tetti dell'accredito, letti SOPRA la RLS.
--   - accredito_dovuto: quanti pezzi (in unita' di MERCE, cioe'
--     unita' padre) il conto della merce dichiara accreditabili
--     per questa riga di reso. Lo consuma la madre, che verifica
--     l'uguaglianza di D-NC-6;
--   - qta_riga_fattura: quanti pezzi ha fatturato la riga di
--     fattura che si sta rettificando. Lo consuma il guard del
--     ponte, come tetto del DOCUMENTO.
-- ⚠️ SECURITY DEFINER perche' i chiamanti sono un guard e una
--   madre: sotto RLS una riga fuori perimetro si legge come «non
--   c'e'», e un tetto letto zero smette di dire la verita'. Il
--   search_path e' fissato perche' una SECURITY DEFINER senza e'
--   dirottabile.
-- ⚠️ Zero e non NULL sull'assenza: e' il valore fail-closed. Una
--   riga fuori dalla coda ha accredito dovuto 0, e qualunque
--   quantita' positiva lo supera.
-- ⭐ rev 2026-09-21 (D14 giro 2, D3): la coda si legge PER
--   DOCUMENTO — fn_resi_da_accreditare col seme del DDT della
--   riga resa — e non piu' dalla vista, che e' la coda di TUTTI
--   e qui veniva pagata a ogni riga scritta sul ponte. Dentro
--   questa DEFINER la funzione (INVOKER) gira come l'owner: sopra
--   la RLS, com'era la vista. COALESCE a '{}' se la riga non
--   c'e': un array NULL sarebbe «tutta la coda».
-- ⭐ La riga di fattura e' la sua FAMIGLIA: una riga che il plafond ha
--   coperto in parte sta su due (la capofila col titolo, la parte
--   all'ordinaria), e i pezzi fatturati sono la somma. righe_fattura
--   porta gli id: chi somma gli accrediti li somma su tutte.
WITH famiglia AS (
    SELECT fr.id, fr.qta
      FROM vendite.fatture_righe k
      JOIN vendite.fatture_righe fr
        ON fr.id = COALESCE(k.riga_capofila_id, k.id)
        OR fr.riga_capofila_id = COALESCE(k.riga_capofila_id, k.id)
     WHERE k.id = p_fattura_riga_id
)
SELECT
    COALESCE((SELECT sum(q.accredito_dovuto)
                FROM vendite.fn_resi_da_accreditare(
                         COALESCE((SELECT ARRAY[dr.ddt_id]
                                     FROM vendite.resi_righe rr
                                     JOIN vendite.ddt_righe dr ON dr.id = rr.ddt_riga_id
                                    WHERE rr.id = p_resi_riga_id),
                                  '{}'::bigint[]),
                         NULL::bigint[]) q
               WHERE q.resi_riga_id = p_resi_riga_id), 0)::numeric,
    COALESCE((SELECT sum(f.qta) FROM famiglia f), 0)::numeric,
    COALESCE((SELECT array_agg(f.id ORDER BY f.id) FROM famiglia f), '{}'::bigint[]);
$function$

COMMENT ON FUNCTION vendite.fn_resi_riga_tetti_accredito(p_resi_riga_id bigint, p_fattura_riga_id bigint)
IS 'I due tetti dell''accredito di una riga di reso, letti sopra la RLS. accredito_dovuto: i pezzi, in unita'' padre, che il conto della merce dichiara accreditabili, dalla coda del DDT della riga resa (vendite.fn_resi_da_accreditare). qta_riga_fattura: i pezzi, in unita'' di riga, che la riga di fattura ha fatturato; una riga che il plafond ha coperto in parte vale con la sua altra parte (riga_capofila_id), e righe_fattura porta gli id di tutte. SECURITY DEFINER perche'' la legge un guard (vendite.trgfn_resi_accrediti_guard): sotto RLS una riga fuori perimetro si leggerebbe come assente, e il tetto mentirebbe. Sull''assenza 0 e un elenco vuoto, il valore che rifiuta. Le due misure hanno unita'' diverse: su un articolo composito tre righe di documento valgono una unita'' di merce.';
```

</div>

---
{% include-markdown "signature-core.md" %}
