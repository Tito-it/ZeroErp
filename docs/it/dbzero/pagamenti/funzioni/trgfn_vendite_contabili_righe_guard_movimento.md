{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_righe_guard_movimento.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_righe_guard_movimento`

```sql
CREATE FUNCTION trgfn_vendite_contabili_righe_guard_movimento()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_movimento()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: una riga ENTRA in uno stato con ha_movimento (catalogo
--   vendite_contabili_righe_stati) solo se il registro dei movimenti
--   ha gia' il suo movimento: uno solo attivo, con importo, fattura e
--   conto uguali ai suoi.
-- Uso: BEFORE INSERT OR UPDATE OF stato_id, attivo FOR EACH ROW, a10.
-- ⭐ Ordine imposto al verbo: prima il movimento (la sua sincronia
--    copia i fatti dalla riga), poi lo stato della riga. Il nucleo
--    della registrazione (pagamenti.fn_registra_distinta_interna)
--    scrive in quest'ordine.
-- ⭐ La NASCITA in uno stato con movimento e' sempre rifiutata: il
--    movimento punta alla riga, che prima di nascere non ha id.
-- ⚠️ Si giudica l'INGRESSO, non la permanenza: dopo, la distinta
--    registrata ferma la riga e il movimento non cambia piu'.
-- ⚠️ Lettura dei movimenti senza filtri di perimetro scritti qui: chi
--    arriva a questi stati e' un verbo SECURITY DEFINER, che li vede
--    tutti. Un chiamante che non li vedesse riceve il rifiuto, mai
--    un passaggio (fail-closed).
DECLARE
    v_ha_movimento pagamenti.vendite_contabili_righe_stati.ha_movimento%TYPE;
    v_stato        pagamenti.vendite_contabili_righe_stati.codice_interno%TYPE;
    -- NUDI di proposito: due conteggi, non colonne.
    v_movimenti    integer;
    v_coerenti     integer;
BEGIN
    IF NEW.attivo IS NOT TRUE THEN
        RETURN NEW;
    END IF;

    -- Solo l'INGRESSO: nascita, cambio di stato, riattivazione.
    IF TG_OP = 'UPDATE'
       AND NEW.stato_id IS NOT DISTINCT FROM OLD.stato_id
       AND OLD.attivo IS TRUE
    THEN
        RETURN NEW;
    END IF;

    SELECT s.ha_movimento, s.codice_interno
      INTO v_ha_movimento, v_stato
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.id = NEW.stato_id;

    -- ⚠️ IS NOT TRUE: uno stato che non si legge lo ferma gia' la
    --    FK; qui non c'e' niente da presidiare.
    IF v_ha_movimento IS NOT TRUE THEN
        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        SELECT count(*),
               count(*) FILTER (
                   WHERE m.importo = NEW.importo
                     AND m.fattura_id IS NOT DISTINCT FROM NEW.fattura_id
                     AND m.billing_account_id IS NOT DISTINCT FROM NEW.billing_account_id
                     AND m.contabile_id IS NOT DISTINCT FROM NEW.contabile_id)
          INTO v_movimenti, v_coerenti
          FROM pagamenti.vendite_movimenti m
         WHERE m.contabile_riga_id = NEW.id
           AND m.attivo IS TRUE;
    END IF;

    IF TG_OP = 'INSERT' OR v_movimenti <> 1 OR v_coerenti <> 1 THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            'pagamenti.trgfn_vendite_contabili_righe_guard_movimento',
            'E_RIGA_CONTABILE_SENZA_MOVIMENTO',
            jsonb_build_object(
                'contabile_riga_id', NEW.id,
                'contabile_id',      NEW.contabile_id,
                'stato_riga',        v_stato,
                'operazione',        TG_OP,
                'movimenti_attivi',  COALESCE(v_movimenti, 0),
                'movimenti_coerenti', COALESCE(v_coerenti, 0)),
            NULL::uuid,
            COALESCE(NEW.id::text, 'nuova'),
            v_stato);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_righe_guard_movimento()
IS 'Guard degli stati di riga contabile che stanno nel registro dei movimenti (BEFORE INSERT OR UPDATE OF stato_id, attivo, fase a10). Una riga attiva ENTRA in uno stato con vendite_contabili_righe_stati.ha_movimento vera (POSTATA, DA_ATTRIBUIRE) solo se pagamenti.vendite_movimenti ha un solo movimento attivo della riga, e quel movimento ha lo stesso importo, la stessa fattura, lo stesso conto e la stessa distinta della riga (fattura e conto anche entrambi vuoti: il denaro da attribuire). Altrimenti E_RIGA_CONTABILE_SENZA_MOVIMENTO (TECNICO). La nascita in uno di quegli stati e'' sempre rifiutata: il movimento punta alla riga, che prima di nascere non ha id. Il verbo scrive prima il movimento e poi lo stato della riga: e'' l''ordine di pagamenti.fn_registra_distinta_interna. Si giudica l''ingresso e non la permanenza: dopo, pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale ferma la riga e pagamenti.trgfn_vendite_movimenti_guard_immutabile il movimento.';
```

</div>

---
{% include-markdown "signature-core.md" %}
