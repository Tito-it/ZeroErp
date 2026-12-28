{% include-markdown "it/dbzero/pratiche/manual/fn_arma_storico_riservato.md" %}
# ⚙️ Funzione `fn_arma_storico_riservato`

```sql
CREATE FUNCTION fn_arma_storico_riservato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_arma_storico_riservato()
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- Riga del VALUES qui sotto: nessuna tabella.
    r         record;
    v_policy  pg_catalog.pg_policy.polname%TYPE;
    v_chi     text;     -- shadow e policy, per i building block di sessione
    v_create  integer := 0;
BEGIN
    -- Scopo: ogni shadow delle pratiche che esiste ha la sua policy
    --   RESTRICTIVE di lettura. Dove c'e' gia' non fa niente.
    FOR r IN
        SELECT * FROM (VALUES
            ('pratiche',          'pratica', 'pratiche_id'),
            ('flussi',            'pratica', '(snapshot ->> ''pratica_id'')::bigint'),
            ('sospensioni',       'pratica', '(snapshot ->> ''pratica_id'')::bigint'),
            ('note_pratiche',     'pratica', '(snapshot ->> ''pratica_id'')::bigint'),
            ('pratiche_sorgenti', 'pratica', '(snapshot ->> ''pratica_id'')::bigint'),
            ('note_flussi',       'flusso',  '(snapshot ->> ''flusso_id'')::bigint')
        ) AS x(tabella, modo, chiave)
    LOOP
        CONTINUE WHEN to_regclass(format('storico.%I', r.tabella)) IS NULL;
        v_policy := format('rls_sto_%s_riservata', r.tabella);
        CONTINUE WHEN EXISTS (
            SELECT 1 FROM pg_catalog.pg_policy p
             WHERE p.polrelid = to_regclass(format('storico.%I', r.tabella))
               AND p.polname = v_policy);

        v_chi := format('storico.%s.%s', r.tabella, v_policy);
        EXECUTE format(
            $p$CREATE POLICY %I ON storico.%I AS RESTRICTIVE FOR SELECT
                USING (script.fn_scope_pratica_riservata_via(
                    %L, %s,
                    (SELECT script.fn_utente_di_sessione(%L)),
                    (SELECT script.fn_is_super_admin(script.fn_utente_di_sessione(%L)))))$p$,
            v_policy, r.tabella, r.modo, r.chiave, v_chi, v_chi);
        EXECUTE format('COMMENT ON POLICY %I ON storico.%I IS %L', v_policy, r.tabella,
            'Restringe la policy dell''azienda: la storia di una pratica riservata la legge solo chi ha aperto la pratica o un SUPER_ADMIN. La crea pratiche.fn_arma_storico_riservato.');
        v_create := v_create + 1;
    END LOOP;

    RETURN v_create;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_arma_storico_riservato()
IS 'Mette sulle shadow di storico delle pratiche (pratiche, flussi, sospensioni, note_pratiche, note_flussi, pratiche_sorgenti) la policy RESTRICTIVE rls_sto_<tabella>_riservata: la storia di una pratica riservata la legge solo chi l''ha aperta o un SUPER_ADMIN (script.fn_scope_pratica_riservata_via). Idempotente: salta una shadow che non c''e'' e una policy che c''e'' gia''; rende quante ne ha create. La chiama il migrate, dopo l''automazione dello storico. INVOKER: riesce solo al proprietario delle shadow.';
```

</div>

---
{% include-markdown "signature-core.md" %}
