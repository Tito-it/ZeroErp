{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_guard_ruoli_accesi.md" %}
# ⚙️ Funzione `trgfn_soggetti_guard_ruoli_accesi`

```sql
CREATE FUNCTION trgfn_soggetti_guard_ruoli_accesi()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_guard_ruoli_accesi()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi CONSTANT text := 'anagrafiche.trgfn_soggetti_guard_ruoli_accesi';
    -- conteggio: nessuna colonna ne e' il riflesso
    v_n       integer;
    -- elenco composto per la frase: nessuna colonna ne e' il riflesso
    v_ruoli   text;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Un soggetto si spegne solo quando i suoi ruoli sono spenti:
    --   un ruolo acceso ha sempre il soggetto acceso.
    --
    -- Regole:
    --   - acceso lo dice anagrafiche.vw_soggetti_ruoli_stato: il ruolo con
    --     una specializzazione accesa, e il ruolo senza interruttore
    --     (cliente, istituto di credito, venditore, distributore, processo
    --     automatico, gestore), che e' acceso finche' esiste;
    --   - la vista non legge il soggetto: la risposta non cambia mentre il
    --     soggetto si spegne;
    --   - un ruolo acceso: E_SOGGETTO_RUOLI_ACCESI, coi ruoli nella frase.
    --   Il trigger scatta solo da acceso a spento (WHEN del montaggio).
    -- =========================================================
    SELECT count(*)::integer,
           string_agg(DISTINCT tr.descrizione, ', ' ORDER BY tr.descrizione)
      INTO v_n, v_ruoli
      FROM anagrafiche.vw_soggetti_ruoli_stato st
      JOIN config.tipi_ruoli tr ON tr.id = st.tipo_ruolo_id
     WHERE st.soggetto_id = NEW.id
       AND st.acceso;

    IF v_n > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SOGGETTO_RUOLI_ACCESI',
            jsonb_build_object('campo',       'attivo',
                               'tabella',     TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                               'soggetto_id', NEW.id,
                               'ruoli_accesi', v_n),
            NULL::uuid,
            v_n::text, v_ruoli);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_guard_ruoli_accesi()
IS 'Un soggetto si spegne solo quando i suoi ruoli sono spenti: un ruolo acceso ha sempre il soggetto acceso. Acceso lo dice anagrafiche.vw_soggetti_ruoli_stato: il ruolo con una riga della specializzazione accesa (il reseller ne ha una per azienda, e basta quella di un''azienda qualsiasi); il gestore quando la sua riga in anagrafiche.gestori c''e''; il ruolo senza specializzazione (cliente, istituto di credito, venditore, distributore, processo automatico) finche'' esiste, e il soggetto che ne ha uno non si spegne. Solleva E_SOGGETTO_RUOLI_ACCESI, campo attivo, con quanti e quali ruoli. Le parti del soggetto (contatti, dati societari, indirizzi, conti) non lo fermano; le risorse umane attive, i titoli IVA attivi, le istanze e le pratiche lo fermano coi blocchi dell''automazione ATTIVO. SECURITY DEFINER: la vista e'' security_invoker, e sotto la row level security del reseller chi spegne il soggetto non vedrebbe il reseller acceso di un''altra azienda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
