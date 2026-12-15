{% include-markdown "it/dbzero/script/manual/fn_check_importo_in_capienza.md" %}
# ⚙️ Funzione `fn_check_importo_in_capienza`

```sql
CREATE FUNCTION fn_check_importo_in_capienza(p_importo numeric, p_residuo numeric)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_importo_in_capienza(p_importo numeric, p_residuo numeric)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
-- Scopo: la regola della capienza, in un posto solo: un importo va nel verso di cio'
--        che resta e non lo scavalca. Segno e valore assoluto, mai un confronto nudo:
--        su un documento a credito il residuo e' negativo. Residuo zero = nessuno spazio.
SELECT sign(p_importo) = sign(p_residuo) AND abs(p_importo) <= abs(p_residuo);
$function$

COMMENT ON FUNCTION script.fn_check_importo_in_capienza(p_importo numeric, p_residuo numeric)
IS 'La regola della capienza: vero se l''importo va nel verso di cio'' che resta e non lo scavalca. Segno e valore assoluto, quindi vale per fatture e note di credito senza nominarle; con residuo zero nessun importo diverso da zero ci sta. Risponde NULL se manca un argomento, e chi la chiama decide che cosa vuol dire: il guard della rata tace, perche'' un importo mancante lo rifiuta il NOT NULL della colonna; la lettura del ripensamento e i due lettori dei fondi lo prendono come «non ci sta». Predicato puro: riceve due numeri, non legge tabelle. La leggono pagamenti.trgfn_vendite_contabili_righe_guard_rata, pagamenti.fn_get_ripensamento_fuori_capienza, vendite.fn_applica_fondi_fattura e vendite.vw_fondi_fattura_da_decidere.';
```

</div>

---
{% include-markdown "signature-core.md" %}
