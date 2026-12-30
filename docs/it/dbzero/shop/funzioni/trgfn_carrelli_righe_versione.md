# ⚙️ Funzione `trgfn_carrelli_righe_versione`

```sql
CREATE FUNCTION trgfn_carrelli_righe_versione()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION shop.trgfn_carrelli_righe_versione()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_carrello_id shop.carrelli.id%TYPE;
BEGIN
    -- Scopo: una riga che nasce, sparisce o cambia contenuto alza la
    --   versione del suo carrello. Una riga riscritta uguale no.
    IF TG_OP = 'UPDATE' THEN
        IF (NEW.articolo_id, NEW.uom_id, NEW.quantita, NEW.prezzo_chiesto_at,
            NEW.risposta_prezzo, NEW.risposta_valida_fino, NEW.risposta_at,
            NEW.rifiuto_motivo, NEW.rifiuto_at)
           IS NOT DISTINCT FROM
           (OLD.articolo_id, OLD.uom_id, OLD.quantita, OLD.prezzo_chiesto_at,
            OLD.risposta_prezzo, OLD.risposta_valida_fino, OLD.risposta_at,
            OLD.rifiuto_motivo, OLD.rifiuto_at) THEN
            RETURN NULL;
        END IF;
    END IF;

    v_carrello_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.carrello_id ELSE NEW.carrello_id END;

    -- Il carrello che sparisce con le sue righe non c'e' piu': zero righe, nessun errore.
    UPDATE shop.carrelli c
       SET versione = c.versione + 1
     WHERE c.id = v_carrello_id;

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION shop.trgfn_carrelli_righe_versione()
IS 'Trigger AFTER INSERT / DELETE / UPDATE OF articolo_id, uom_id, quantita, prezzo_chiesto_at, risposta_prezzo, risposta_valida_fino, risposta_at, rifiuto_motivo, rifiuto_at di shop.carrelli_righe, fase z10: la riga che nasce, sparisce o cambia contenuto alza di uno la versione del suo carrello. Le colonne dell''avviso per mail non sono contenuto e non la toccano. La versione la confronta shop.fn_carrello_conferma con quella che il cliente ha visto. SECURITY DEFINER: il carrello e'' sotto la row level security e in sola lettura per l''app.';
```

</div>

---
{% include-markdown "signature-core.md" %}
