{% include-markdown "it/dbzero/vendite/manual/fn_fondo_fattura_proponibile.md" %}
# ⚙️ Funzione `fn_fondo_fattura_proponibile`

```sql
CREATE FUNCTION fn_fondo_fattura_proponibile(p_fattura_sorgente_id bigint, p_tipo_fondo_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_fondo_fattura_proponibile(p_fattura_sorgente_id bigint, p_tipo_fondo_fattura_id bigint)
 RETURNS numeric
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_totale_a_pagare vendite.fatture.totale_a_pagare%TYPE;
    v_importo         vendite.fatture_fondi_fattura_source.importo%TYPE;
BEGIN
    -- Guard di parametro: un id nullo o non positivo e' un
    -- errore del chiamante, non un «niente da proporre».
    IF p_fattura_sorgente_id IS NULL OR p_fattura_sorgente_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_fondo_fattura_proponibile', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_fattura_sorgente_id', 'valore', p_fattura_sorgente_id),
            NULL::uuid, 'p_fattura_sorgente_id obbligatorio e > 0');
    END IF;

    IF p_tipo_fondo_fattura_id IS NULL OR p_tipo_fondo_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_fondo_fattura_proponibile', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_tipo_fondo_fattura_id', 'valore', p_tipo_fondo_fattura_id),
            NULL::uuid, 'p_tipo_fondo_fattura_id obbligatorio e > 0');
    END IF;

    -- =========================================================
    -- 1) IL DOCUMENTO. Deve essere una fattura DEFINITIVA, «di
    --    minimo» (dentro la banda delle due soglie) e con la
    --    utility attribuita.
    --
    --    ⚠️ `utility_id IS NOT NULL` e' qui e non nel chiamante:
    --    la generazione filtra `f.utility_id = p_utility_id`, e
    --    un NULL non e' uguale a niente. Una fattura senza
    --    utility non e' «da decidere piu' tardi»: e'
    --    IRRAGGIUNGIBILE da qualunque giro, e la vista
    --    vw_fondi_fattura_da_decidere la mostra per questo.
    --
    --    ⚠️ Stato nullo o fuori vocabolario: nessuna riga,
    --    quindi NULL. Fail-closed.
    -- =========================================================
    SELECT f.totale_a_pagare
      INTO v_totale_a_pagare
      FROM vendite.fatture f
      JOIN config.stati_doc_fiscale sd
        ON sd.id = f.stato_doc_fiscale_id
       AND sd.codice_interno = 'DEFINITIVA'
     WHERE f.id = p_fattura_sorgente_id
       AND f.minimo IS TRUE
       AND f.utility_id IS NOT NULL;

    IF NOT FOUND OR v_totale_a_pagare IS NULL THEN
        RETURN NULL;
    END IF;

    -- =========================================================
    -- 2) L'ATTO UNICO. Se un atto esiste gia' — in QUALUNQUE
    --    stato — non c'e' niente da proporre.
    --
    --    ⚠️ Anche ANNULLATO, ed e' il caso che spiega la scelta:
    --    quell'annullamento e' una decisione, e riproporre il
    --    fondo sarebbe l'elenco che chiede ogni giorno di
    --    rifare una cosa che qualcuno ha deciso di non fare.
    -- =========================================================
    IF EXISTS (
        SELECT 1
          FROM vendite.fatture_fondi_fattura_source s
         WHERE s.fattura_sorgente_id   = p_fattura_sorgente_id
           AND s.tipo_fondo_fattura_id = p_tipo_fondo_fattura_id
    ) THEN
        RETURN NULL;
    END IF;

    -- =========================================================
    -- 3) IL NUMERO. Nessun atto esiste, quindi non c'e' nessun
    --    contributo proprio da scorporare: p_source_id = NULL.
    -- =========================================================
    v_importo := vendite.fn_saldo_sorgente_fondo(p_fattura_sorgente_id, NULL);

    IF v_importo IS NULL OR v_importo = 0 THEN
        RETURN NULL;
    END IF;

    -- =========================================================
    -- 4) LA CORRISPONDENZA col documento.
    --
    --    ⚠️ Segno + valore assoluto, MAI «fra 0 e il totale»:
    --    su una sorgente a credito gli estremi si invertono e
    --    l'intervallo diventa vuoto — una porta chiusa
    --    travestita da controllo, e proprio su meta' della
    --    banda.
    --
    --    ℹ️ Questa e' la stessa regola del guard trigger
    --    trgfn_fondi_source_guard_importo. Qui e' una risposta
    --    («non lo propongo»), li' e' un rifiuto. La differenza
    --    non e' cosmetica: l'automatismo non deve fermarsi, la
    --    scrittura sbagliata si'.
    -- =========================================================
    IF sign(v_importo) <> sign(v_totale_a_pagare)
       OR abs(v_importo) > abs(v_totale_a_pagare) THEN
        RETURN NULL;
    END IF;

    RETURN v_importo;
END;
$function$

COMMENT ON FUNCTION vendite.fn_fondo_fattura_proponibile(p_fattura_sorgente_id bigint, p_tipo_fondo_fattura_id bigint)
IS 'L''importo che il giro di fatturazione scriverebbe adesso per la coppia (fattura sorgente, tipo di fondo), oppure NULL se non farebbe niente. NULL e'' una risposta piena, «nessuna proposta», e non uno zero: l''importo zero sulla tabella non e'' ammesso. Restituisce NULL se la sorgente non e'' DEFINITIVA, non e'' di minimo (fuori dalla banda delle due soglie), non ha utility_id, ha gia'' un atto in qualunque stato (anche ANNULLATO: quell''annullamento e'' una decisione), oppure se il numero e'' zero o non corrisponde al documento. E'' l''unica definizione dell''inviluppo: la consuma anche vendite.fn_genera_fondi_fattura_source, cosi'' l''elenco non propone cio'' che l''automatismo non crea. utility_id IS NOT NULL sta qui e non nello scope del chiamante: una fattura senza utility e'' irraggiungibile da qualunque giro, e la vista vendite.vw_fondi_fattura_da_decidere la mostra per questo. Il numero viene da vendite.fn_saldo_sorgente_fondo. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
