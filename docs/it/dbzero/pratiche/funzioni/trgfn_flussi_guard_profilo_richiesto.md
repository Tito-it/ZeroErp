{% include-markdown "it/dbzero/pratiche/manual/trgfn_flussi_guard_profilo_richiesto.md" %}
# ⚙️ Funzione `trgfn_flussi_guard_profilo_richiesto`

```sql
CREATE FUNCTION trgfn_flussi_guard_profilo_richiesto()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.trgfn_flussi_guard_profilo_richiesto()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_profilo pratiche.template_flussi.profilo_richiesto%TYPE;
    v_step    pratiche.template_flussi.descrizione%TYPE;
BEGIN
    -- Scopo: se lo step chiede un profilo, chi lo ha in carico ce l'ha.
    IF NEW.risorsa_umana_id IS NULL THEN
        RETURN NEW;
    END IF;
    -- Una colonna riscritta uguale non e' un'assegnazione.
    IF TG_OP = 'UPDATE' THEN
        IF NEW.risorsa_umana_id IS NOT DISTINCT FROM OLD.risorsa_umana_id
           AND NEW.template_flusso_id IS NOT DISTINCT FROM OLD.template_flusso_id THEN
            RETURN NEW;
        END IF;
    END IF;

    SELECT tf.profilo_richiesto, tf.descrizione
      INTO v_profilo, v_step
      FROM pratiche.template_flussi tf
     WHERE tf.id = NEW.template_flusso_id;

    IF NOT pratiche.fn_check_profilo_richiesto(v_profilo, NEW.risorsa_umana_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', 'pratiche.trgfn_flussi_guard_profilo_richiesto',
            'E_FLUSSI_PROFILO_RICHIESTO',
            jsonb_build_object(
                'campo',              'risorsa_umana_id',
                'flusso_id',          NEW.id,
                'pratica_id',         NEW.pratica_id,
                'template_flusso_id', NEW.template_flusso_id,
                'risorsa_umana_id',   NEW.risorsa_umana_id,
                'profilo_richiesto',  v_profilo),
            NULL::uuid,
            v_step);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pratiche.trgfn_flussi_guard_profilo_richiesto()
IS 'Guard BEFORE INSERT / UPDATE OF risorsa_umana_id, template_flusso_id di pratiche.flussi, fase a10: se lo step chiede un profilo (pratiche.template_flussi.profilo_richiesto), il flusso si assegna solo a una risorsa umana la cui credenziale lo ha (pratiche.fn_check_profilo_richiesto); altrimenti E_FLUSSI_PROFILO_RICHIESTO, campo risorsa_umana_id. Vale per ogni strada: la presa in carico, l''assegnazione, la nascita, il passaggio a un altro step. Un flusso senza assegnatario passa, e passa una scrittura che non cambia ne'' assegnatario ne'' step: chi ha perso il profilo non ferma la chiusura. SECURITY DEFINER: la veste dell''assegnatario e'' sotto la row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
