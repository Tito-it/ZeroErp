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
    -- gli stessi due, sui ruoli che chi agisce non vede
    v_fuori_n     integer;
    v_fuori_ruoli text;
    -- il contesto del log: nessuna colonna ne e' il riflesso
    v_contesto    jsonb;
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
    --   - un ruolo acceso: E_SOGGETTO_RUOLI_ACCESI, coi ruoli nella frase;
    --   - il cliente di un'altra azienda, o il reseller acceso solo presso
    --     altre, ferma lo stesso, ma chi non lo vede non legge quale.
    --   Il trigger scatta solo da acceso a spento (WHEN del montaggio).
    -- =========================================================
    -- Prima i ruoli che chi agisce vede; se restano accesi solo altri,
    -- il rifiuto passa dalla sede unica.
    SELECT count(*) FILTER (WHERE x.visibile)::integer,
           string_agg(DISTINCT x.nome, ', ' ORDER BY x.nome) FILTER (WHERE x.visibile),
           count(*) FILTER (WHERE NOT x.visibile)::integer,
           string_agg(DISTINCT x.nome, ', ' ORDER BY x.nome) FILTER (WHERE NOT x.visibile)
      INTO v_n, v_ruoli, v_fuori_n, v_fuori_ruoli
      FROM (SELECT tr.descrizione AS nome,
                   CASE WHEN st.codice_interno = 'RE' THEN
                            script.fn_ruolo_applicativo_di_sessione(v_chi) IS NULL
                            OR EXISTS (
                                SELECT 1
                                  FROM anagrafiche.resellers r
                                 WHERE r.soggetto_ruolo_id = st.soggetto_ruolo_id
                                   AND r.attivo
                                   AND script.fn_scope_ef_via(
                                           script.fn_utente_di_sessione(v_chi),
                                           'soggetto_ruolo', r.emittente_soggetto_ruolo_id))
                        ELSE script.fn_ruolo_visibile_a_chi_agisce(st.soggetto_ruolo_id)
                   END AS visibile
              FROM anagrafiche.vw_soggetti_ruoli_stato st
              JOIN config.tipi_ruoli tr ON tr.id = st.tipo_ruolo_id
             WHERE st.soggetto_id = NEW.id
               AND st.acceso) x;

    v_contesto := jsonb_build_object('campo',       'attivo',
                                     'tabella',     TG_TABLE_SCHEMA || '.' || TG_TABLE_NAME,
                                     'soggetto_id', NEW.id);
    IF v_n > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', v_chi, 'E_SOGGETTO_RUOLI_ACCESI',
            v_contesto || jsonb_build_object('ruoli_accesi', v_n),
            NULL::uuid,
            v_n::text, v_ruoli);
    ELSIF v_fuori_n > 0 THEN
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'anagrafiche', v_chi,
            jsonb_build_array(script.fn_motivo_fuori_perimetro(jsonb_build_object(
                'codice',    'E_SOGGETTO_RUOLI_ACCESI',
                'dettaglio', jsonb_build_object('campo', 'attivo', 'ruoli_accesi', v_fuori_n),
                'valori',    jsonb_build_array(v_fuori_n::text, v_fuori_ruoli)))),
            'attivo',
            NULL::uuid,
            v_contesto);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_guard_ruoli_accesi()
IS 'Un soggetto si spegne solo quando i suoi ruoli sono spenti: un ruolo acceso ha sempre il soggetto acceso. Acceso lo dice anagrafiche.vw_soggetti_ruoli_stato: il ruolo con una riga della specializzazione accesa (il reseller ne ha una per azienda, e basta quella di un''azienda qualsiasi); il gestore quando la sua riga in anagrafiche.gestori c''e''; il ruolo senza specializzazione (cliente, istituto di credito, venditore, distributore, processo automatico) finche'' esiste, e il soggetto che ne ha uno non si spegne. Solleva E_SOGGETTO_RUOLI_ACCESI, campo attivo, con quanti e quali ruoli fra quelli che chi agisce vede. Quando restano accesi solo ruoli che non vede (il cliente di un''altra azienda, il reseller acceso solo presso altre) il motivo passa da script.fn_motivo_fuori_perimetro: un operatore legge E_MODIFICA_RISERVATA_AMMINISTRATORE. Le parti del soggetto (contatti, dati societari, indirizzi, conti) non lo fermano; le risorse umane attive, i titoli IVA attivi, le istanze e le pratiche lo fermano coi blocchi dell''automazione ATTIVO. SECURITY DEFINER: la vista e'' security_invoker, e sotto la row level security del reseller chi spegne il soggetto non vedrebbe il reseller acceso di un''altra azienda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
