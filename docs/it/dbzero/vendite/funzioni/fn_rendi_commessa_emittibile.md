{% include-markdown "it/dbzero/vendite/manual/fn_rendi_commessa_emittibile.md" %}
# ⚙️ Funzione `fn_rendi_commessa_emittibile`

```sql
CREATE FUNCTION fn_rendi_commessa_emittibile(p_commessa_id bigint, p_righe_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_rendi_commessa_emittibile(p_commessa_id bigint, p_righe_ids bigint[] DEFAULT NULL::bigint[])
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
-- =========================================================
-- Scopo: dopo un invio in commessa, approvare le righe
--   dell'invio e portare la commessa a PRONTA_FATTURAZIONE.
--   p_righe_ids: array di id (%TYPE[] non esiste). Vedi
--   l'intestazione del changeSet.
-- Ritorna: le righe approvate (un CONTEGGIO).
-- rev 2026-12-01 (brief-db-storico-scrivibile-dall-app §5.7.5, passo 9d;
--   20261129-30): p_user esce dalla firma e dalla chiamata a
--   fn_approva_commessa_attivita, che non lo riceve piu': chi approva lo
--   scrive il trigger di audit con l'operatore della sessione.
-- =========================================================
DECLARE
    -- CONTEGGIO delle righe approvate.
    v_approvate integer := 0;
BEGIN
    IF p_commessa_id IS NULL OR p_commessa_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'vendite.fn_rendi_commessa_emittibile',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_commessa_id', p_commessa_id),
            NULL::uuid, 'vendite.fn_rendi_commessa_emittibile',
            'p_commessa_id (obbligatorio, maggiore di zero)');
    END IF;

    -- 1. Le righe dell'invio. Array vuoto: nessuna riga di questo
    --    invio e' atterrata, niente da approvare.
    IF p_righe_ids IS NULL OR cardinality(p_righe_ids) > 0 THEN
        v_approvate := vendite.fn_approva_commessa_attivita(
                           p_commessa_id, p_righe_ids);
    END IF;

    -- 2. La testata, nello stato emittibile del vocabolario. rev
    --    2026-10-26 (20261026-32, brief-modello-documento-vendita §14,
    --    C-2): e' la conseguenza dell'invio, non una scelta di chi lo
    --    lancia: la scrive la proiezione, con la sola scrittura comune
    --    (prima il verbo di stato col letterale 'PRONTA_FATTURAZIONE'). Gia'
    --    emittibile: niente; CHIUSA o ANNULLATA: la matrice rifiuta forte.
    PERFORM vendite.fn_commessa_proietta_stato_emittibile(p_commessa_id);

    RETURN COALESCE(v_approvate, 0);
END;
$function$

COMMENT ON FUNCTION vendite.fn_rendi_commessa_emittibile(p_commessa_id bigint, p_righe_ids bigint[])
IS 'Madre dell''invio in commessa: approva le righe dell''invio (vendite.fn_approva_commessa_attivita) e porta la testata allo stato emittibile del vocabolario (vendite.fn_commessa_proietta_stato_emittibile). p_righe_ids: NULL = nessun filtro; vuoto = nessuna riga di questo invio atterrata, niente da approvare ma la testata diventa comunque emittibile; pieno = le sole righe dell''invio, mai le righe in BOZZA di terzi. Gia'' emittibile: niente; CHIUSA o ANNULLATA: la matrice rifiuta. Una madre e non un trigger, perche'' «le righe di questo invio» le conosce solo chi orchestra l''invio. SECURITY INVOKER. Ritorna le righe approvate.';
```

</div>

---
{% include-markdown "signature-core.md" %}
