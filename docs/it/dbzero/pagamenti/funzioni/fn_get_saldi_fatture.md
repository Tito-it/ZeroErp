{% include-markdown "it/dbzero/pagamenti/manual/fn_get_saldi_fatture.md" %}
# ⚙️ Funzione `fn_get_saldi_fatture`

```sql
CREATE FUNCTION fn_get_saldi_fatture(p_fattura_ids bigint[], p_escludi_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_saldi_fatture(p_fattura_ids bigint[], p_escludi_contabile_riga_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(fattura_id bigint, saldo numeric, in_lavorazione numeric, incassato numeric, has_movimenti boolean)
 LANGUAGE sql
 STABLE
AS $function$
-- Scopo: IL NUCLEO set-based dei saldi dei documenti. Gli importi sono
--        quelli del nucleo delle rate, sommati sul documento.
SELECT f.id                                             AS fattura_id,
       COALESCE(f.totale_a_pagare, 0)
         - COALESCE(i.movimenti, 0)                     AS saldo,
       COALESCE(i.in_lavorazione, 0)                    AS in_lavorazione,
       COALESCE(i.incassato, 0)                         AS incassato,
       COALESCE(i.n_movimenti, 0) > 0                   AS has_movimenti
  FROM vendite.fatture f
  LEFT JOIN (
      SELECT x.fattura_id,
             sum(x.movimenti)      AS movimenti,
             sum(x.in_lavorazione) AS in_lavorazione,
             sum(x.incassato)      AS incassato,
             sum(x.n_movimenti)    AS n_movimenti
        FROM pagamenti.fn_get_importi_fatture(p_fattura_ids, p_escludi_contabile_riga_id, NULL::jsonb) x
       GROUP BY x.fattura_id
  ) i ON i.fattura_id = f.id
 WHERE f.id = ANY (p_fattura_ids);
$function$

COMMENT ON FUNCTION pagamenti.fn_get_saldi_fatture(p_fattura_ids bigint[], p_escludi_contabile_riga_id bigint)
IS 'IL NUCLEO dei saldi dei documenti, in forma set-based: per N fatture, saldo = totale_a_pagare meno i movimenti attivi; in_lavorazione = cio'' che e'' dichiarato e non ancora registrato; incassato = quanto di registrato e'' denaro davvero arrivato; has_movimenti = almeno un movimento attivo. Un totale mancante vale zero. Gli importi vengono da pagamenti.fn_get_importi_fatture, la stessa base del nucleo delle rate pagamenti.fn_get_saldi_rate_con_ipotesi: la somma delle rate e'' il saldo del documento. p_fattura_ids e'' obbligatorio: NULL da'' zero righe. p_escludi_contabile_riga_id toglie la riga che sta scrivendo. Da qui leggono pagamenti.fn_get_saldo_fattura (un documento, con guard ed E_FATTURA_NON_TROVATA) e pagamenti.fn_get_eccedenze_fatture. STABLE, LANGUAGE sql, INVOKER: non solleva, una fattura che chi legge non vede e'' zero righe, e le somme sono su cio'' che chi legge vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
