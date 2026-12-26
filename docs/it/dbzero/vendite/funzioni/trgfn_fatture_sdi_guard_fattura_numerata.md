{% include-markdown "it/dbzero/vendite/manual/trgfn_fatture_sdi_guard_fattura_numerata.md" %}
# ⚙️ Funzione `trgfn_fatture_sdi_guard_fattura_numerata`

```sql
CREATE FUNCTION trgfn_fatture_sdi_guard_fattura_numerata()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_fatture_sdi_guard_fattura_numerata()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
-- Scopo: un tentativo SDI in uno stato diverso da «da inviare»
--   esiste solo su una fattura che ha il numero.
DECLARE
    v_stato       config.stati_sdi.codice_interno%TYPE;
    v_descrizione config.stati_sdi.descrizione%TYPE;
    v_numero      vendite.fatture.numero%TYPE;
BEGIN
    -- In modifica giudica solo quando cambia lo stato o la fattura.
    IF TG_OP = 'UPDATE'
       AND NEW.stato_sdi_id IS NOT DISTINCT FROM OLD.stato_sdi_id
       AND NEW.fattura_id   IS NOT DISTINCT FROM OLD.fattura_id THEN
        RETURN NEW;
    END IF;

    SELECT s.codice_interno, s.descrizione
      INTO v_stato, v_descrizione
      FROM config.stati_sdi s
     WHERE s.id = NEW.stato_sdi_id;

    -- ⛔ IS NOT DISTINCT FROM: uno stato che non si risolve NON e'
    --   «da inviare», e chiede il numero. E' la stessa lettura di
    --   vendite.fn_fattura_partita_sdi: cio' che la' conta come
    --   partito, qui chiede la fattura numerata.
    IF v_stato IS NOT DISTINCT FROM 'DA_INVIARE' THEN
        RETURN NEW;
    END IF;

    IF TG_OP = 'INSERT' THEN
        -- ⭐ FOR KEY SHARE: aspetta chi sta togliendo il numero (il
        --   recupero tiene la fattura FOR UPDATE) e rilegge. Ordine dei
        --   lucchetti: fattura, poi tentativo, come il verbo.
        SELECT f.numero INTO v_numero
          FROM vendite.fatture f
         WHERE f.id = NEW.fattura_id
           FOR KEY SHARE;
    ELSE
        -- ⛔ Nessun lucchetto sulla fattura: la riga del tentativo e'
        --   gia' bloccata da chi la modifica, e il recupero blocca i
        --   tentativi DOPO le fatture. Chiederla qui e' lo stallo.
        --   La gara la decide la riga del tentativo.
        SELECT f.numero INTO v_numero
          FROM vendite.fatture f
         WHERE f.id = NEW.fattura_id;
    END IF;

    -- La fattura non c'e': lo dice la chiave esterna, non questo guard.
    IF NOT FOUND THEN
        RETURN NEW;
    END IF;

    IF v_numero IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite',
            TG_NAME::text,
            'E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO',
            jsonb_build_object(
                'fattura_sdi_id', NEW.id,
                'fattura_id',     NEW.fattura_id,
                'tentativo_num',  NEW.tentativo_num,
                'stato_sdi_id',   NEW.stato_sdi_id,
                'stato',          v_stato,
                'campo',          'stato_sdi_id',
                -- ⭐ Il bersaglio: la fattura. Di lei esce solo l'id,
                --    che chi scrive ha gia' nella riga.
                'bersaglio', jsonb_build_array(
                    jsonb_build_object('tipo', 'FATTURA',
                                       'id',   NEW.fattura_id::text))),
            NULL::uuid,
            COALESCE(v_descrizione, v_stato, NEW.stato_sdi_id::text));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_fatture_sdi_guard_fattura_numerata()
IS 'Guard: un tentativo SDI in uno stato diverso da DA_INVIARE esiste solo su una fattura che ha il numero; altrimenti E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO (CONFLITTO_STATO). E'' il verso che la procedura di recupero dei numeri non copre da sola: vendite.fn_recupera_numeri_fatture blocca fatture e tentativi e libera il numero di una fattura mai partita, e questo guard impedisce che un tentativo parta su una fattura che il numero non lo ha piu''. Uno stato che non si risolve chiede il numero: e'' la stessa lettura di vendite.fn_fattura_partita_sdi. In INSERT la lettura del numero chiede FOR KEY SHARE sulla fattura: aspetta il recupero, che la tiene FOR UPDATE, e rilegge; l''ordine dei lucchetti e'' fattura e poi tentativo, come il verbo. In UPDATE giudica solo quando cambia lo stato o la fattura, e legge il numero senza lucchetto: la riga del tentativo e'' gia'' bloccata da chi la modifica, il recupero blocca i tentativi dopo le fatture, e chiedere qui la fattura sarebbe l''ordine inverso; la gara la decide la riga del tentativo (se arriva prima il recupero, il tentativo non c''e'' piu''). La fattura che non esiste la rifiuta la chiave esterna. SECURITY DEFINER (search_path pg_catalog, pg_temp): la fattura la legge il proprietario, come una chiave esterna, perche'' chi scrive il tentativo puo'' non vederla; ne esce solo se ha il numero. Trigger trg_fatture_sdi_a10_guard_fattura_numerata_ins_upd, BEFORE INSERT OR UPDATE. Contesto: fattura_sdi_id, fattura_id, tentativo_num, stato_sdi_id, stato, campo, bersaglio. Valore: la descrizione dello stato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
