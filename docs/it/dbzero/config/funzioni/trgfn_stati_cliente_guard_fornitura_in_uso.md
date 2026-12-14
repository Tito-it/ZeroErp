{% include-markdown "it/dbzero/config/manual/trgfn_stati_cliente_guard_fornitura_in_uso.md" %}
# ⚙️ Funzione `trgfn_stati_cliente_guard_fornitura_in_uso`

```sql
CREATE FUNCTION trgfn_stati_cliente_guard_fornitura_in_uso()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.trgfn_stati_cliente_guard_fornitura_in_uso()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   La colonna fornitura dello stato OLD.id cambia solo se
    --   nessun cliente e' nello stato.
    --
    -- Regole:
    --   - ogni riga di anagrafiche.clienti conta, accesa o no;
    --   - prima il FOR UPDATE sulla riga dello stato, poi il
    --     conteggio, in un'istruzione successiva;
    --   - E_STATO_CLIENTE_FORNITURA_IN_USO, campo fornitura,
    --     col codice interno dello stato.
    -- =========================================================
    PERFORM 1
       FROM config.stati_cliente sc
      WHERE sc.id = OLD.id
        FOR UPDATE;

    IF EXISTS (SELECT 1
                 FROM anagrafiche.clienti c
                WHERE c.stato_cliente_id = OLD.id) THEN
        PERFORM script.fn_log_and_raise_error(
            'config',
            TG_NAME::text,
            'E_STATO_CLIENTE_FORNITURA_IN_USO',
            jsonb_build_object(
                'campo', 'fornitura',
                'table', TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                'stato_cliente_id', OLD.id,
                'old_value', OLD.fornitura,
                'new_value', NEW.fornitura),
            NULL::uuid,
            OLD.codice_interno::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION config.trgfn_stati_cliente_guard_fornitura_in_uso()
IS 'Guard di config.stati_cliente: la colonna fornitura di uno stato si cambia finche'' nessun cliente e'' nello stato (anagrafiche.clienti, ogni riga). Dopo, cambiarla rifarebbe la chiave del cliente manuale e la catena delle istanze anche per i clienti gia'' li'' (anagrafiche.fn_stati_cliente_fornitura): E_STATO_CLIENTE_FORNITURA_IN_USO, campo fornitura, col codice interno dello stato; prima si spostano i clienti, o si crea uno stato nuovo col valore giusto. Il FOR UPDATE sulla riga dello stato aspetta chi sta scrivendo un cliente nello stato e ferma chi ci prova dopo: il controllo della FK tiene solo un FOR KEY SHARE. SECURITY DEFINER, search_path fissato: i clienti stanno sotto la row level security, e chi scrive dal pannello vede solo quelli della sua azienda. La frase non dice quanti sono.';
```

</div>

---
{% include-markdown "signature-core.md" %}
