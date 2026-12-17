{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_lotti_guard_sistemazione.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_lotti_guard_sistemazione`

```sql
CREATE FUNCTION trgfn_vendite_contabili_lotti_guard_sistemazione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_lotti_guard_sistemazione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_sistemazione_id pagamenti.sistemazioni.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Impedire di agganciare a un lotto di fatturazione una
    --   distinta contabile nata da una SISTEMAZIONE.
    --
    -- ⭐ Un lotto raccoglie le fatture prodotte in un giro di
    --   emissione; una distinta di sistemazione registra un
    --   rimborso o una compensazione decisi su documenti gia'
    --   emessi. Non appartiene a nessun giro.
    --
    -- 🔴 La domanda si fa FUORI dalla row security: pagamenti.sistemazioni
    --   ha la RLS, e questo guard e' SECURITY INVOKER. Letta sotto la
    --   RLS, un atto che chi scrive non vede sembrerebbe un atto che
    --   non c'e', e il guard tacerebbe.
    -- =========================================================

    v_sistemazione_id :=
        script.fn_get_sistemazione_di_contabile(NEW.contabile_id);

    IF v_sistemazione_id IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_lotti_guard_sistemazione',
            'E_CONTABILE_SISTEMAZIONE_CON_LOTTO',
            jsonb_build_object(
                'detail', 'distinta nata da una sistemazione: non si collega a un lotto',
                'contabile_id', NEW.contabile_id,
                'lotto_id', NEW.lotto_id,
                'sistemazione_id', v_sistemazione_id
            ),
            NULL::uuid,
            NEW.contabile_id::text
        );
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_lotti_guard_sistemazione()
IS 'Una distinta contabile nata da una sistemazione non si aggancia a un lotto di fatturazione, E_CONTABILE_SISTEMAZIONE_CON_LOTTO: il lotto raccoglie le fatture prodotte in un giro di emissione, la distinta registra un rimborso o una compensazione decisi su documenti gia'' emessi. Il riporto non genera una distinta, quindi non passa di qui. L''atto si cerca fuori dalla row security (script.fn_get_sistemazione_di_contabile, SECURITY DEFINER): il rifiuto non dipende da cio'' che chi scrive puo'' vedere.';
```

</div>

---
{% include-markdown "signature-core.md" %}
