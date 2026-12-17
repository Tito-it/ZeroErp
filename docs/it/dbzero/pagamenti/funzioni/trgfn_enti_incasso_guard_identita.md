{% include-markdown "it/dbzero/pagamenti/manual/trgfn_enti_incasso_guard_identita.md" %}
# ⚙️ Funzione `trgfn_enti_incasso_guard_identita`

```sql
CREATE FUNCTION trgfn_enti_incasso_guard_identita()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_enti_incasso_guard_identita()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_campo text;  -- il nome della prima colonna cambiata
    v_cosa  text;  -- lo stesso campo, come lo legge l'operatore
BEGIN
    -- Scopo: il canale che una distinta nomina, in qualunque stato, tiene
    --   conto, centro, tipo e prestatore.
    -- DEFINER: le distinte hanno la row security, e una distinta che non si vede
    --   conta lo stesso.
    SELECT c.campo, c.cosa
      INTO v_campo, v_cosa
      FROM (VALUES
               (1, 'soggetto_ruolo_conto_bancario_id', 'il conto',
                NEW.soggetto_ruolo_conto_bancario_id IS DISTINCT FROM OLD.soggetto_ruolo_conto_bancario_id),
               (2, 'centro_riscossione_id', 'il centro di riscossione',
                NEW.centro_riscossione_id IS DISTINCT FROM OLD.centro_riscossione_id),
               (3, 'tipo', 'il tipo',
                NEW.tipo IS DISTINCT FROM OLD.tipo),
               (4, 'soggetto_ruolo_id', 'il prestatore (PSP)',
                NEW.soggetto_ruolo_id IS DISTINCT FROM OLD.soggetto_ruolo_id)
           ) AS c(ordine, campo, cosa, cambiato)
     WHERE c.cambiato
     ORDER BY c.ordine
     LIMIT 1;

    IF v_campo IS NULL THEN
        RETURN NEW;
    END IF;

    IF EXISTS (SELECT 1 FROM pagamenti.vendite_contabili vc WHERE vc.ente_incasso_id = OLD.id) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.trgfn_enti_incasso_guard_identita',
            'E_ENTE_INCASSO_IDENTITA_IMMUTABILE',
            jsonb_build_object('campo', v_campo, 'ente_incasso_id', OLD.id),
            NULL::uuid,
            OLD.codice, v_cosa);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_enti_incasso_guard_identita()
IS 'Guard dell''identita'' di un canale d''incasso: se una distinta lo nomina, in qualunque stato, conto, centro, tipo e prestatore non cambiano, E_ENTE_INCASSO_IDENTITA_IMMUTABILE col campo. Prima della prima distinta si correggono. SECURITY DEFINER: conta anche le distinte che chi scrive non vede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
