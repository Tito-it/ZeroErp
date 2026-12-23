{% include-markdown "it/dbzero/vendite/manual/fn_recupero_fatture_punti_di_partenza.md" %}
# ⚙️ Funzione `fn_recupero_fatture_punti_di_partenza`

```sql
CREATE FUNCTION fn_recupero_fatture_punti_di_partenza(p_registro_id bigint, p_anno smallint, p_serie character varying)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_recupero_fatture_punti_di_partenza(p_registro_id bigint, p_anno smallint, p_serie character varying)
 RETURNS TABLE(numero_da bigint, liberabile boolean, lotti_ids bigint[], fatture_ids bigint[], contatori jsonb, motivi jsonb, avvisi jsonb)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: i punti da cui il recupero puo' ripartire su un contatore,
--   dall'ultimo numero all'indietro; una riga per punto, nella forma
--   di vendite.fn_recupero_fatture_insieme. Si ferma alla prima riga
--   non liberabile, che restituisce. Non scrive e non prende lock.
DECLARE
    v_last vendite.registri_fatturazione_progressivi.last_numero%TYPE;
    v_seme vendite.registri_fatturazione_progressivi.last_numero%TYPE;
    v_n    vendite.registri_fatturazione_progressivi.last_numero%TYPE;
    v_riga record;
BEGIN
    -- Il contatore e la sua fascia: i rifiuti sul contatore sono suoi.
    SELECT c.last_numero, c.seme
      INTO v_last, v_seme
      FROM vendite.fn_recupero_fatture_contatore(p_registro_id, p_anno, p_serie) c;

    v_n := v_last;

    -- ⚠️ Finisce sempre: a ogni giro v_n scende almeno di uno, perche'
    --   l'insieme non comincia mai sopra il numero chiesto.
    WHILE v_n > v_seme LOOP
        SELECT i.numero_da, i.liberabile, i.lotti_ids, i.fatture_ids,
               i.contatori, i.motivi, i.avvisi
          INTO v_riga
          FROM vendite.fn_recupero_fatture_insieme(
                   p_registro_id, p_anno, p_serie, v_n) i;

        numero_da   := v_riga.numero_da;
        liberabile  := v_riga.liberabile;
        lotti_ids   := v_riga.lotti_ids;
        fatture_ids := v_riga.fatture_ids;
        contatori   := v_riga.contatori;
        motivi      := v_riga.motivi;
        avvisi      := v_riga.avvisi;
        RETURN NEXT;

        -- ⛔ Sotto un punto fermo non si propone niente: una coda piu'
        --   lunga conterrebbe anche quello.
        EXIT WHEN NOT v_riga.liberabile;

        v_n := v_riga.numero_da - 1;
    END LOOP;

    RETURN;
END;
$function$

COMMENT ON FUNCTION vendite.fn_recupero_fatture_punti_di_partenza(p_registro_id bigint, p_anno smallint, p_serie character varying)
IS 'La domanda della procedura di recupero per un contatore (registro, anno del secchio, serie): i punti da cui si puo'' ripartire, dall''ultimo numero consegnato all''indietro. Si libera a lotti interi, quindi i punti sono i confini fra i lotti: ogni riga e'' l''insieme di vendite.fn_recupero_fatture_insieme per quel punto, nella stessa forma (numero_da, liberabile, lotti_ids, fatture_ids, contatori, motivi, avvisi), e contiene le righe che la precedono. Si ferma alla prima riga non liberabile, che restituisce coi suoi motivi: sotto un punto fermo non c''e'' niente da proporre. Nessuna riga: il contatore non ha numeri sopra il seme. I rifiuti sul contatore sono di vendite.fn_recupero_fatture_contatore. Non scrive e non prende lock. STABLE, SECURITY INVOKER: legge sotto la RLS di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
