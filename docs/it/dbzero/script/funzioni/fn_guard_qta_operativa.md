# ⚙️ Funzione `fn_guard_qta_operativa`

```sql
CREATE FUNCTION fn_guard_qta_operativa(p_articolo_id uuid, p_uom_id bigint, p_qta numeric, p_data date, p_chi text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_guard_qta_operativa(p_articolo_id uuid, p_uom_id bigint, p_qta numeric, p_data date, p_chi text)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
  -- Le regole della quantita' della mappatura alla data.
  v_qty_step     catalogo.articoli_uom_operativa.qty_step%TYPE;
  v_max_dec      catalogo.articoli_uom_operativa.max_decimals%TYPE;
  v_forbid_frac  catalogo.articoli_uom_operativa.forbid_fraction%TYPE;

  -- Per le frasi degli errori.
  v_art_codice   catalogo.articoli.codice%TYPE;
  v_uom_codice   catalogo.unita_misura.codice%TYPE;
BEGIN
  -- Scopo: le regole della quantita' di un articolo in un'unita' a una
  --   data. Un'unita' senza mappatura (convertita dalle conversioni
  --   generali) non ne ha. Una quantita' vuota non si giudica.
  SELECT m.qty_step, m.max_decimals, m.forbid_fraction
    INTO v_qty_step, v_max_dec, v_forbid_frac
    FROM catalogo.fn_uom_operativa_alla_data(p_articolo_id, p_uom_id, p_data) m;

  IF v_forbid_frac IS TRUE AND p_qta <> TRUNC(p_qta) THEN
    PERFORM script.fn_log_and_raise_error(
      'database', p_chi,
      'E_QTA_OPERATIVA_NON_INTERA',
      jsonb_build_object(
        'campo', 'qta_operativa',
        'articolo_id', p_articolo_id,
        'uom_operativa_id', p_uom_id,
        'qta_operativa', p_qta
      ),
      NULL::uuid,
      'articolo_id', p_articolo_id::text,
      'uom_operativa_id', p_uom_id::text
    );
  END IF;

  -- I decimali che contano: trim_scale toglie gli zeri in coda (2,50 ha un
  -- decimale, non due).
  IF v_max_dec IS NOT NULL AND scale(trim_scale(p_qta)) > v_max_dec THEN
    SELECT a.codice INTO v_art_codice FROM catalogo.articoli a WHERE a.id = p_articolo_id;
    SELECT u.codice INTO v_uom_codice FROM catalogo.unita_misura u WHERE u.id = p_uom_id;
    PERFORM script.fn_log_and_raise_error(
      'script', p_chi,
      'E_QTA_OPERATIVA_DECIMALI',
      jsonb_build_object(
        'campo', 'qta_operativa',
        'articolo_id', p_articolo_id,
        'uom_operativa_id', p_uom_id,
        'qta_operativa', p_qta,
        'max_decimals', v_max_dec),
      NULL::uuid,
      p_qta::text, COALESCE(v_uom_codice, '—'),
      COALESCE(v_art_codice, '—'), v_max_dec::text);
  END IF;

  IF v_qty_step IS NOT NULL AND v_qty_step > 0 THEN
    IF abs(p_qta / v_qty_step - ROUND(p_qta / v_qty_step)) > 1e-9 THEN
      PERFORM script.fn_log_and_raise_error(
        'database', p_chi,
        'E_QTA_OPER_STEP_INVALIDO',
        jsonb_build_object(
          'campo', 'qta_operativa',
          'articolo_id', p_articolo_id,
          'uom_operativa_id', p_uom_id,
          'qta_operativa', p_qta,
          'qty_step', v_qty_step
        ),
        NULL::uuid,
        'articolo_id', p_articolo_id::text,
        'uom_operativa_id', p_uom_id::text
      );
    END IF;
  END IF;
END;
$function$

COMMENT ON FUNCTION script.fn_guard_qta_operativa(p_articolo_id uuid, p_uom_id bigint, p_qta numeric, p_data date, p_chi text)
IS 'Building block: le regole della quantita'' di un articolo in un''unita'' a una data, quelle della mappatura in vigore (catalogo.fn_uom_operativa_alla_data). Solleva il primo che non regge: intera (E_QTA_OPERATIVA_NON_INTERA), al massimo max_decimals decimali contati senza gli zeri in coda (E_QTA_OPERATIVA_DECIMALI), a passi di qty_step (E_QTA_OPER_STEP_INVALIDO). Un''unita'' senza mappatura, convertita dalle conversioni generali, non ha regole. Non giudica il segno ne'' la quantita'' vuota. p_chi e'' il nome di chi chiama, per il log. Sede unica: la leggono script.trgfn_qta_from_operativa, per le righe dei documenti, e shop.fn_carrello_metti, per le righe del carrello. INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
