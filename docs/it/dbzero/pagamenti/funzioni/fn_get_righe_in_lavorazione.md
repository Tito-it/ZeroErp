{% include-markdown "it/dbzero/pagamenti/manual/fn_get_righe_in_lavorazione.md" %}
# ⚙️ Funzione `fn_get_righe_in_lavorazione`

```sql
CREATE FUNCTION fn_get_righe_in_lavorazione(p_fattura_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_righe_in_lavorazione(p_fattura_ids bigint[])
 RETURNS TABLE(contabile_riga_id bigint, fattura_id bigint, scadenza_id bigint, fondo_source_id bigint, importo numeric)
 LANGUAGE sql
 STABLE
AS $function$
-- Scopo: le righe DICHIARATE e non ancora registrate di N fatture: attive,
--        in uno stato postabile, sotto una distinta non finale.
-- Lo stato della distinta si legge fuori dalla row security: chi vede la
-- riga dalla sola fattura non vede la distinta, e lo spazio sembrerebbe
-- libero.
SELECT cr.id, cr.fattura_id, cr.scadenza_id, cr.fondo_source_id, cr.importo
  FROM pagamenti.vendite_contabili_righe cr
  JOIN pagamenti.vendite_contabili_righe_stati st ON st.id = cr.stato_id
 CROSS JOIN LATERAL script.fn_get_contabile_stato_origine(cr.contabile_id) co
  JOIN pagamenti.vendite_contabili_stati cs       ON cs.id = co.stato_id
 WHERE cr.attivo IS TRUE
   AND st.is_postabile IS TRUE
   AND cs.is_final IS NOT TRUE
   AND cr.fattura_id = ANY (p_fattura_ids);
$function$

COMMENT ON FUNCTION pagamenti.fn_get_righe_in_lavorazione(p_fattura_ids bigint[])
IS 'Le righe contabili in lavorazione di N fatture: attive, in uno stato postabile, sotto una distinta non finale. E'' la sede unica di che cosa vuol dire «dichiarato e non ancora registrato»: la leggono pagamenti.fn_get_importi_fatture (e da li'' i saldi di rata e documento), pagamenti.fn_get_saldo_fattura_contabili, pagamenti.fn_get_eccedenze_fatture e vendite.fn_saldo_sorgente_fondo. Lo stato della distinta viene da script.fn_get_contabile_stato_origine, fuori dalla row security: la riga vista dalla sola fattura conta come le altre. p_fattura_ids e'' obbligatorio: NULL da'' zero righe. STABLE, LANGUAGE sql, INVOKER: non solleva, e restituisce le righe che chi legge vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
