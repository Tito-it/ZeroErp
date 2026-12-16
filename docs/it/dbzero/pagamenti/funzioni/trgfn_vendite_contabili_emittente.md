{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_emittente.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_emittente`

```sql
CREATE FUNCTION trgfn_vendite_contabili_emittente()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_emittente()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- =========================================================
    -- Scopo:
    --   Applicare a ogni scrittura la SEDE UNICA che dice di chi
    --   e' una distinta (pagamenti.fn_get_emittente_distinta). Qui NON c'e' il predicato: c'e' l'applicazione.
    --
    -- Uso: BEFORE INSERT OR UPDATE OF ente_incasso_id,
    --      emittente_soggetto_ruolo_id FOR EACH ROW
    -- ⚠️ Il nome del trigger deve precedere alfabeticamente
    --   a10_gen_codice (numera) e a10_guard_emittente_scope
    --   (giudica): l'emittente va risolto PRIMA di entrambi.
    -- =========================================================

    -- Il canale si blocca PRIMA di leggere di chi e': il verbo che ne
    -- cambia il conto lo prende FOR UPDATE, e uno dei due aspetta.
    -- Senza, la distinta nascerebbe con l'azienda di prima.
    IF NEW.ente_incasso_id IS NOT NULL THEN
        PERFORM 1
           FROM pagamenti.enti_incasso e
          WHERE e.id = NEW.ente_incasso_id
            FOR KEY SHARE;
    END IF;

    IF TG_OP = 'INSERT' THEN
        -- I quattro livelli: dato (coerente col canale), dal
        -- canale, dalla sessione, altrimenti rifiuto parlante.
        NEW.emittente_soggetto_ruolo_id :=
            pagamenti.fn_get_emittente_distinta(
                NEW.emittente_soggetto_ruolo_id, NEW.ente_incasso_id);
        RETURN NEW;
    END IF;

    -- UPDATE. ⭐ Un emittente messo a NULL NON si ri-riempie:
    --   parla il NOT NULL (23502, con column_name per il client).
    --   Ri-risolverlo dalla sessione sarebbe un cambio di
    --   emittente che nessuno ha chiesto.
    IF NEW.emittente_soggetto_ruolo_id IS NULL THEN
        RETURN NEW;
    END IF;

    -- Entrambi valorizzati: solo i livelli 0-1, cioe' la COERENZA
    -- fra il canale (nuovo) e l'emittente della riga. Spostare
    -- una distinta sul canale di un altro emittente e' un rifiuto.
    PERFORM pagamenti.fn_get_emittente_distinta(
                NEW.emittente_soggetto_ruolo_id, NEW.ente_incasso_id);
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_emittente()
IS 'Applica a ogni scrittura su pagamenti.vendite_contabili la sede unica che dice di chi e'' la distinta (pagamenti.fn_get_emittente_distinta). Prima blocca il canale (FOR KEY SHARE), cosi'' nessuno ne cambia il conto o lo ritira mentre la distinta nasce. In INSERT scrive l''emittente: quello dato e coerente col canale, o quello del canale, o quello dell''operatore in sessione, altrimenti un rifiuto. In UPDATE un emittente a NULL non si riempie: parla il NOT NULL; con tutti e due verifica che il canale nuovo sia dell''emittente della riga. Il nome del trigger viene prima di a10_gen_codice_ins, che numera sul registro dell''emittente, e di a10_guard_emittente_scope_ins_upd, che giudica questa colonna.';
```

</div>

---
{% include-markdown "signature-core.md" %}
