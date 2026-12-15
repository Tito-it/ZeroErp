{% include-markdown "it/dbzero/pagamenti/manual/fn_get_saldi_rate.md" %}
# ⚙️ Funzione `fn_get_saldi_rate`

```sql
CREATE FUNCTION fn_get_saldi_rate(p_scadenza_ids bigint[], p_escludi_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_get_saldi_rate(p_scadenza_ids bigint[], p_escludi_contabile_riga_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(scadenza_id bigint, saldo numeric, in_lavorazione numeric, incassato numeric, has_movimenti boolean)
 LANGUAGE sql
 STABLE
AS $function$
-- Scopo: i saldi di N rate, sui fatti che ci sono. La formula sta nel nucleo
--        pagamenti.fn_get_saldi_rate_con_ipotesi: qui si chiede senza ipotesi.
SELECT r.scadenza_id, r.saldo, r.in_lavorazione, r.incassato, r.has_movimenti
  FROM pagamenti.fn_get_saldi_rate_con_ipotesi(p_scadenza_ids, p_escludi_contabile_riga_id, NULL::jsonb) r;
$function$

COMMENT ON FUNCTION pagamenti.fn_get_saldi_rate(p_scadenza_ids bigint[], p_escludi_contabile_riga_id bigint)
IS 'I saldi di N rate sui fatti che ci sono: la formula sta nel nucleo pagamenti.fn_get_saldi_rate_con_ipotesi, che questa chiama senza ipotesi. saldo = importo della rata meno i movimenti attivi che la nominano meno la quota imputata dei movimenti del documento senza rata; in_lavorazione = righe attive, postabili, sotto distinta non finale, dirette piu'' la quota imputata di quelle senza rata; incassato = il denaro davvero arrivato (centro presente, ne'' fondo fattura ne'' compensazione); has_movimenti = movimenti diretti o imputati. Cio'' che e'' senza rata si imputa per data_scadenza fino alla capienza, e l''ultima rata assorbe l''eccedenza; un importo di verso contrario toglie prima l''eccesso delle rate pagate oltre il dovuto, dalla piu'' vecchia, e il resto va sulla prima. La somma delle rate e'' il saldo del documento (pagamenti.fn_get_saldi_fatture). p_scadenza_ids e'' obbligatorio: NULL da'' zero righe, e per tutte le rate c''e'' vw_saldi_rate. p_escludi_contabile_riga_id toglie la riga che sta scrivendo. Da qui leggono fn_get_saldo_rata (una rata, con guard ed E_RATA_NON_TROVATA), vw_saldi_rate, vw_rate_fuori_capienza e il backend con le rate della pagina. STABLE, LANGUAGE sql, INVOKER: non solleva, e somma cio'' che chi legge vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
