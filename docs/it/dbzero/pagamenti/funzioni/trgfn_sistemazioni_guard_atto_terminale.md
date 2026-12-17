{% include-markdown "it/dbzero/pagamenti/manual/trgfn_sistemazioni_guard_atto_terminale.md" %}
# ⚙️ Funzione `trgfn_sistemazioni_guard_atto_terminale`

```sql
CREATE FUNCTION trgfn_sistemazioni_guard_atto_terminale()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_sistemazioni_guard_atto_terminale()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- ⭐ Le colonne che il varco lascia cambiare. Si elencano le
    --   AMMESSE e non le vietate: cosi' una colonna nuova sulla
    --   tabella nasce CHIUSA invece di diventare modificabile in
    --   silenzio.
    v_ammesse   text[] := ARRAY[
        'stato', 'motivo', 'data_esecuzione', 'user_esecuzione',
        'fondo_source_id', 'meta']::text[]
        -- fuori dal confronto: le tecniche (le scrivono i trigger di
        -- audit e di tx_id) e le generate, vuote in NEW
        || script.fn_colonne_fuori_confronto(TG_RELID);
    v_varco     boolean;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Un atto terminale (CONFERMATA, ANNULLATA) non si modifica,
    --   con UN varco: CONFERMATA -> ANNULLATA sul ramo RIPORTO.
    --   Fase a05: e' l'immutabilita' di uno stato (CONFERMATA
    --   ammette solo l'annullo), e parla prima della chiave
    --   inesistente (a09), dei guard del perimetro e della matrice
    --   da BOZZA (a10, pagamenti.trgfn_sistemazioni_guard_transizione).
    -- =========================================================

    -- ── L'ATTO TERMINALE ─────────────────────────────────────
    -- ⭐ Su un atto TERMINALE si rifiuta OGNI modifica, non solo
    --   quelle che cambiano stato: un atto confermato ha generato
    --   un documento, e se il registro potesse cambiare sotto
    --   racconterebbe una cosa e il documento un'altra.
    IF OLD.stato IN ('CONFERMATA', 'ANNULLATA') THEN

        -- ── IL VARCO (G-4 · G-5, Tid 2026-08-29) ───────────
        -- Tre assi, e devono valere tutti e tre insieme:
        --   1. la transizione: solo CONFERMATA -> ANNULLATA;
        --   2. la destinazione: solo RIPORTO — gli altri due
        --      lasciano una DISTINTA, e per quella il rimedio
        --      e' il ripensamento (pagamenti.fn_ripensa_righe);
        --   3. le colonne: solo quelle dell'esito.
        -- ⚠️ Il puntatore al fondo DEVE uscire azzerato: la FK
        --   fk_sistemazioni_fondo_source e' NO ACTION, quindi
        --   finche' l'atto lo punta il fondo non si cancella. E
        --   con lui cadono data_esecuzione, che
        --   chk_sistemazioni_eseguita vuole NULL fuori da
        --   CONFERMATA, e user_esecuzione, che nessun vincolo
        --   controlla: la svuota il verbo
        --   (pagamenti.fn_annulla_sistemazione), perche' e' un
        --   dato COMPOSITO e si sposta intero.
        v_varco :=
                OLD.stato        =  'CONFERMATA'
            AND OLD.destinazione =  'RIPORTO'
            AND NEW.stato        =  'ANNULLATA'
            AND NEW.fondo_source_id IS NULL
            AND (to_jsonb(NEW) - v_ammesse)
                IS NOT DISTINCT FROM
                (to_jsonb(OLD) - v_ammesse);

        IF NOT v_varco THEN
            -- ⭐ Il gesto «annulla» su un atto che lascia una
            --   distinta NON e' semplicemente vietato: ha
            --   un'altra strada, e il rifiuto deve nominarla.
            --   «Questo atto e' immutabile» e' vero e non aiuta.
            IF OLD.stato        =  'CONFERMATA'
               AND NEW.stato    =  'ANNULLATA'
               AND OLD.destinazione IN ('RIMBORSO', 'COMPENSAZIONE')
            THEN
                PERFORM script.fn_log_and_raise_error(
                    'database',
                    'pagamenti.trgfn_sistemazioni_guard_atto_terminale',
                    'E_SISTEMAZIONE_ANNULLO_NON_AMMESSO',
                    jsonb_build_object(
                        'detail', 'un atto che ha prodotto una distinta si corregge sulla distinta',
                        'sistemazione_id', OLD.id,
                        'destinazione',    OLD.destinazione,
                        'stato',           OLD.stato
                    ),
                    NULL::uuid,
                    OLD.id::text, lower(OLD.destinazione::text)
                );
            END IF;

            PERFORM script.fn_log_and_raise_error(
                'database',
                'pagamenti.trgfn_sistemazioni_guard_atto_terminale',
                'E_SISTEMAZIONE_IMMUTABILE',
                jsonb_build_object(
                    'detail', 'atto terminale: nessuna modifica ammessa',
                    'sistemazione_id', OLD.id,
                    'stato', OLD.stato
                ),
                NULL::uuid,
                OLD.id::text, OLD.stato::text
            );
        END IF;

        -- Il varco e' passato: l'atto scende ad ANNULLATA, e la
        -- matrice da BOZZA (a10) non ha altro da dire.
    END IF;

    RETURN NEW;

END
$function$

COMMENT ON FUNCTION pagamenti.trgfn_sistemazioni_guard_atto_terminale()
IS 'Guard BEFORE UPDATE di pagamenti.sistemazioni, fase a05: un atto terminale (CONFERMATA, ANNULLATA) non si modifica, E_SISTEMAZIONE_IMMUTABILE. Un varco solo, CONFERMATA -> ANNULLATA su un RIPORTO: le altre due destinazioni lasciano una distinta, e un rimborso o una compensazione sbagliati si correggono ripensandone le righe (pagamenti.fn_ripensa_righe), mentre il riporto lascia un fondo in vendite. Il varco guarda tre cose: la transizione, la destinazione e le colonne. Passano solo stato, motivo, data_esecuzione, user_esecuzione, fondo_source_id, meta e le colonne fuori confronto: si elencano le ammesse, cosi'' una colonna nuova nasce chiusa. fondo_source_id deve uscire vuoto (fk_sistemazioni_fondo_source e'' NO ACTION): lo pretende il varco. Con lui si svuotano data_esecuzione, che vuole vuota chk_sistemazioni_eseguita, e user_esecuzione, che nessun vincolo controlla: la svuota pagamenti.fn_annulla_sistemazione. L''annullo di un RIMBORSO o di una COMPENSAZIONE ha il suo rifiuto, che nomina l''alternativa: E_SISTEMAZIONE_ANNULLO_NON_AMMESSO. Parla prima dei guard del perimetro e della matrice da BOZZA (pagamenti.trgfn_sistemazioni_guard_transizione).';
```

</div>

---
{% include-markdown "signature-core.md" %}
