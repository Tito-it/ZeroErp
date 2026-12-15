{% include-markdown "it/dbzero/vendite/manual/fn_saldo_sorgente_fondo.md" %}
# ⚙️ Funzione `fn_saldo_sorgente_fondo`

```sql
CREATE FUNCTION fn_saldo_sorgente_fondo(p_fattura_sorgente_id bigint, p_source_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_saldo_sorgente_fondo(p_fattura_sorgente_id bigint, p_source_id bigint DEFAULT NULL::bigint)
 RETURNS numeric
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_saldo          vendite.fatture.totale_a_pagare%TYPE;
    v_in_lavorazione pagamenti.vendite_contabili_righe.importo%TYPE;
    v_quota_propria  pagamenti.vendite_contabili_righe.importo%TYPE;
BEGIN
    -- Guard di parametro: id nullo o non positivo e' un errore
    -- del chiamante, non un caso da normalizzare in silenzio.
    IF p_fattura_sorgente_id IS NULL OR p_fattura_sorgente_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_saldo_sorgente_fondo', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_fattura_sorgente_id', 'valore', p_fattura_sorgente_id),
            NULL::uuid, 'p_fattura_sorgente_id obbligatorio e > 0');
    END IF;

    IF p_source_id IS NOT NULL AND p_source_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_saldo_sorgente_fondo', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_source_id', 'valore', p_source_id),
            NULL::uuid, 'p_source_id se fornito deve essere > 0');
    END IF;

    -- Il residuo per movimenti, e quanto e' gia' in lavorazione.
    SELECT sf.saldo, sf.in_lavorazione
      INTO v_saldo, v_in_lavorazione
      FROM pagamenti.fn_get_saldo_fattura(p_fattura_sorgente_id) sf;

    -- =====================================================
    -- Quanto del secondo termine appartiene a QUESTO fondo, e
    -- va restituito: e' cio' che il fondo ha gia' scritto sulla
    -- sorgente, non un'altra copertura di cui tenere conto.
    -- Senza p_source_id la somma e' su zero righe, cioe' zero.
    --
    -- ⚠️ ASSUNZIONE: vale finche' la riga del fondo e' IN
    --    LAVORAZIONE. Registrata, sarebbe nel primo termine, e
    --    il residuo risulterebbe piu' basso del vero. Non capita
    --    perche' un trasferimento registrato porta l'atto a
    --    ESEGUITO, e i chiamanti filtrano ASSEGNATO o DISPONIBILE.
    -- =====================================================
    SELECT COALESCE(sum(r.importo), 0)
      INTO v_quota_propria
      FROM pagamenti.fn_get_righe_in_lavorazione(ARRAY[p_fattura_sorgente_id]) r
     WHERE r.fondo_source_id = p_source_id;

    RETURN v_saldo - (v_in_lavorazione - v_quota_propria);
END;
$function$

COMMENT ON FUNCTION vendite.fn_saldo_sorgente_fondo(p_fattura_sorgente_id bigint, p_source_id bigint)
IS 'Quanto regge ancora una fattura sorgente, tolto cio'' che il fondo indicato le ha gia'' dato: saldo meno (in lavorazione meno la quota di questo fondo). Saldo e in lavorazione vengono da pagamenti.fn_get_saldo_fattura; la quota propria sono le righe di pagamenti.fn_get_righe_in_lavorazione col fondo_source_id indicato. Lo scorporo e'' il punto: la riga contabile che il fondo ha creato sulla sorgente e'' dentro l''in lavorazione, e confrontarci il fondo stesso significherebbe chiedergli di coprire cio'' che copre lui. p_source_id assente = nessun contributo proprio. Puo'' essere negativo: su un documento a credito il residuo lo e''. Vale finche'' la riga del fondo e'' in lavorazione: un trasferimento registrato porta l''atto a ESEGUITO (pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito), e chi chiama filtra ASSEGNATO o DISPONIBILE; l''invariante la presidia db/pgtap/vendite/test-fondo-fattura-eseguito.sql. Un id nullo o non positivo e'' E_PARAMETRO_INVALIDO. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
