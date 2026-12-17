{% include-markdown "it/dbzero/pagamenti/manual/trgfn_vendite_contabili_righe_marca_fondo_eseguito.md" %}
# ⚙️ Funzione `trgfn_vendite_contabili_righe_marca_fondo_eseguito`

```sql
CREATE FUNCTION trgfn_vendite_contabili_righe_marca_fondo_eseguito()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_codice pagamenti.vendite_contabili_righe_stati.codice_interno%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Quando la riga contabile nata da un fondo fattura entra
    --   in uno stato REGISTRATO, l'atto che l'ha generata passa
    --   a ESEGUITO.
    --
    -- ⭐ Perche' qui e non nella registrazione
    --    (pagamenti.fn_registra_distinta_interna): un trigger
    --    sulla tabella protegge il DATO, qualunque strada porti
    --    la riga in POSTATA; una riga dentro una funzione
    --    protegge QUELLA funzione.
    --
    -- ⚠️ Scrive da `pagamenti` verso `vendite`: quella tabella ha
    --    la RLS, ma la riga la scrive solo un verbo del
    --    proprietario, a cui la RLS non si applica. L'UPDATE fa
    --    scattare il guard delle transizioni del fondo.
    --
    -- Uso: AFTER INSERT OR UPDATE OF stato_id FOR EACH ROW
    -- =========================================================

    -- La riga non viene da un fondo: e' il caso della
    -- stragrande maggioranza, e non c'e' niente da marcare.
    IF NEW.fondo_source_id IS NULL THEN
        RETURN NULL;
    END IF;

    -- Una riga disattivata non e' in nessun conto: dire che il
    -- denaro si e' mosso sarebbe falso.
    IF NEW.attivo IS NOT TRUE THEN
        RETURN NULL;
    END IF;

    -- Nessun movimento di stato: niente da marcare.
    IF TG_OP = 'UPDATE' AND NEW.stato_id IS NOT DISTINCT FROM OLD.stato_id THEN
        RETURN NULL;
    END IF;

    SELECT s.codice_interno
      INTO v_codice
      FROM pagamenti.vendite_contabili_righe_stati s
     WHERE s.id = NEW.stato_id;

    -- ⚠️ Confronto contro codice_interno, la chiave immutabile:
    --    `codice` e' l'etichetta e l'utente puo' rinominarla.
    IF v_codice IS DISTINCT FROM 'POSTATA' THEN
        RETURN NULL;
    END IF;

    -- ⭐ Idempotente e non forzante: si tocca solo un atto
    --    ancora ASSEGNATO. Un atto gia' ESEGUITO
    --    non cambia; uno ANNULLATO o DISPONIBILE non si
    --    resuscita — quella transizione la matrice la
    --    rifiuterebbe, e l'errore accuserebbe questo trigger
    --    invece di chi ha portato l'atto dov'e'.
    UPDATE vendite.fatture_fondi_fattura_source s
       SET stato = 'ESEGUITO'
     WHERE s.id = NEW.fondo_source_id
       AND s.stato = 'ASSEGNATO';

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito()
IS 'Porta il fondo fattura (vendite.fatture_fondi_fattura_source) a ESEGUITO quando la riga contabile che ne nasce entra in POSTATA (AFTER INSERT OR UPDATE OF stato_id). E'' un trigger e non un passo della registrazione perche'' scatta sul fatto, qualunque sia la strada. Un fondo ESEGUITO esce da chi guarda solo ASSEGNATO e DISPONIBILE (vendite.fn_sync_contabili_fondo_fattura, vendite.fn_applica_fondi_fattura, vendite.vw_fondi_fattura_da_decidere): una riga registrata non si riscrive e il suo fondo non si annulla. Tocca solo un fondo ASSEGNATO, quindi ripetere non cambia niente e un fondo ANNULLATO non torna in vita. INVOKER: gira coi diritti di chi scrive la riga, cioe'' di un verbo del proprietario, perche'' l''applicazione non scrive le righe; la row security del fondo non lo nasconde al proprietario. Il passaggio di stato lo giudica vendite.trgfn_fondi_source_guard_transizione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
