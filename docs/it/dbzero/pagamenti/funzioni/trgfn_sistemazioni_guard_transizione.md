{% include-markdown "it/dbzero/pagamenti/manual/trgfn_sistemazioni_guard_transizione.md" %}
# ⚙️ Funzione `trgfn_sistemazioni_guard_transizione`

```sql
CREATE FUNCTION trgfn_sistemazioni_guard_transizione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_sistemazioni_guard_transizione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il percorso dell'atto, che e' cortissimo:
    --     BOZZA -> CONFERMATA | ANNULLATA.
    --   Fase a10: il valore. Si nasce in BOZZA, e da BOZZA si va a
    --   CONFERMATA o ad ANNULLATA. L'atto terminale e il suo varco
    --   (CONFERMATA -> ANNULLATA sul ramo RIPORTO) stanno in
    --   pagamenti.trgfn_sistemazioni_guard_atto_terminale (a05).
    --
    -- ⛔ Nessuna tabella-matrice, di proposito: due passaggi
    --   sarebbero due righe che nessuno interroga, e le azioni
    --   del frontend sono i due verbi stessi. Chi cerca la regola
    --   nei dati non la trova: e' qui, e per questo il codice
    --   errore la nomina per esteso.
    -- =========================================================

    IF TG_OP = 'INSERT' THEN
        -- ⭐ Un atto non nasce gia' fatto: nasce come DECISIONE, e
        --   diventa un fatto quando qualcuno lo conferma.
        IF NEW.stato <> 'BOZZA' THEN
            PERFORM script.fn_log_and_raise_error(
                'database',
                'pagamenti.trgfn_sistemazioni_guard_transizione',
                'E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA',
                jsonb_build_object(
                    'detail', 'una sistemazione nasce in BOZZA',
                    'campo',  'stato',
                    'stato_richiesto', NEW.stato
                ),
                NULL::uuid,
                'BOZZA', NEW.stato::text
            );
        END IF;

        RETURN NEW;
    END IF;

    -- ── UPDATE ──────────────────────────────────────────────
    -- Un atto terminale non si modifica, salvo il varco: lo dice
    --   prima, in a05, pagamenti.trgfn_sistemazioni_guard_atto_terminale.
    --   Qui arriva una BOZZA, oppure l'annullo del varco, che la
    --   matrice qui sotto lascia passare (ANNULLATA e' fra gli arrivi).

    -- Da BOZZA si va a CONFERMATA o ad ANNULLATA, e basta.
    IF NEW.stato IS DISTINCT FROM OLD.stato
       AND NEW.stato NOT IN ('CONFERMATA', 'ANNULLATA')
    THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_sistemazioni_guard_transizione',
            'E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA',
            jsonb_build_object(
                'detail', 'passaggio di stato non previsto',
                'campo',  'stato',
                'sistemazione_id', OLD.id,
                'stato_da', OLD.stato,
                'stato_a',  NEW.stato
            ),
            NULL::uuid,
            OLD.stato::text, NEW.stato::text
        );
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION pagamenti.trgfn_sistemazioni_guard_transizione()
IS 'Il percorso dell''atto di sistemazione, fase a10: nasce in BOZZA, e da li'' va a CONFERMATA (diventa un fatto: genera la contabile o il fondo) oppure ad ANNULLATA -> E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA. Che un atto terminale non si modifichi, col varco CONFERMATA -> ANNULLATA sul solo ramo RIPORTO, lo dice prima, in a05, pagamenti.trgfn_sistemazioni_guard_atto_terminale. Nessuna tabella-matrice, di proposito: le azioni del frontend sono i verbi stessi, e chi cerca la regola nei dati non la trova: e'' qui. La sede resta una sola: fn_annulla_sistemazione non ricontrolla lo stato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
