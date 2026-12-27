{% include-markdown "it/dbzero/script/manual/fn_get_emittenti_scope_sr_ids.md" %}
# ⚙️ Funzione `fn_get_emittenti_scope_sr_ids`

```sql
CREATE FUNCTION fn_get_emittenti_scope_sr_ids(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_emittenti_scope_sr_ids(p_auth_user_id integer)
 RETURNS bigint[]
 LANGUAGE plpgsql
 STABLE COST 5000
AS $function$
DECLARE
    v_pk_ids bigint[];
    v_sr_ids bigint[];
BEGIN
    -- 1. Delega tutti i guard alla fn canonica _pk_ids
    --    (compresa l'intersezione con l'emittente attivo).
    v_pk_ids := script.fn_get_emittenti_scope_pk_ids(p_auth_user_id);

    -- 2. Pass-through dei sentinel.
    IF v_pk_ids IS NULL THEN
        -- Nessuna restrizione.
        RETURN NULL;
    END IF;

    IF cardinality(v_pk_ids) = 0 THEN
        -- No identita OPERATORE attiva, oppure emittente attivo
        -- fuori dalla whitelist: nessun accesso.
        RETURN '{}'::bigint[];
    END IF;

    -- 3. Mappatura PK -> SR id via JOIN su emittenti_fiscali.
    --    coalesce OBBLIGATORIO: array_agg su zero righe ritorna
    --    NULL, che qui significherebbe "vede tutto". Prima dei PK
    --    provenienti dalla GUC il caso era irraggiungibile (FK su
    --    user_emittenti_fiscali); ora un id inesistente
    --    allargherebbe invece di restringere. Fail-closed.
    SELECT coalesce(array_agg(ef.soggetto_ruolo_id), '{}'::bigint[])
      INTO v_sr_ids
      FROM anagrafiche.emittenti_fiscali ef
     WHERE ef.id = ANY(v_pk_ids);

    RETURN v_sr_ids;
END
$function$

COMMENT ON FUNCTION script.fn_get_emittenti_scope_sr_ids(p_auth_user_id integer)
IS 'Il perimetro delle aziende di un utente, espresso come soggetto_ruolo_id: la forma per le colonne <ruolo>_soggetto_ruolo_id. Traduce script.fn_get_emittenti_scope_pk_ids, che e'' la sede unica della regola. NULL = tutte le aziende, ''{}'' = nessuna, altrimenti l''elenco. Un''azienda attiva di sessione che non esiste da'' ''{}'', non NULL: fail-closed. La nominano le policy del perimetro in anagrafiche, una volta per istruzione, e la leggono i cruscotti e il backend. STABLE, INVOKER, COST 5000 perche'' legge tabelle.';
```

</div>

---
{% include-markdown "signature-core.md" %}
