{% include-markdown "it/dbzero/anagrafiche/manual/fn_guard_albero_ba_reseller.md" %}
# ⚙️ Funzione `fn_guard_albero_ba_reseller`

```sql
CREATE FUNCTION fn_guard_albero_ba_reseller(p_billing_account_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_guard_albero_ba_reseller(p_billing_account_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_ba     anagrafiche.billing_account%ROWTYPE;
    v_padre  anagrafiche.billing_account%ROWTYPE;
    -- la riga di un FOR su una SELECT statica (§5e)
    r        record;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Rifiutare una famiglia padre-figli con due reseller:
    --   il billing account contro il suo padre, poi contro i
    --   suoi figli. E_ALBERO_RESELLER_MISTO coi codici dei due
    --   billing account e dei due reseller.
    -- =========================================================
    IF p_billing_account_id IS NULL THEN
        RETURN;
    END IF;

    SELECT ba.* INTO v_ba
      FROM anagrafiche.billing_account ba
     WHERE ba.id = p_billing_account_id;

    -- billing account inesistente: lo dicono la FK e la a09
    IF NOT FOUND THEN
        RETURN;
    END IF;

    -- a) verso il padre
    IF v_ba.parent_account_id IS NOT NULL THEN
        SELECT ba.* INTO v_padre
          FROM anagrafiche.billing_account ba
         WHERE ba.id = v_ba.parent_account_id;

        IF FOUND AND v_ba.reseller_soggetto_ruolo_id
                     IS DISTINCT FROM v_padre.reseller_soggetto_ruolo_id THEN
            PERFORM script.fn_log_and_raise_error(
                'anagrafiche', 'fn_guard_albero_ba_reseller',
                'E_ALBERO_RESELLER_MISTO',
                jsonb_build_object(
                    'verso',              'padre',
                    'billing_account_id', v_ba.id,
                    'parent_account_id',  v_padre.id,
                    'reseller_figlio',    v_ba.reseller_soggetto_ruolo_id,
                    'reseller_padre',     v_padre.reseller_soggetto_ruolo_id,
                    'campo',              'reseller_soggetto_ruolo_id'),
                NULL::uuid,
                v_ba.codice::text,
                v_padre.codice::text,
                anagrafiche.fn_codice_reseller_o_nessuno(v_ba.reseller_soggetto_ruolo_id),
                anagrafiche.fn_codice_reseller_o_nessuno(v_padre.reseller_soggetto_ruolo_id));
        END IF;
    END IF;

    -- b) verso i figli: cambiare il reseller del padre spacca
    --    i legami verso il basso
    FOR r IN
        SELECT f.id, f.codice, f.reseller_soggetto_ruolo_id
          FROM anagrafiche.billing_account f
         WHERE f.parent_account_id = v_ba.id
           AND f.reseller_soggetto_ruolo_id
               IS DISTINCT FROM v_ba.reseller_soggetto_ruolo_id
         ORDER BY f.id
         LIMIT 1
    LOOP
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'fn_guard_albero_ba_reseller',
            'E_ALBERO_RESELLER_MISTO',
            jsonb_build_object(
                'verso',              'figlio',
                'billing_account_id', r.id,
                'parent_account_id',  v_ba.id,
                'reseller_figlio',    r.reseller_soggetto_ruolo_id,
                'reseller_padre',     v_ba.reseller_soggetto_ruolo_id,
                'campo',              'reseller_soggetto_ruolo_id'),
            NULL::uuid,
            r.codice::text,
            v_ba.codice::text,
            anagrafiche.fn_codice_reseller_o_nessuno(r.reseller_soggetto_ruolo_id),
            anagrafiche.fn_codice_reseller_o_nessuno(v_ba.reseller_soggetto_ruolo_id));
    END LOOP;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_guard_albero_ba_reseller(p_billing_account_id bigint)
IS 'Guard: padre e figli di un billing account hanno lo stesso reseller (anagrafiche.billing_account.reseller_soggetto_ruolo_id; nessun reseller e'' un valore, e il confronto e'' IS DISTINCT FROM). Confronta il billing account col padre, poi coi figli. Rifiuto: E_ALBERO_RESELLER_MISTO, col campo reseller_soggetto_ruolo_id e i codici dei due billing account e dei due reseller. La fattura va al padre e ne prende il reseller (vendite.fn_build_fattura_key). Il padre unico per cliente e azienda (anagrafiche.fn_check_ba_padre) non guarda il reseller: un billing account con un altro reseller nasce senza padre. Lo chiama il trigger AFTER anagrafiche.trgfn_billing_account_guard_albero_reseller, a istruzione finita: padre e figli scritti nella stessa istruzione si giudicano insieme. SECURITY DEFINER: legge padre e figli fuori dalla row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
