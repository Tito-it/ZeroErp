{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_righe_guard_cliente.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_righe_guard_cliente`

```sql
CREATE FUNCTION trgfn_vendite_contabili_righe_guard_cliente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_cliente()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: il cliente di una riga attiva con fattura e' quello della fattura.
-- Uso: BEFORE INSERT OR UPDATE OF fattura_id, billing_account_id, stato_id,
--   attivo FOR EACH ROW, fase a10.
-- ⚠️ Una fattura che chi scrive non vede da' un cliente vuoto, quindi un
--    rifiuto: le righe le scrivono i verbi del proprietario, che la vedono.
DECLARE
    v_cliente vendite.fatture.billing_account_id%TYPE;
    v_numero  vendite.fatture.numero%TYPE;
BEGIN
    -- Senza fattura non c'e' un cliente da confrontare; senza cliente la riga
    -- e' incompleta, e lo dice il guard dei dati dove lo stato lo pretende.
    IF NEW.attivo IS NOT TRUE
       OR num_nulls(NEW.fattura_id, NEW.billing_account_id) > 0 THEN
        RETURN NEW;
    END IF;

    -- Lo storno toglie un movimento cosi' com'e' stato registrato, cliente
    -- compreso (il valore e' del CHECK della colonna).
    IF NEW.ruolo_ripensamento = 'STORNO' THEN
        RETURN NEW;
    END IF;

    SELECT f.billing_account_id, f.numero
      INTO v_cliente, v_numero
      FROM vendite.fatture f
     WHERE f.id = NEW.fattura_id;

    IF NEW.billing_account_id IS DISTINCT FROM v_cliente THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_righe_guard_cliente',
            'E_RIGA_CONTABILE_CLIENTE_DIVERSO',
            jsonb_build_object(
                'contabile_riga_id',  NEW.id,
                'contabile_id',       NEW.contabile_id,
                'fattura_id',         NEW.fattura_id,
                'billing_account_id', NEW.billing_account_id,
                'cliente_fattura',    v_cliente),
            NULL::uuid,
            NEW.id::text,
            COALESCE(v_numero::text, 'in bozza, id ' || NEW.fattura_id::text));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_cliente()
IS 'Guard del cliente della riga contabile (BEFORE INSERT OR UPDATE OF fattura_id, billing_account_id, stato_id, attivo; fase a10): il cliente di una riga attiva con fattura e'' il billing account della fattura. Giudica anche i cambi di stato, quindi la registrazione di una riga la cui fattura, ancora in bozza, ha cambiato cliente si ferma invece di scrivere il movimento sul cliente di prima. Esenti lo STORNO di un ripensamento, che copia cio'' che fu registrato, e la riga senza fattura o senza cliente, che e'' incompleta e la ferma pagamenti.trgfn_vendite_contabili_righe_guard_stato_dati dove lo stato lo pretende. La violazione solleva E_RIGA_CONTABILE_CLIENTE_DIVERSO (CONFLITTO_STATO): il rimedio e'' abbinare di nuovo la riga, e il verbo rilegge il cliente dalla fattura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
