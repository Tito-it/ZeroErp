{% include-markdown "it/dbzero/pratiche/manual/trgfn_template_flussi_default_definizione.md" %}
# ⚙️ Funzione `trgfn_template_flussi_default_definizione`

```sql
CREATE FUNCTION trgfn_template_flussi_default_definizione()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.trgfn_template_flussi_default_definizione()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
  -- text: il passaggio viene da TG_ARGV, non da una colonna.
  v_passaggio text;
BEGIN
  -- =========================================================
  -- Scopo:
  --   Un template inserito senza edizione appartiene al
  --   preset pubblicato del suo tipo. Due montaggi, un
  --   argomento:
  --     forma    (a01): sceglie il preset, se c'e'; non
  --                     solleva mai, cosi' il guard
  --                     dell'edizione (a03) vede la riga
  --                     com'e' davvero;
  --     giudizio (a10): se e' ancora NULL, il resolver
  --                     solleva E_DEFINIZIONE_NON_TROVATA.
  -- =========================================================
  v_passaggio := CASE WHEN TG_NARGS = 1 THEN TG_ARGV[0] END;

  IF v_passaggio IS NULL OR v_passaggio NOT IN ('forma', 'giudizio') THEN
    PERFORM script.fn_log_and_raise_error(
      'database', TG_NAME::text, 'E_TRIGGER_ARGOMENTI_INVALIDI',
      jsonb_build_object(
        'table',  TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
        'tgargs', to_jsonb(TG_ARGV)),
      NULL::uuid,
      TG_NAME || ': TG_ARGV[0] deve essere forma o giudizio');
  END IF;

  IF NEW.definizione_id IS NOT NULL THEN
    RETURN NEW;
  END IF;

  IF v_passaggio = 'forma' THEN
    NEW.definizione_id := pratiche.fn_definizione_pubblicata(NEW.tipo_prestazione_id, NULL);
  ELSE
    NEW.definizione_id := pratiche.fn_risolvi_definizione(NEW.tipo_prestazione_id, NULL);
  END IF;

  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pratiche.trgfn_template_flussi_default_definizione()
IS 'BEFORE INSERT su pratiche.template_flussi: un template inserito senza definizione_id appartiene al preset PUBBLICATA del suo tipo. Montata due volte, l''argomento dice il passaggio (senza argomento, o con uno diverso da forma e giudizio, solleva E_TRIGGER_ARGOMENTI_INVALIDI). forma, fase a01: sceglie il preset con pratiche.fn_definizione_pubblicata e, se non c''e'', lascia NULL; non solleva mai, cosi'' il guard dell''edizione pubblicata (pratiche.trgfn_template_flussi_guard_immutabile, a03) giudica la riga con la definizione che avra''. giudizio, fase a10: se la definizione e'' ancora NULL la risolve con pratiche.fn_risolvi_definizione, che solleva E_DEFINIZIONE_NON_TROVATA. Una definizione passata esplicita non si tocca.';
```

</div>

---
{% include-markdown "signature-core.md" %}
