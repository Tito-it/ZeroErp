{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_emittenti_fiscali_guard_ruolo_emi_fis.md" %}
# ⚙️ Funzione `trgfn_emittenti_fiscali_guard_ruolo_emi_fis`

```sql
CREATE FUNCTION trgfn_emittenti_fiscali_guard_ruolo_emi_fis()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ruolo_emi_fis()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- Scopo:
    --   BEFORE INSERT OR UPDATE su anagrafiche.emittenti_fiscali: soggetto_ruolo_id
    --   e' un ruolo EF (l'emittente fiscale). Lo verifica
    --   script.fn_guard_soggetto_ruolo (E_SOGGETTI_RUOLI se manca, non e'
    --   positivo o e' di un altro tipo).
    --   Verifica soltanto: il ruolo non lo crea, e la funzione ritorna
    --   l'id che riceve, quindi il valore scritto resta quello.
    NEW.soggetto_ruolo_id := script.fn_guard_soggetto_ruolo(
                            p_soggetto_id       := NULL,
                            p_soggetto_ruolo_id := NEW.soggetto_ruolo_id,
                            p_cd_int_ruolo      := 'EF'
                            );
    RETURN NEW;
END;

$function$

COMMENT ON FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_ruolo_emi_fis()
IS 'Guard BEFORE INSERT OR UPDATE di anagrafiche.emittenti_fiscali: soggetto_ruolo_id e'' un ruolo EF (l''emittente fiscale), verificato da script.fn_guard_soggetto_ruolo. Ruolo mancante, non positivo o di un altro tipo: E_SOGGETTI_RUOLI. Verifica soltanto: il ruolo non lo crea, e il valore resta quello scritto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
